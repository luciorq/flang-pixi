#!/usr/bin/env bash
# Build one package on omicron (macOS, LuLu) without raising LuLu alerts.
#
#   ~/rz/flang-<run>/repo/scripts/mac-stage.sh <package> [target] [rattler-build args...]
#
# The way of working (user decision 2026-12-06, docs/07 "omicron"):
# - the repo copy lives at ~/rz/flang-<run>/repo (LuLu allows ~/rz/*, rules
#   are per executable path); everything a build runs or downloads stays in
#   ~/rz/flang-<run>/: the .pixi env, PIXI_CACHE_DIR, RATTLER_CACHE_DIR,
#   TMPDIR, RB_OUT;
# - pixi itself comes from ~/.pixi/bin (also allowed);
# - lulu-guard.sh checks all of that BEFORE the first network call, so a
#   misplaced tree fails here instead of popping alerts on omicron's screen;
# - no network retries: a blocked try is an alert, so one try, then stop;
# - the shared heavy lock ~/rz/heavy.lock (mkdir + owner.txt, r-zig's
#   protocol) is queued for and released on exit, whatever the result;
# - nice 19, CPU_COUNT capped at half the cores.
# Delete ~/rz/flang-<run> when done; never delete ~/rz.
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd -P)"
R="$(dirname "$repo")"
case "$R" in
  "$(cd "$HOME/rz" 2>/dev/null && pwd -P)"/flang-*) ;;
  *) echo "mac-stage: the repo copy must be ~/rz/flang-<run>/repo (is $repo)" >&2; exit 1 ;;
esac
export PATH="$HOME/.pixi/bin:$PATH"
export PIXI_CACHE_DIR="$R/pcache" RATTLER_CACHE_DIR="$R/rcache" TMPDIR="$R/tmp" RB_OUT="$R/o"
export RATTLER_IO_CONCURRENCY_LIMIT="${RATTLER_IO_CONCURRENCY_LIMIT:-8}"
export CPU_COUNT="${CPU_COUNT:-$(( $(sysctl -n hw.ncpu) / 2 ))}"
mkdir -p "$TMPDIR" "$RB_OUT" "$repo/channel/noarch"
. "$repo/scripts/lulu-guard.sh"
lulu_guard "pixi=$(command -v pixi)" "repo=$repo/x" "PIXI_CACHE_DIR=$PIXI_CACHE_DIR/x" \
  "RATTLER_CACHE_DIR=$RATTLER_CACHE_DIR/x" "TMPDIR=$TMPDIR/x" "RB_OUT=$RB_OUT/x"

L="$HOME/rz/heavy.lock"
# Give other projects' queued waiters (r-zig polls every 5 min) a turn between
# stages of one chain: without a gap, the next stage re-took the lock in the
# same second it was released (E6, 2026-12-06).
sleep "${FLANG_PIXI_LOCK_GAP:-360}"
until mkdir "$L" 2>/dev/null; do sleep 30; done
echo "flang-pixi $(basename "$R") ($*) $(date -u +%FT%TZ); scratch $R; nice 19" > "$L/owner.txt"
trap 'rm -rf "$L"; echo "== lock released $(date -u +%FT%TZ)"' EXIT
echo "== lock taken $(date -u +%FT%TZ)"

cd "$repo"
[[ -f channel/noarch/repodata.json ]] || nice -n 19 pixi exec rattler-index fs channel
nice -n 19 pixi install --locked
nice -n 19 pixi run bash scripts/rb-stage.sh "$@"
echo "== done $(date -u +%FT%TZ)"
