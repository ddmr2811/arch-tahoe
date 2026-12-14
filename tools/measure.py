"""CPU time, RSS and Linux DRM engine busy time of a single process."""
import argparse
import json
import os
from pathlib import Path
import time


def sample(pid):
    proc = Path("/proc") / str(pid)
    stat = (proc / "stat").read_text(errors="replace").rsplit(")", 1)[1].split()
    cpu = (int(stat[11]) + int(stat[12])) / os.sysconf("SC_CLK_TCK")
    rss = int(stat[21]) * os.sysconf("SC_PAGE_SIZE") / 2**20
    counters = {}
    for entry in (proc / "fdinfo").iterdir():
        try:
            fields = dict(line.split(":", 1) for line in entry.read_text().splitlines()
                          if line.startswith("drm-"))
        except FileNotFoundError:
            continue
        if "drm-client-id" not in fields:
            continue
        for key, raw in fields.items():
            if key.startswith("drm-engine-") and raw.endswith(" ns"):
                # The same client can have more than one file descriptor.
                client = (fields.get("drm-pdev"), fields["drm-client-id"], key)
                counters[client] = int(raw.split()[0])
    return time.monotonic(), cpu, rss, counters, stat[19]


def compare(before, after):
    t, cpu, _, old, start = before
    end, new_cpu, rss, new, new_start = after
    if start != new_start or end <= t:
        raise ValueError("El proceso o el intervalo ha cambiado")
    engines = {}
    for client in old.keys() & new.keys():
        delta = new[client] - old[client]
        if delta >= 0:
            name = client[2].removeprefix("drm-engine-")
            engines[name] = engines.get(name, 0) + delta
    return {"seconds": round(end-t, 3), "cpu_core_pct": round(100*(new_cpu-cpu)/(end-t), 2),
            "rss_mib": round(rss, 1),
            "drm_engine_ms_per_s": {k: round(v/1e6/(end-t), 3) for k,v in engines.items()} or None}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pid", type=int)
    parser.add_argument("--seconds", type=int, default=10)
    args = parser.parse_args()
    if args.seconds <= 0:
        parser.error("--seconds debe ser positivo")
    try:
        initial = sample(args.pid)
        time.sleep(args.seconds)
        print(json.dumps(compare(initial, sample(args.pid)), sort_keys=True))
    except (OSError, ValueError, IndexError) as error:
        parser.error(str(error))
