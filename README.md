# A6700 Pilot 模块定制（v41 合体版 + Canvas 两全版）

基于 [Himpq/Pilot](https://github.com/Himpq/Pilot) 的两个定制构建，全部在 **Sony ILCE-6700（FW 2.00）真机**长期验证。
感谢 @Himpq 与 Pilot 社区的出色工作——本仓库只是在你们的基础上做了些拼装和微调 ❤️

Two community builds on top of Himpq/Pilot, all hardware-verified on Sony ILCE-6700 (FW 2.00).

---

## 🎬 `video_modes-v42/` —— v0.3.x 合体（最新，取代 v41）

官方 v0.3.x 全部新功能（3K Bin OG、HS4K 25-30p、col7 混合 120p）+ 我们的定制层 + 30p 4:2:2 拉回防护。已知问题（预设召回跨格式时帧率归 24/25）记录在 `video_modes-v42/README.md`。

## 🎬 `video_modes-v41/` — 2K 120p × v0.2.0 新功能共存版

**官方 v0.2.0 的全部新功能 + 2K OpenGate 24-120p 全开**，两者共存：

| 来源 | 内容 |
|---|---|
| v0.2.0 | 3K OpenGate（3072×2048 6K 超采）、2K 100p SI 375M/320M、6K 高码率（50p 250M/300M、24p 150M/200M）、回放修复、防误录像、预设守护 |
| col7 传感器实现（v0.1.3 时代） | **2K 24-120p 可录**（v0.2.0 的 col4 实现在 120p 下会死机重启，实测确认 VMAX=1365 读出极限） |
| 本仓库定制 | 菜单标签规范（HEVC/AVC/AVC-I 编码名、全部行 ≤20 字符等宽、"6K" 不写 "5.76K"）、6K420 码率行高→低排序、模式菜单按分辨率排序、无用码率自动拉回、格式行按模式隐藏 |

### 🔑 两个可复用的技术发现

1. **col4 / col7 的差异只在 CP 表**：`cp_2k_og_tables.h` 的 `CP_2K_DMA / CP_2K_DMA_PAL / CP_2K_UIPC`（传感器 DRVREC 驱动记录）。apply 函数用 `sizeof` 遍历，**整表替换即换传感器读出实现**——这是做 120p 路由（24-100p col4 + 120p col7）的一条捷径。
2. **appFw 菜单行对象结构**（逆向自 `appFw.before.so`）：
   - `row+0x48` = 行提交值（quality/rate enum）
   - `row+0x04 / +0x0c` = 标签长短 RID
   - `row+0x40` = 可见性回调指针
   - 行间距 0x140
   利用它做了 6K420 码率行"值+标签"整体对调（显示高→低且每档码率语义正确），无需改动 RC 编码表。

## 🌡️ `canvas-full/` — 温度监控 + v0.5.0 API 两全版

上游 `build.sh` 的 SRCS 里没有 `canvas_mon_widget.c`（源码一直在、只是没编），本构建把它加回并接上 `init / 1Hz tick`：

- 保留 v0.5.0 全部能力（RGBA4444 overlay、共享纹理层、S2 拦截、波形/示波器、对焦距离）
- 加回 **CMOS/机身/电池温度、电量、CPU、内存、卡吞吐** 监控面板（可拖拽，layout.cfg 记位置）
- 菜单"状态条"子菜单已接到监控面板：开关/大小/锁定/**五项显示内容**，全部持久化到 `layout.cfg`（`mon_show=` 键）

> 小建议：上游可以考虑把 mon_widget 做成 build flag（`PILOT_WITH_MON=1`），注释里提到的 `internal.h` 声明段其实已被移除，我们从旧树移植回来了。

## 🔧 构建

Windows + [Zig](https://ziglang.org/)（`zig cc` 交叉编译 aarch64-linux-gnu，免官方 sysroot）：

```bat
cd video_modes-v41
build.cmd        :: 产出 pilot_video_modes.so + 校验标签/符号
cd ..\canvas-full
build.cmd        :: 产出 pilot_canvas.so
```

把 `.so` 拷进 SD 卡 `/pilot/` 并在 `modules.json` 启用即可。

## 📦 `artifacts/` —— 编译成品

`pilot_video_modes.so`（v42）与 `pilot_canvas.so`（两全版）+ SHA256SUMS。

## 📷 真机验证清单（全部通过）

2K 120p 录制 / 3K OG 录制+回放 / 2K 100p 375M / 6K 高码率 / MR 预设召回 / 断电重启保持 / 菜单顺序与拉回治理 / 监控面板持久化。

## License

与上游一致：video_modes 为 MIT，pilot_canvas 遵循其仓库内 LICENSE（GPL-3.0 系）。版权归 Himpq 与 Pilot 贡献者，本仓库改动以补丁形式公开。
