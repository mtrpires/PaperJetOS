# Changelog

All notable changes for PaperJetOS (R36S Panel 4, RK3326). Dates are UTC/local build dates.

## [0.1.103] — 2026-12-27

Fork tags: [`paperplane@v0.1.103`](https://github.com/mtrpires/paperplane/releases/tag/v0.1.103) (`88e69fd`) · [`paperplane-menu@v0.1.103`](https://github.com/mtrpires/paperplane-menu/releases/tag/v0.1.103) (`013848e`)

Built, verified (`768.00 MiB` ext4, `273.94 MiB` free), and signed (`paperplane-r36s-universal-0.1.103.update`, `161 MiB`, SHA-256 `6a2ac6a686d571a5c20739971425a586074c1e5b4c953966e6ada4f39f806469`). Pending on-device QA for issues `#1`–`#4`.

### Fixed
- **PPSSPP Vulkan watchdog kill (`#1`):** added `PPVulkanFrameBeat()` on `VulkanRenderManager::Run` (`VKRRunType::PRESENT`) via `packages/ppsspp-standalone/patches/0015-ppsspp-vulkan-frame-beat.patch` (zero fuzz/offset, mirrors `0007`'s OpenGL `$PP_PSP_BEAT` protocol on `VK_SUCCESS || VK_SUBOPTIMAL_KHR`). Verified `PP_PSP first_frame`, `VK_KHR_display`, exact 9/9 `NEEDED` libs, zero LSE atomics, and bit-for-bit reproducible package lock.
- **`pp-portmouse` ImGui scroll drift (`#2`):** auto-zero resting analog stick centers (ignoring bogus centers >35% from midpoint), widen `PP_PM_DZ_MOVE` (`0.15 → 0.18`) and `PP_PM_DZ_SCROLL` (`0.20 → 0.30`), and defer `EVIOCGRAB` until buttons/d-pad are released (with `1500 ms` fallback) so ports never see stuck inputs.
- **USB Wi-Fi icon when unplugged (`#3`):** `ppwifi` `write_summary()` now emits `present=0/1` for removable USB adapters; `wifi.{h,c}` hides the status-bar icon (`ICON_NONE`) when `present=0` or the configured USB interface is absent.

### Added
- **Keyless Libretro Thumbnails cover-art scraper (`#4`):** added `--has-libretro` and `start --source libretro` to `pp-scrape` using `raw.githubusercontent.com/libretro-thumbnails` CDN directly, with sanitization (`&*/:\`<>?\|"` → `_`), `gamelist.xml` title lookup (for arcade shortnames), and a lazy cached 2-step non-recursive GitHub Trees API index fallback (serialized across workers via `g_lr_fetch_m`, streaming path parser with no token cap). In keyless mode, `scraper_screen.c` hides account/ScreenScraper-only rows and skips sign-in (`Data: Libretro Thumbnails`).

### Verified (Host & Image)
- `paperplane-menu`: `make host unit` (`30812 checks, 0 failed`), `tests/test_scrape.py` (`45 tests, OK` — including 3 ASan/UBSan Libretro tests), `tests/test_menu.py TestScraper` (`18 tests, OK`).
- `paperplane`: `test_patch_series.py` (`10/10 OK`), `test_pkg.py` (`27/27 OK`), `test_mbr.py` (`7/7 OK`), `test_licences.py` (`9 OK, 1 skipped`), `test_ssh.py` (`16/16 OK`), `test_h700_wifi.py` (`16 OK, 3 skipped`), `locks.py check` (`as SPEC says`).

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
