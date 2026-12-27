# Changelog

All notable changes for PaperJetOS (R36S Panel 4, RK3326). Dates are UTC/local build dates.

## [Unreleased] — `v0.1.103`

### Planned
- Add `PPFrameBeat()` to PPSSPP's Vulkan present path (fixes 25 s watchdog kill `rc=124` under Vulkan).
- Auto-calibrate `pp-portmouse` resting stick centers, widen scroll deadzone to `0.30`, and wait for neutral before `EVIOCGRAB` (fixes infinite ImGui scrolling on off-center analog sticks).
- Hide the Wi-Fi status-bar icon when the USB Wi-Fi adapter is physically unplugged instead of showing grey.
- Add keyless Libretro Thumbnails cover-art scraping backend to `pp-scrape`.

## [0.1.102] — 2026-12-26

Fork tags: [`paperplane@v0.1.102`](https://github.com/mtrpires/paperplane/releases/tag/v0.1.102) (`b28c539`) · [`paperplane-menu@v0.1.102`](https://github.com/mtrpires/paperplane-menu/releases/tag/v0.1.102) (`5aecb81`)

### Added
- **Mesa `26.3.3` + PanVK Vulkan `1.3.363`** (`-mcpu=cortex-a35`, split-DRM `VK_KHR_display` patch `0003`, `libvulkan1`, `panfrost_icd.aarch64.json`, `vulkaninfo`, `vkcube`).
- **RetroArch Vulkan (`khr_display`)** and **standalone PPSSPP Vulkan** (`0014-ppsspp-sdl-display-khr-fallback.patch`).
- **Opt-in `Settings → General → Graphics backend`** toggle (`OpenGL ES` default / `Vulkan (beta)`).
- **Ports-only `L3+R3` virtual mouse daemon (`pp-portmouse`)** via `/dev/uinput` (`pp-version=5aecb81e10dc`).
- **Matching Arcade & Neo Geo theme art** across `pixel`, `cart`, `art-book-next` (official `NEO•GEO` serif logo + retro pixelated `ARCADE` marquee logo), and `hangar-grid`.

### Changed
- **Grew system ext4 `512 MiB → 768 MiB`** inside existing `1 GiB` A/B slots (`274.05 MiB` free / `64.3%` used vs. `36.58 MiB` / `92.9%` on `0.1.101`).
- Updated `scripts/trixie_env.sh` and `kernel_rk3326_mainline.c` cache log pins for Mesa `26.3.3`.

### Fixed
- **PortMaster exit black screen:** retry DRM master takeover up to `30 × 50 ms` (`1.5 s`) in `take_display_back()`.
- **Persistent ghost mouse cursor:** clear DRM hardware cursor plane (`handle=0`) on takeover + `SDL2` patch `0010-kmsdrm-cursor-on-motion.patch` (zeroes cursor BO before detach).
- **Hide PS1 `files/` subfolder** in game listings.

## [0.1.101] — 2026-12-25

Fork tags: [`paperplane@v0.1.101`](https://github.com/mtrpires/paperplane/releases/tag/v0.1.101) (`a5f545e`) · [`paperplane-menu@v0.1.101`](https://github.com/mtrpires/paperplane-menu/releases/tag/v0.1.101) (`e893188`)

### Added
- **Arcade** (`mame2003_plus_libretro.so`) and **Neo Geo** (`fbneo_neogeo_libretro.so`, `neogeo` subset) cores and systems.
- **Real game titles & BIOS hiding (`PP_SYS_F_TITLES`)** via `gamelist.xml`.
- **Key-only SSH:** Dropbear passes `-s` whenever `authorized_keys` is non-empty; SSH/Tailscale UI hints omit default password when keys are present.

## [0.1.100] — 2026-12-25

Fork tags: [`paperplane@v0.1.100`](https://github.com/mtrpires/paperplane/releases/tag/v0.1.100) (`6d7e7d8`) · [`paperplane-menu@v0.1.100`](https://github.com/mtrpires/paperplane-menu/releases/tag/v0.1.100) (`d9f8d45`)

### Added
- **USB Wi-Fi (`7392:7811`, RTL8188CUS):** switched to `rtl8192cu` stack + `rtlwifi/rtl8192cufw_TMSC.bin` + `usbcore.autosuspend=-1` for hot-swap stability.
- **Local-only OTA trust:** replaced upstream update keys with a personal Ed25519 key (`r36s-local-1`).
- **Linux arm64 build host support:** Debian 13 `mtools 4.0.48` FAT label fix and `PP_BREW_OPT` FreeType path override (`cellfonts.json` re-pinned for FreeType `2.13.3`).
