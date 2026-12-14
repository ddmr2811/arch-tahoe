import os
import sys
import time
from tempfile import TemporaryDirectory
from unittest.mock import patch
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from measure import compare, sample

key = ("card", "1", "drm-engine-gfx")
a = (1, 0, 3, {key: 10}, 8)
b = (3, .25, 4, {key: 2000010}, 8)
assert compare(a,b) == dict(seconds=2, cpu_core_pct=12.5, rss_mib=4, drm_engine_ms_per_s={"gfx":1})
assert compare(a, (2,1,1,{},8))["drm_engine_ms_per_s"] is None
try:
    compare(a, (2,1,1,{},9))
except ValueError:
    pass
else:
    raise AssertionError("PID reutilizado")
# Two descriptors share one client. Another GPU reuses its client ID.
with TemporaryDirectory() as tmp, patch("measure.Path", return_value=Path(tmp)):
    proc = Path(tmp) / "42"
    info = proc / "fdinfo"
    info.mkdir(parents=True)
    ticks = os.sysconf("SC_CLK_TCK")
    pages = 2**20 // os.sysconf("SC_PAGE_SIZE")
    fields = ["S"] + ["0"] * 10 + [str(ticks), str(2*ticks)] + ["0"] * 6 + ["99", "0", str(5*pages)]
    (proc / "stat").write_bytes(b"42 (a) b\xff) " + " ".join(fields).encode())
    for fd, gpu in enumerate(["A", "A", "B"]):
        (info / str(fd)).write_text(f"drm-pdev: {gpu}\ndrm-client-id: 7\ndrm-engine-render: 1000000 ns\n")
    _, cpu, rss, counters, start = sample(42)
    assert (cpu, rss, start) == (3, 5, "99")
    assert len(counters) == 2
    before = (0, 0, 0, dict.fromkeys(counters, 0), start)
    assert compare(before, (1, cpu, rss, counters, start))["drm_engine_ms_per_s"] == {"render": 2}

initial = sample(os.getpid())
time.sleep(.02)
assert compare(initial, sample(os.getpid()))["rss_mib"] > 0
print("OK métricas")
