# video_modes-v42

Official VideoModes **v0.3.x** base (3K Bin OG / HS4K 25-30p / col7 hybrid 120p) + our customization layer.

## What's inside
- **2K 24-120p** (NTSC) via the col7 hybrid route (col4 for 24-100p, col7 fallback for 120p)
- **3K Bin OG (25-60p)** + 3K OG (24-50p) + 6K high bitrates + all v0.3.x fixes
- Menu labels in codec-name style (`HEVC/AVC/AVC-I ...`), all rows <=20 chars, `6K` not `5.76K`
- Bracket style: 2 rates `/`-separated, more rates `-`-ranged, always with `p`
- Bitrate pull-back governance (30M/45M/75M etc. auto-pull), unusable format rows hidden per mode
- 6K 420 bitrate rows shown high->low (row value+label swap, firmware row-struct RE)
- **HS 4K 30p + 4:2:2 pull-back**: the fw lacks the code-9 4:2:2 encoder profile (upstream issue #106) - the 4:2:2 tiers are auto-pulled to their 4:2:0 siblings at 30p
- 3K Bin 100p row hidden (its sensor drive tables only cover 25-60p per upstream's own comment)

## Known issue (documented, not fixed on purpose)
MR preset recall discards the saved frame rate when the file format changes
(`movie_target_rate(..., old_format == format ? old_rate : UINT32_MAX)` -> fallback
24p/25p). Only 3K Bin keeps its rate (same-format path). This is upstream's
conservative normalization design; a fix would be to try the saved rate first.

## Build
Windows + Zig (`zig cc` cross-compile, no official sysroot needed):
```bat
build.cmd    :: produces pilot_video_modes.so + label/symbol checks
```

Verified in daily use on ILCE-6700 FW 2.00. Credits: Himpq/Pilot (MIT).
