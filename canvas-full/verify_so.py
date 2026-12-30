# -*- coding: utf-8 -*-
import sys
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
data = open(sys.argv[1], "rb").read()
print("size:", len(data), "bytes")
checks = {
    "mon_widget /proc/meminfo": b"/proc/meminfo",
    "mon_widget /proc/stat": b"/proc/stat",
    "mon_widget card cache": b"card cache usage",
    "overlay rgba4444": b"rgba4444",
    "texture overlay": b"overlay",
    "scope waveform": b"waveform",
    "focus distance": b"focus",
}
ok = True
for name, kw in checks.items():
    hit = kw in data
    if not hit: ok = False
    print(f"  [{'OK ' if hit else 'MISS'}] {name}")
print("RESULT:", "PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)