# Roadmap

## 1. `v0.1.103` — Polish & Keyless Scraper *(built, awaiting on-device QA)*
- [x] Fix PPSSPP Vulkan 25 s watchdog kill (`PPVulkanFrameBeat()` in Vulkan present path — `#1`).
- [x] Fix `pp-portmouse` ImGui scroll drift (auto-zero stick centers, `0.30` scroll deadzone, neutral-before-grab — `#2`).
- [x] Hide Wi-Fi status icon when USB adapter is unplugged (`#3`).
- [x] Keyless Libretro Thumbnails cover-art backend in `pp-scrape` (`#4`).

## 2. PanVK Bifrost `v7` GPU Driver Engineering (Upstream Candidates)
- **Split-DRM `VK_KHR_display` hardening (`panvk_wsi.c`):** audit `rockchip-drm` AFBC modifiers, eliminate any `use_buffer_blit` linear copy, check `DRM_CAP_ASYNC_PAGE_FLIP`.
- **`u_trace` GPU timeline tracing on `panvk/jm`:** Mesa currently supports `u_trace` only on `panvk/csf` (`v10+`).
- **BO/mempool page-fault audit (`panvk_priv_bo.c`, `panvk_mempool.c`):** compare against Panfrost's `0001-panfrost-keepmap.patch`.
- **`pan/bi` shader & register-spill diff:** compare Panfrost GLES vs. PanVK on identical Mali-G31 MC1 workloads (KRAID is Valhall `v9+` only).

## 3. R36S Community Performance & Compatibility
- A/B benchmark userspace wins: per-emulator `MESA_GLTHREAD=true`, PPSSPP `1.20.2` vs `1.20.4`, `512 MiB` ZRAM (`lzo-rle`/`lz4`), `cma=32M`, `zlib-ng --zlib-compat`.
- Evaluate `Mupen64Plus-pirry` (threaded Vulkan N64 for Mali-G31) and inspect out-of-tree Panfrost patches.
- Evaluate `arm32`-only port options (`BennuGD64` / `BennuGD_libretro` vs. on-demand `armhf` + Mesa squashfs on `/mnt/games` — kernel already has `CONFIG_COMPAT=y`).
- Only after userspace/driver wins are measured: explore safe opt-in mainline DT OPP changes (GPU `600 MHz`, DMC `786 MHz`, per-bin CPU undervolt with rollback).

## 4. Networking & Usability
- **LAN mDNS hostname (`paperjet.local`):** advertise `paperjet.local` over mDNS whenever SSH or Syncthing is enabled from the options menu so SSH (`root@paperjet.local`) and Syncthing's web UI (`https://paperjet.local:<port>`) work without looking up a changing DHCP IP.
