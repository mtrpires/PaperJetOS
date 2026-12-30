# Roadmap

## Shipped — `v0.1.100`–`v0.1.103`
- [x] USB Wi-Fi (`7392:7811`), local-only Ed25519 OTA signing key, Arcade & Neo Geo (`mame2003_plus`, `fbneo`), `768 MiB` ext4 rootfs, Mesa `26.3.3` + experimental PanVK Vulkan `1.3.363`, `pp-portmouse` (`L3+R3` Mouse Mode), and `v0.1.103` fixes (`#1`–`#4`: PPSSPP Vulkan watchdog beat, `pp-portmouse` drift/grab fix, USB Wi-Fi presence icon, keyless Libretro Thumbnails scraper).
- [x] Archived `v0.1.100`–`v0.1.103` images and OTA `.update` packages on GitHub Releases.

---

## `v0.1.104` — PanVK v7 Acceleration, PPSSPP Tier-1, Scraper/Ports Polish, mDNS & GitHub OTA *(shipped & verified on R36S)*
- [x] **PanVK Bifrost `v7` clean driver (`mesa/patches/0004`–`0015`):** port clean non-test patches (`0004`–`0014`) with `batch+desc+zs+1x` enabled by default (bit-exact `9/9` anchors; `+86.7%` *Katamari*, `+24%` *Killzone* matching GLES at `1×` and beating it at `2×`, `4.25×` less *PES 2014* GPU work) plus the 1-line upstream Mesa `26.3.3` fix (`0015`) in `panvk_draw_prepare_vs_copy_desc_job()` (`num_vbs * 2` instead of byte offset `32`). Dual-pass reproducible (`mesa-install.tar.gz` `f7512f7d...`).
- [x] **PPSSPP Tier-1 (`ppsspp-standalone/patches/0016`–`0018` + `run-ppsspp.sh`):** cherry-pick DavPSP's three clean patches (`VulkanRenderManager` rebind early-exit, `32 MiB` VMA block cap, `sceRtcGetCurrentTick` spin-idle skip — credited to `DavPSP (djparentx, GPL-2.0-or-later)`) and tighten `run-ppsspp.sh` defaults (`DepthRasterMode = 2`, `ReplaceTextures = False`, one-time LF/CRLF-safe migration).
- [x] **Scraper & Ports artwork fixes (`pp-scrape`, `port_art.c`):** avoid rate-limited `api.github.com` (`HTTP 403`) failures, raise `LR_CACHE_SLOTS` to `64`, report transient failures as `'E'` (never false `'N'`), handle HTML entities/single quotes/`./`/dot titles/token deduplication, and read top-level `Roms/PORTS/gamelist.xml` `<image>` entries (`512 KiB` limit).
- [x] **Universal port cursor hiding & global port-quit hotkeys (`pp-portcursor`, `pp-portmouse`, `ports.c`):** `libpp-portcursor.so` (`LD_PRELOAD`) hides the DRM cursor at launch across all runtimes (incl. static SDL3), toggled only by `L3+R3`; holding `Start+Select` or `FN+Start` (`800 ms`) quits any port cleanly back to the menu.
- [x] **LAN mDNS hostname (`paperjet.local`, `ppmdns`):** static musl IPv4 mDNS responder advertising `paperjet.local` over Wi-Fi when SSH or Syncthing is active (stopping cleanly on Wi-Fi off/suspend/shutdown).
- [x] **GitHub OTA updates (`manifest/release.json` + signed `paperplane.index`):** points `ppupdate` at `mtrpires/PaperJetOS` GitHub Releases (`sequence=1104`, signed with `r36s-local-1`).

---

## `v0.1.105` — PanVK Phase 2, Vulkan Ports & System Memory/Perf *(planned)*
- **PanVK Gate 6 GPU memory investigation:** attribute and trim the flat `+35.3 MiB` resident GPU BO increase on *Killzone: Liberation* (`+0.0 MiB` on *Katamari* and *PES 2014*; already narrowed to `{P3, P4, P9, P10, P11}` or `P5 batch`).
- **PanVK `v7` shader speed & driver polish:**
  - **Uniforms in registers / push constants (Row 6):** highest remaining GPU leverage (`-26.4%` in `vktest`; `226` vs. `24` vertex UBO loads).
  - **`fp16` mediump lowering (Row 5):** close the fragment ALU gap (`95` vs. `0` `f16` ops).
  - **Driver hardening & upstreaming:** `panvk_wsi.c` AFBC modifier / `DRM_CAP_ASYNC_PAGE_FLIP` audit, `layers-2` fix, `vkcube` `VK_KHR_display` SIGSEGV fix, and upstream Mesa MRs.
- **Vulkan PortMaster ports enablement:**
  - Fix Vulkan detection/loader plumbing for PortMaster ports on Mesa PanVK (ports currently abort looking for `libmali`).
  - Test and validate Vulkan on both the **God of War Collection PSP** port and the **New Super Mario Bros. Wii** port (which ships a Vulkan `dawn` / Aurora backend alongside GLES `vgx`).
- **System-wide R36S memory & userspace wins:**
  - `512 MiB` ZRAM (`lzo-rle`/`lz4`) and `cma=32M`.
  - A/B benchmark per-emulator `MESA_GLTHREAD=true` and `zlib-ng --zlib-compat`.
- **Scraper polish:**
  - Region/alias matching for titles still missed by Libretro Thumbnails (e.g. *Pro Evolution Soccer*) and optional online artwork scraping for Ports.

---

## Backlog (`v0.1.106+`) & Wishlist
- **Vulkan Ports Wishlist:** explore/enable Vulkan backends on ports that stand to gain from PanVK `v7` — **Starship**, **SpaghettiKart**, and **Perfect Dark**.
- **`arm32` port runtime:** evaluate `BennuGD64` / `BennuGD_libretro` vs. an on-demand `armhf` + Mesa squashfs mounted from `/mnt/games` (kernel already has `CONFIG_COMPAT=y`).
- **Additional emulators & PPSSPP follow-ups:**
  - Evaluate `Mupen64Plus-pirry` (threaded Vulkan N64 for Mali-G31) and audit out-of-tree Panfrost patches.
  - Evaluate PPSSPP `GeWorker` (DavPSP Tier-2) only if CPU profiling after `v0.1.104` shows target games CPU-bound in GE display-list decode.
- **PanVK diagnostics:** `u_trace` GPU timeline tracing on `panvk/jm` (currently `csf`/`v10+` only) and BO/mempool page-fault audit against Panfrost's `0001-panfrost-keepmap.patch`.
- **Opt-in mainline DT OPP tuning:** only after userspace and driver wins are measured — GPU `600 MHz`, DMC `786 MHz`, per-bin CPU undervolt with rollback.
