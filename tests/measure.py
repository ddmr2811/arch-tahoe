import os
import sys
import time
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
initial = sample(os.getpid())
time.sleep(.02)
assert compare(initial, sample(os.getpid()))["rss_mib"] > 0
print("OK métricas")
