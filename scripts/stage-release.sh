#!/usr/bin/env bash
# Stage a generation built on the trusted hosts (gamma / omicron / kappa) as
# a GitHub PRE-RELEASE so the `test` workflow can exercise it on GitHub's
# native runners before anything reaches prefix.dev. Run on gamma.
#
#   scripts/stage-release.sh <version> [tag]        # default tag: staging-<version>-<YYYYMMDD>
#   scripts/stage-release.sh 23.1.5 --dry-run
#
# Collects <subdir>/*-<version>-*.conda from gamma's own channel and from
# the macOS and Windows hosts' channels (ssh config names; agent must be
# loaded): STAGE_OSX_SRC (rsync source, default
# omicron:projects/flang-pixi/channel) and STAGE_WIN_SRC (ssh host and
# Windows path, default kappa:C:/Users/admin/projects/flang-pixi/channel).
# Set either to an empty string to skip those subdirs, e.g. when CI built
# them (the release path since 2026-12-17). Uploads them as assets named
# <subdir>--<file>.conda (release assets are flat), then prints the
# `gh workflow run` line. Promotion to universe happens from the workflow
# (promote: true) once every platform is green. Delete the pre-release
# afterwards: gh release delete <tag> --yes --cleanup-tag
set -euo pipefail
ver="${1:?version, e.g. 23.1.5}"; shift || true
tag="staging-${ver}-$(date +%Y%m%d)"; dry=0
for a in "$@"; do case "$a" in --dry-run) dry=1 ;; *) tag="$a" ;; esac; done
root="$(cd "$(dirname "$0")/.." && pwd)"
stage="${STAGE_DIR:-/data/gamma/luciorq/workspaces/temp/staging-$tag}"
mkdir -p "$stage"

collect() { # collect <subdir> <local-dir-with-conda-files>
  local sd="$1" dir="$2" n=0
  # consumer set only: llvm-zig is a build-time input and is never tested or published
  for f in "$dir"/{lld-zig,flang-zig,flang-rt-zig,llvm-openmp}-"$ver"-*.conda; do [[ -e "$f" ]] || continue; cp -n "$f" "$stage/${sd}--$(basename "$f")"; n=$((n+1)); done
  echo "  $sd: $n file(s) from $dir"
}
echo "== collecting version $ver into $stage"
for sd in linux-64 linux-aarch64; do collect "$sd" "$root/channel/$sd"; done
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
osx_src="${STAGE_OSX_SRC-omicron:projects/flang-pixi/channel}"
win_src="${STAGE_WIN_SRC-kappa:C:/Users/admin/projects/flang-pixi/channel}"
[[ -n "$osx_src" ]] && for sd in osx-64 osx-arm64; do
  mkdir -p "$tmp/$sd"; rsync -a --include="lld-zig-$ver-*.conda" --include="flang-zig-$ver-*.conda" --include="flang-rt-zig-$ver-*.conda" --include="llvm-openmp-$ver-zig_*.conda" --exclude="*" "$osx_src/$sd/" "$tmp/$sd/" && collect "$sd" "$tmp/$sd"
done
win_host="${win_src%%:*}"; win_dir="${win_src#*:}"
[[ -n "$win_src" ]] && for sd in win-64 win-arm64; do
  mkdir -p "$tmp/$sd"
  for f in $(ssh "$win_host" "dir /b ${win_dir//\//\\}\\$sd" | tr -d '\r' | grep -E "^(lld-zig|flang-zig|flang-rt-zig|llvm-openmp)-$ver-.*\.conda$"); do
    scp -q "$win_src/$sd/$f" "$tmp/$sd/$f"
  done
  collect "$sd" "$tmp/$sd"
done
ls -la "$stage"
if [[ $dry -eq 1 ]]; then echo "(dry run — nothing uploaded)"; exit 0; fi

if ! gh release view "$tag" >/dev/null 2>&1; then
  gh release create "$tag" --prerelease --title "staging $ver ($tag)" \
    --notes "Untested $ver packages built on gamma/omicron/kappa, staged for the \`test\` workflow. Not for consumption; deleted after promotion."
fi
gh release upload "$tag" "$stage"/*.conda --clobber
echo
echo "staged. Now run:"
echo "  gh workflow run test.yml -f source=release:$tag -f version=$ver"
echo "and, once green:"
echo "  gh workflow run test.yml -f source=release:$tag -f version=$ver -f promote=true"
