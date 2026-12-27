#!/usr/bin/env bash
# RK3326-only PaperPlane build (r36s-universal) on ARM64 Linux build host: upstream tools/clean_build.sh order minus H700/Bluetooth.
# Usage: build_rk3326.sh [preflight|all]   Env: FORCE="step ..." reruns done steps; DEVICE (default r36s-universal).
set -euo pipefail
W=${W:-$HOME/r36s-paperplane}; PP=$W/paperplane; MENU=$W/paperplane-menu
DEVICE=${DEVICE:-r36s-universal}; MODE=${1:-all}; STEPS=$W/steps
RUN_ID=$(date +%Y%m%d-%H%M%S); LOGS=$W/logs/$RUN_ID
mkdir -p "$STEPS" "$LOGS" "$W/images"; ln -sfn "$LOGS" "$W/logs/latest"
export PATH="$W/tools-bin/sbin:$PATH"
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export DOCKER_HOST=unix://$XDG_RUNTIME_DIR/docker.sock
export PAPERPLANE_BASE=$PP PAPERPLANE_MENU=$MENU PP_DL=$HOME/.cache/paperplane PP_CACHE=$HOME/.cache/paperplane
export PP_JOBS=$(nproc) JOBS=$(nproc) PP_BREW_OPT=$W/tools-bin/opt PYTHONDONTWRITEBYTECODE=1
unset PP_OFFLINE
log() { printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$LOGS/run.log"; }
finish() { local rc=$?; echo "$rc" >"$W/logs/last-exit"; log "EXIT rc=$rc"; }
trap finish EXIT
step() {
  local name=$1; shift
  if [ -f "$STEPS/$name.done" ] && [[ " ${FORCE:-} " != *" $name "* ]]; then log "SKIP  $name ($(cat "$STEPS/$name.done"))"; return 0; fi
  log "START $name"; local t0; t0=$(date +%s); local rc=0
  # Not `|| rc=$?`: bash ignores set -e inside a subshell on the left of || (even an explicit set -e there),
  # which let image() report rc=0 after make_image.sh failed (run 20261225-163309).
  set +e; ( set -euo pipefail; cd "$PP"; "$@" ) >"$LOGS/$name.log" 2>&1 </dev/null; rc=$?; set -e
  local t=$(( $(date +%s) - t0 ))
  printf '%s\t%s\t%s\t%s\n' "$RUN_ID" "$name" "$t" "$rc" >>"$W/logs/times.tsv"
  if [ "$rc" -ne 0 ]; then log "FAIL  $name rc=$rc after ${t}s"; tail -n 40 "$LOGS/$name.log" | tee -a "$LOGS/run.log"; exit "$rc"; fi
  echo "pp=$(git -C "$PP" rev-parse --short HEAD) menu=$(git -C "$MENU" rev-parse --short HEAD) $(date '+%F %T')" >"$STEPS/$name.done"
  log "DONE  $name ${t}s free=$(df -BG --output=avail "$HOME" | tail -n1 | tr -d ' ') $(vcgencmd measure_temp 2>/dev/null) $(vcgencmd get_throttled 2>/dev/null)"
}
debs() { LIBS_MANIFEST=$PP/$1 OUT_ROOT=$PP/$2 tools/fetch_debian_set.sh; }
pkgs() {
  python3 -I tools/pkg.py list | cut -d' ' -f1 | grep -v ':h700$' | grep -vxE 'bluez-alsa|ppbt-audio' >"$LOGS/packages.txt"
  python3 -I tools/pkg.py build $(cat "$LOGS/packages.txt")
  python3 -I tools/pkg.py check $(cat "$LOGS/packages.txt")
}
menu_parts() { cd "$MENU"; sh scripts/fetch_sources.sh; python3 -I scripts/stage_assets.py; python3 -I scripts/build_theme.py; }
media() { cd "$MENU"; PP_VERSION=$(git describe --always --dirty --exclude='*' --abbrev=12) PLATFORM=rk3326 sh scripts/build_media.sh; }
image() {
  local ver out cand=()
  ver=$(git -C "$MENU" describe --always --dirty --exclude='*' --abbrev=12)
  out=$W/images/$DEVICE-pp$(git -C "$PP" rev-parse --short HEAD)-menu$(git -C "$MENU" rev-parse --short HEAD)
  if python3 -I -c 'import json,sys; sys.exit(0 if json.load(open(sys.argv[1]))["default"] is None else 1)' "devices/$DEVICE/default.json"; then cand=(--candidate); fi
  PP_VERSION=$ver tools/make_image.sh --device "$DEVICE" paperplane --rebuild quick "${cand[@]}" --out "$out"
  ls -l "$out"; cat "$out"/*.sha256
}
preflight() {
  [ "$(uname -m)" = aarch64 ] || { echo "not aarch64"; exit 1; }
  docker info --format '{{json .SecurityOptions}}' | grep -q rootless || { echo "docker is not rootless"; exit 1; }
  python3 -I -c "import sys; sys.path.insert(0, '$PP'); from image import common; print('mke2fs', common.find_mke2fs())"
  for r in "$PP" "$MENU"; do
    [ -z "$(git -C "$r" status --porcelain)" ] || { git -C "$r" status --short; echo "$r is dirty"; exit 1; }
    echo "$(basename "$r") $(git -C "$r" branch --show-current) $(git -C "$r" rev-parse --short HEAD)"
  done
  local free; free=$(df -BG --output=avail "$HOME" | tail -n1 | tr -dc 0-9); [ "$free" -ge 10 ] || { echo "only ${free}G free"; exit 1; }
  for t in mformat mcopy mmd lz4 bsdtar rsvg-convert shasum cc make tmux; do command -v "$t" >/dev/null || { echo "missing $t"; exit 1; }; done
  test -f "$PP_BREW_OPT/freetype/include/freetype2/ft2build.h" || { echo "freetype farm missing"; exit 1; }
  (cd "$PP" && python3 -I tools/locks.py check && python3 -I tools/pkg.py list | wc -l && { python3 -I tools/fetch.py check | tail -n 3 || true; })
}
log "run $RUN_ID mode=$MODE device=$DEVICE"; preflight
[ "$MODE" = preflight ] && exit 0
step debs-games debs packages/debian-sets/games-libs.json work/h700-libs
step debs-glvnd debs packages/debian-sets/games-glvnd.json work/h700-glvnd
step debs-ports debs packages/debian-sets/ports-libs.json work/h700-ports-libs
step debs-mesa-build debs packages/mesa/build-debs.json work/mesa-build-debs
step debs-gl-build debs packages/debian-sets/gl-build-debs.json work/gl-build-debs
step kernel-rk3326 tools/build_kernel.sh rk3326 g7
step loader-rk3326 tools/build_loader_rk3326.sh
step mesa tools/build_mesa.sh
step portlibs tools/build_portlibs.sh
step ports tools/build_ports.sh
step packages pkgs
step menu-parts menu_parts
step media-rk3326 media
step "image-$DEVICE" image
for r in "$PP" "$MENU"; do s=$(git -C "$r" status --short); [ -z "$s" ] || { log "WARNING: build changed tracked files in $r:"; echo "$s" | tee -a "$LOGS/run.log"; }; done
log "ALL DONE"
