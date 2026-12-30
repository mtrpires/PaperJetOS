# Changelog

All notable changes for PaperJetOS (R36S Panel 4, RK3326). Dates are UTC/local build dates.

## [0.1.104] — 2026-12-30 *(verified on R36S)*

Fork tags: [`paperplane@v0.1.104`](https://github.com/mtrpires/paperplane/releases/tag/v0.1.104) (`c54dbc5`) · [`paperplane-menu@v0.1.104`](https://github.com/mtrpires/paperplane-menu/releases/tag/v0.1.104) (`630236d`) · build id `pp-d5ea8a75` (`sequence=1104`).

Artifacts:
- Image: `r36s-universal-paperplane-pp-d5ea8a75.img` (`1090519040` bytes, SHA-256 `e1649a473df12a1dfe571b3f03797d6c6a1191e82be3499af26bc92423776bb6`)
- Manifest: `r36s-universal-paperplane-pp-d5ea8a75.manifest.json` (`773606` bytes, SHA-256 `25f549e72485776ac156dcbbb7f2a45370a61e04231f02f23203da9c135b8121`)
- Signed OTA: `paperplane-r36s-universal-0.1.104.update` (`168454296` bytes / `160.7 MiB`, SHA-256 `5dbca09ab82599f7eab7d562bf2f3adaffa54c9c2a42f55ccb0adfd96e433b3c`, key `r36s-local-1`, `system_bytes=805306368`)
- Signed index: `paperplane.index` (`478` bytes, SHA-256 `b2a4cdef54dd9c4ef5782d0528e8fc64ba91f67d000155000c9769b93b3eef7e`, base `https://github.com/mtrpires/PaperJetOS/releases/download/v0.1.104`)

Ext4 rootfs: `768.00 MiB` (`196608` blocks, `70066` free = `273.70 MiB` free after `mke2fs`, `13935` free inodes).

### Added
- **PanVK Bifrost `v7` clean driver acceleration (`packages/mesa/patches/0004`–`0015`):** clean non-test patches `0004`–`0014` (`batch`, `desc`, `zs`, and `1x` enabled unconditionally by default; zero test/benchmark hooks) plus the 1-line upstream Mesa `26.3.3` fix `0015` in `panvk_draw_prepare_vs_copy_desc_job()` (`num_vbs * 2`). Built dual-pass reproducibly (`built_twice_identical=True`, `mesa-install.tar.gz` `9017963` bytes SHA-256 `f7512f7d796551d87ce13c5f41299209e2411725c4d82ba518009642fd77d5b3`, `libvulkan_panfrost.so` `16428952` bytes SHA-256 `267382f8a91d279690a133aaa6789f867121a5f1e21d3176f5609a37e8444214`).
- **PPSSPP Tier-1 (`packages/ppsspp-standalone/patches/0016`–`0018`, credited to `DavPSP (djparentx, GPL-2.0-or-later)`):** `VulkanRenderManager` early-exit rebind scan (`0016`), `32 MiB` VMA block cap (`0017`), and `sceRtcGetCurrentTick` spin-idle skip (`0018`, capping `rtcSpinStreak` at `4` and re-reading `CoreTiming::GetTicks(currentMIPS)` after `CoreTiming::Idle()`). Built with `-mcpu=cortex-a35` (`210/210` SDL3, `1236/1236` PPSSPP compile lines; `ppsspp-standalone.tar` `31242240` bytes SHA-256 `9eb024474da7385ddbbc188da77aa53e4c5c5e75d03cd3a8165b12f88c3cc130`).
- **Universal port cursor hiding (`packages/pp-portcursor`, `libpp-portcursor.so`):** `LD_PRELOAD` DRM cursor interceptor (`67488` bytes, SHA-256 `ea5ddd6c578357c6983b3e618aaf32b562992624894ecef45b560373d71138d8`, `DT_NEEDED=[libc.so.6]`, `-mcpu=cortex-a35`) covering all port runtimes including static SDL3; hides cursor at launch, shows only while `L3+R3` Mouse Mode is toggled ON, checks `S_ISCHR` major `226`, preserves `errno`, avoids `close()`/`g_mu` self-deadlock, and tracks `build_id` via `image/root.py`.
- **`paperjet.local` IPv4 mDNS responder (`packages/ppmdns`):** static musl AArch64 binary (`66520` bytes, SHA-256 `c27ef5ac16393185fe07a941a8bec8d67dcce1054fbb8f3249da32a1a91cda66`, `-mcpu=cortex-a35`) advertising `paperjet.local` over Wi-Fi when SSH or Syncthing is active (strict `iface` matching, stale-IP cleanup, RFC 6762 §6.7 legacy unicast support, zombie-aware PID check, stopped cleanly in `ppwifi` suspend/off/shutdown).
- **GitHub Releases OTA configuration (`manifest/release.json`):** points `ppupdate` at `mtrpires/PaperJetOS` GitHub Releases (`update_stable`, `update_beta`, `update_files`) with verified signed `paperplane.index` and Ed25519 key `r36s-local-1`.

### Changed
- **`run-ppsspp.sh` defaults:** sets `DepthRasterMode = 2` and `ReplaceTextures = False` on fresh configs and applies a one-time LF/CRLF-safe POSIX `awk` migration to pre-existing `[Graphics]` sections (tracked via `.pp-104-defaults` so subsequent user edits stay intact).
- **Port-quit & Mouse Mode hotkeys (`portmouse_logic.c`, `pp_portmouse.c`):** `L3+R3` alone toggles Mouse Mode on/off; holding **`Start+Select`** or **`FN+Start`** for `800 ms` quits any port cleanly back to the menu (with `port-pgid` retry and zombie-aware group wait).

### Fixed
- **Libretro scraper multi-game failures (`pp_scrape.c`):** switches index lookup away from rate-limited `api.github.com` (`HTTP 403`), raises `LR_CACHE_SLOTS` (`16 → 64`) without evicting live slots, propagates explicit `M_OK`/`M_NONE`/`M_FAILED`/`M_END` from `lr_index_load()` with bounded retry on transient errors (so temporary `5xx` errors report `'E'`, never false `'N'`), handles HTML entities, single-quoted `href='...'`, leading `./`, dot titles, and duplicate-token deduplication.
- **Ports artwork fallback (`port_art.{h,c}`):** reads top-level `Roms/PORTS/gamelist.xml` `<image>` entries (lower precedence than `port.json` and subfolder `gameinfo.xml`) and raises `PP_PORT_FILE_MAX` to `512 KiB`.

### Verified (Host & Build)
- `paperplane`: `locks.py check` OK, `pkg.py check` `33/33 as pinned`, `tests/unit` `475/475 OK (skipped=8)` (incl. `test_pp_portcursor` `2/2`, `test_patch_series` `10/10`, `test_licences` `9/9`, `test_pkg` `27/27`, `test_build_code` `3/3` covering `r36s-universal`), `test_ssh` `16/16 OK`, `test_netapps` `Pins` `5/5` & `Staging` `4/4 OK`, `ppmdns --self-test` OK, GitHub Releases `curl -C -` `HTTP/2 302 → 206` verified (`first96_equal=True`), `make_update.py verify` & `verify-index` OK.
- `paperplane-menu`: `make unit` (`30829 checks, 0 failed`), `test_scrape.py` (`49/49 OK`), `TestScraper` (`18/18 OK`), `test_psp_standalone.py` (`44/44 OK`), `test_rk3326.py` (`16/16 OK`), `test_rk3326_ports.py` (`11/11 OK`).
- Note: Gate 6 *Killzone: Liberation* `+35.3 MiB` resident GPU memory investigation remains deferred to `v0.1.105`.

### On-Device Test Checklist & 3-Tier Rollback
1. **Install:** stage `paperplane-r36s-universal-0.1.104.update` atomically to `GAMES/Update/`, run `/usr/sbin/ppupdate check /mnt/games`, and install via **`Settings → Update`**.
2. **Smoke checks:**
   - **PanVK `v7`:** enable `Vulkan (beta)`, launch PSP games, verify clean rendering and no `panfrost` GPU fault in logs.
   - **PPSSPP Tier-1:** confirm `DepthRasterMode = 2` and `ReplaceTextures = False` migrated once, and user changes persist across relaunch.
   - **Scraper & Ports art:** run keyless Libretro scrape across 2+ games; confirm top-level `Roms/PORTS/gamelist.xml` artwork renders.
   - **Ports cursor & quit hotkeys:** launch a port (incl. static SDL3), confirm cursor hidden at start, toggled only by `L3+R3`, and clean exit on `800 ms` hold of `Start+Select` or `FN+Start`.
   - **`paperjet.local`:** enable SSH or Syncthing on Wi-Fi, verify `paperjet.local` resolves on LAN and stops on Wi-Fi off/suspend.
   - **OTA check:** confirm `Settings → Update` parses `mtrpires/PaperJetOS` GitHub Releases index cleanly.
3. **3-tier rollback:**
   - **Tier 1 (before install):** delete staged `.update` from `GAMES/Update/`.
   - **Tier 2 (failed boot after install):** `ppupdate` writes strictly to the inactive A/B partition with `TRIAL_TRIES=1`; power-cycle once to return automatically to untouched `v0.1.103`.
   - **Tier 3 (booted to menu, want `v0.1.103` back):** re-install `v0.1.103` `.update` from GitHub Releases (or swap in your untouched spare backup SD card).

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
