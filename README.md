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

## What's Currently Running (`v0.1.103` — built & ready for on-device QA)

- **Fast boot & light footprint:** ~`0.94 s` menu first draw after kernel start; ~`46 / 991 MiB` RAM used at idle.
- **Safe A/B OTA updates:** `768 MiB` ext4 rootfs inside `1 GiB` A/B slots (`273.94 MiB` free), signed with a local Ed25519 key (upstream keys removed so nothing overwrites this build accidentally).
- **Arcade & Neo Geo:** `mame2003_plus` and `fbneo` (Neo Geo subset) with `gamelist.xml` real titles, BIOS hiding, and matching theme art across `pixel`, `cart`, `art-book-next`, and `hangar-grid`.
- **Keyless cover-art scraper (Libretro Thumbnails):** fetches boxart and screenshots directly from `raw.githubusercontent.com/libretro-thumbnails` without an API key or account, with cached GitHub Trees API fallback and `gamelist.xml` title matching.
- **Experimental Vulkan 1.3 (PanVK on Bifrost `v7`):** Mesa `26.3.3` + split-DRM `VK_KHR_display` + `vulkaninfo`/`vkcube` + RetroArch Vulkan (`khr_display`) + standalone PPSSPP Vulkan. Toggle in **`Settings → General → Graphics backend`** (`OpenGL ES` default / `Vulkan (beta)`). The menu itself stays on NEON software rendering, so you can always fall back cleanly.
- **PortMaster polish + ports-only Mouse Mode (`pp-portmouse`):** Clean DRM takeover retry (`1.5 s`), hardware cursor-plane clear + SDL2 zero-BO flush (fixes black screen on exit and ghost cursor persistence), and an opt-in virtual `/dev/uinput` mouse daemon active only inside ports.
- **USB Wi-Fi hot-swap & key-only SSH:** `rtl8192cu` stack + `rtl8192cufw_TMSC.bin` + `usbcore.autosuspend=-1`; Dropbear disables password auth (`-s`) whenever `authorized_keys` is present.

## Quick Reference

### Ports-Only `L3+R3` Mouse Mode (`pp-portmouse`)

| Action | Control |
| --- | --- |
| Toggle Mouse Mode ON / OFF | Hold **`L3 + R3`** (~0.6 s) — also exits on **`Start + Select`** |
| Move cursor | **Left stick** (or **D-Pad** for fine nudge) |
| Scroll | **Right stick** |
| Left click / drag | **A** or **L1** |
| Right click | **B** or **R1** |
| Middle click | **X** |
| Speed modifiers | Hold **L2** = slow · Hold **R2** = fast |

### Build Guardrail

Always cross-build/compile with **`-mcpu=cortex-a35`** — never `-mcpu=native` on an ARM64 build host with `FEAT_LSE`, because Cortex-A35 (ARMv8.0-A) will hit `SIGILL`.

See [`CHANGELOG.md`](CHANGELOG.md) for release history and [`ROADMAP.md`](ROADMAP.md) for upcoming work (`v0.1.103`, PanVK `v7` driver engineering, and R36S optimizations).

> [!WARNING]
> **Hobby Project Disclaimer**
>
> This is a personal hobby project built solely for myself and my own R36S handheld. I am an untrained software engineer experimenting for fun. There is **no guarantee** that anything here will work, won't crash, or won't corrupt your SD card. Always keep a separate, untouched backup SD card if you experiment with any of this.

## Credits & License

Built on top of **[PaperPlaneOS](https://github.com/PaperPlaneOS)** by its upstream authors and powered by Mesa, Linux, RetroArch, PPSSPP, SDL2, and the broader RK3326 open-source community. Licensed under [GPL-3.0-or-later](LICENSE) (individual bundled components keep their upstream licenses).
