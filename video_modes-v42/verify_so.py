# -*- coding: utf-8 -*-
import sys
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
data = open(sys.argv[1], "rb").read()
print("size:", len(data), "bytes")
LABELS = [
    "HEVC 6K 420 (24/50p)", "AVC 2K (24-120p)", "AVC-I 2K (24-60p)",
    "AVC 6KOS (24-120p)", "AVC-I 6KOS (24-60p)",
    "HEVC 4K (24-50p)", "AVC 4K (24-50p)", "AVC-I 4K (24-50p)",
    "HEVC 3K (24-50p)", "AVC 3K (24-50p)", "AVC-I 3K (24-50p)",
    "AVC 3K Bin (25-60p)", "AVC-I 3K Bin (25-60p)",
    "HEVC 6K (24p/25p)", "AVC 6K (24p/25p)", "AVC-I 6K (24p/25p)",
    "6K OpenGate (24p/25p)", "2K OpenGate (24-120p)", "3K Bin OG (25-60p)", "1080p (6K OS)",
]
ok = True
for s in LABELS:
    hit = s.encode("utf-8") in data
    if not hit: ok = False
    print(f"  [{'OK ' if hit else 'MISS'}] [{len(s):2}] {s}")
print("-- 禁用串 --")
for b in [b"5.76K", b"5,76K", b"S 2K OG", b"\xe8\xb6\x85\xe9\x87\x87"]:
    hit = b in data
    if hit: ok = False
    print(f"  [{'!!残留' if hit else 'OK  无'}] {b}")
print("RESULT:", "PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)