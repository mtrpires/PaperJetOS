# PaperJetOS

**PaperPlaneOS with afterburners for R36S.**

## Target Hardware

| Component | Spec |
| --- | --- |
| Device | R36S (Panel 4, `elida,kd35t133`, `640×480` @ 60 Hz) |
| SoC | Rockchip RK3326 — 4× Cortex-A35 (ARMv8.0-A, **no `FEAT_LSE`**) |
| GPU | Mali-G31 MC1 (Bifrost `v7`, `shader_present=0x1`, `l2_present=0x1`) |
| RAM | `950 MiB` (nearly all free at idle vs. Android) |
| Kernel | Mainline Linux `7.2.0-pp1-g7` |
| Graphics | Mesa `26.3.3` — Panfrost OpenGL ES 3.1 + experimental PanVK Vulkan `1.3.363` (`VK_KHR_display`) |
| USB Wi-Fi | `7392:7811` (RTL8188CUS / `rtl8192cu`, `usbcore.autosuspend=-1`) |

## Repository Layout

Internal binary and filesystem paths stay compatible with upstream [PaperPlaneOS](https://github.com/PaperPlaneOS) so pulling upstream changes and contributing PRs stays clean.

- **[`mtrpires/PaperJetOS`](https://github.com/mtrpires/PaperJetOS)** *(this repo)* — overview, changelog, roadmap, issues/milestones, wiki, and build wrapper.
- **[`mtrpires/paperplane`](https://github.com/mtrpires/paperplane)** (`r36s-custom` branch) — OS builder, kernel config, Mesa `26.3.3` + PanVK patches, `vulkan-tools`, RetroArch, PPSSPP, SDL2 patches, and cores.
- **[`mtrpires/paperplane-menu`](https://github.com/mtrpires/paperplane-menu)** (`r36s-custom` branch) — NEON-software frontend menu, custom themes, `pp-portmouse`, launcher wrappers, and unit tests.

## What's Currently Built (`v0.1.104` — built & signed locally, pending on-device QA)

- **Fast boot & light footprint:** ~`0.94 s` menu first draw after kernel start; ~`46 / 991 MiB` RAM used at idle.
- **Safe A/B OTA updates via GitHub Releases:** `768 MiB` ext4 rootfs inside `1 GiB` A/B slots (`273.70 MiB` free), pointing `ppupdate` at `mtrpires/PaperJetOS` GitHub Releases and signed with local Ed25519 key `r36s-local-1` (upstream keys removed).
- **PanVK Bifrost `v7` acceleration (`0004`–`0015`):** dual-pass reproducible Mesa `26.3.3` with clean `batch+desc+zs+1x` defaults and the 1-line upstream `num_vbs * 2` fix. Toggle in **`Settings → General → Graphics backend`** (`OpenGL ES` default / `Vulkan (beta)`).
- **PPSSPP Tier-1 (`0016`–`0018`, credited to `DavPSP (djparentx, GPL-2.0-or-later)`):** Vulkan rebind early-exit, `32 MiB` VMA block cap, and `sceRtcGetCurrentTick` spin-idle skip, plus one-time `DepthRasterMode = 2` / `ReplaceTextures = False` defaults migration.
- **Arcade, Neo Geo & Ports artwork:** `mame2003_plus` and `fbneo` (Neo Geo subset) with `gamelist.xml` real titles, BIOS hiding, and top-level `Roms/PORTS/gamelist.xml` artwork fallback (`512 KiB` limit).
- **Keyless cover-art scraper (Libretro Thumbnails):** multi-game static HTML index lookup (no `api.github.com` `403` rate-limit failure), dot-title/entity/token-dedup matching, and transient-error retry/reporting (`'E'`, never false `'N'`).
- **Universal port cursor hiding & global quit hotkeys:** `libpp-portcursor.so` (`LD_PRELOAD`) hides the DRM cursor at launch across all runtimes (incl. static SDL3); **`L3+R3`** toggles Mouse Mode on/off; holding **`Start+Select`** or **`FN+Start`** (`800 ms`) quits any port cleanly back to the menu.
- **`paperjet.local` LAN mDNS (`ppmdns`) & USB Wi-Fi hot-swap:** static musl responder advertises `paperjet.local` over Wi-Fi when SSH or Syncthing is active (stopping cleanly on Wi-Fi off/suspend); `rtl8192cu` stack + key-only Dropbear SSH (`-s` when `authorized_keys` is present).

## Quick Reference

### Ports-Only `L3+R3` Mouse Mode (`pp-portmouse`)

| Action | Control |
| --- | --- |
| Toggle Mouse Mode ON / OFF | Hold **`L3 + R3`** (~0.6 s) |
| Quit any port cleanly | Hold **`Start + Select`** or **`FN + Start`** (0.8 s) |
| Move cursor | **Left stick** (or **D-Pad** for fine nudge) |
| Scroll | **Right stick** |
| Left click / drag | **A** or **L1** |
| Right click | **B** or **R1** |
| Middle click | **X** |
| Speed modifiers | Hold **L2** = slow · Hold **R2** = fast |

### Build Guardrail

Always cross-build/compile with **`-mcpu=cortex-a35`** — never `-mcpu=native` on an ARM64 build host with `FEAT_LSE`, because Cortex-A35 (ARMv8.0-A) will hit `SIGILL`.

See [`CHANGELOG.md`](CHANGELOG.md) for release history and [`ROADMAP.md`](ROADMAP.md) for upcoming work (`v0.1.105` GPU memory investigation, PanVK Phase 2, Vulkan ports, and R36S optimizations).

> [!WARNING]
> **Hobby Project Disclaimer**
>
> This is a personal hobby project built solely for myself and my own R36S handheld. I am an untrained software engineer experimenting for fun. There is **no guarantee** that anything here will work, won't crash, or won't corrupt your SD card. Always keep a separate, untouched backup SD card if you experiment with any of this.

## Credits & License

Built on top of **[PaperPlaneOS](https://github.com/PaperPlaneOS)** by its upstream authors and powered by Mesa, Linux, RetroArch, PPSSPP, SDL2, and the broader RK3326 open-source community. Licensed under [GPL-3.0-or-later](LICENSE) (individual bundled components keep their upstream licenses).
