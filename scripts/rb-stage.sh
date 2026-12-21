#!/usr/bin/env bash
# Build one package with standalone rattler-build (the ONLY supported build
# path since 2026-09-18 — `pixi publish` ignores variants.yaml, see pixi.toml)
# and copy the result into ./channel/<subdir>.
#
#   scripts/rb-stage.sh <package> [target_platform] [extra rattler-build args...]
#
# Env: RB_OUT   output/work dir (default: $RB_OUT_DEFAULT below; keep it on
#               /data on gamma). Work trees under it are removed on success.
#      RB_TEST  native|skip (default: native, or skip when cross-building)
set -euo pipefail
pkg="${1:?package}"; shift || true
root="$(cd "$(dirname "$0")/.." && pwd)"
host="${RB_BUILD_PLATFORM:-$(pixi info --json 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin)["platform"])' 2>/dev/null || true)}"
# RB_BUILD_PLATFORM=osx-64 on an Apple Silicon host = the Rosetta "native"
# osx-64 build (tests run under Rosetta) instead of an arm64->x86_64 cross.
target="${1:-$host}"; [[ $# -gt 0 ]] && shift
[[ -n "$target" ]] || { echo "cannot determine platform; pass it explicitly" >&2; exit 1; }
# Always pass --build-platform: with RB_BUILD_PLATFORM=osx-64 on Apple Silicon
# it is what makes rattler-build treat the Rosetta build as native (build ==
# target) instead of an osx-arm64 -> osx-64 cross (first flang-rt build 4).
bp=(--build-platform "$host")
if [[ "$target" == "$host" ]]; then test="${RB_TEST:-native}"; else test="${RB_TEST:-skip}"; fi
RB_OUT_DEFAULT="$root/rb-out"; [[ -d /data/gamma/luciorq/workspaces ]] && RB_OUT_DEFAULT=/data/gamma/luciorq/workspaces/temp/rb-out
out="${RB_OUT:-$RB_OUT_DEFAULT}"; mkdir -p "$out"
# omicron's LuLu: no network from outside its allowed dirs (scripts/lulu-guard.sh).
. "$root/scripts/lulu-guard.sh"
lulu_guard "rattler-build=$(command -v rattler-build)" "repo=$root/x" "RB_OUT=$out/x" \
  "TMPDIR=${TMPDIR:-/tmp}/x" "RATTLER_CACHE_DIR=${RATTLER_CACHE_DIR:-$HOME/Library/Caches/rattler}/x" \
  "PIXI_CACHE_DIR=${PIXI_CACHE_DIR:-$HOME/Library/Caches/rattler}/x"
# A failed stage leaves its work tree behind; clear it BEFORE building too
# (2026-10-07: a failed attempt's 20 GB work dir filled kappa's disk).
rm -rf "$out/bld"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) chan="file:///$(cygpath -m "$root")/channel";; *) chan="file://$root/channel";; esac
echo "== rattler-build $pkg -> $target (build $host, test=$test, out=$out)"
# The release's fixed epoch (docs/10 2026-12-08/09): SOURCE_DATE_EPOCH if set,
# else `source_date_epoch` in scripts/build-alignment.json. Used twice: the
# solver sees conda-forge as of that moment (--exclude-newer; a build tool's
# dependency published between two builds made their rendered recipes differ,
# libcurl 8.23.0 vs 8.24.0, 2026-12-09), and canonicalize-conda.py stamps it.
epoch="${SOURCE_DATE_EPOCH:-$(python -c 'import json,sys; print(json.load(open(sys.argv[1]))["source_date_epoch"])' "$root/scripts/build-alignment.json")}"
[[ "$epoch" =~ ^[0-9]+$ ]] || { echo "rb-stage: no epoch (SOURCE_DATE_EPOCH or source_date_epoch in build-alignment.json)" >&2; exit 1; }
exclude_newer=$(python -c 'import datetime,sys; print(datetime.datetime.fromtimestamp(int(sys.argv[1]), datetime.UTC).strftime("%Y-%m-%dT%H:%M:%SZ"))' "$epoch")
# Recipes are packages/<pkg>/recipe/recipe.yaml, except flang-zig-wasm: a
# second recipe beside flang-zig's that reuses its build.sh and variants
# (decision 28b; outputs flang-zig-wasm32 and flang-zig-wasm64, linux-64).
recipe_dir="$root/packages/$pkg/recipe"; recipe_file="$recipe_dir/recipe.yaml"; outputs=("$pkg")
if [[ "$pkg" == flang-zig-wasm ]]; then
  recipe_dir="$root/packages/flang-zig/recipe"; recipe_file="$recipe_dir/wasm.yaml"
  outputs=(flang-zig-wasm32 flang-zig-wasm64)
fi
# Decision 30a (2026-12-16): on linux, no address-space randomization for the
# whole build tree. zig 0.17.1's x86_64 codegen can depend on addresses (libs
# S8-F59: libssh kex.c at -O3 gave one of two objects, ~1 compile in 6 with
# ASLR on, 30 of 30 identical with it off). setarch -R sets
# ADDR_NO_RANDOMIZE, which every child process inherits. A host that refuses
# it (e.g. Docker's default seccomp profile) stops the build rather than
# building with ASLR silently on. macOS and Windows: unchanged.
norand=()
if [[ "$(uname -s)" == Linux ]]; then
  setarch "$(uname -m)" -R true || { echo "rb-stage: setarch -R refused on this host (decision 30a)" >&2; exit 1; }
  norand=(setarch "$(uname -m)" -R)
fi
${norand[@]+"${norand[@]}"} rattler-build build --exclude-newer "$exclude_newer" \
  --recipe "$recipe_file" \
  --variant-config "$recipe_dir/variants.yaml" \
  --target-platform "$target" ${bp[@]+"${bp[@]}"} --test "$test" \
  -c "$chan" -c conda-forge --output-dir "$out" "$@"
# Tripwire: the package must not declare a C-stdlib floor above the recipe's
# c_stdlib_version (the class of defect the pixi-publish path shipped).
# <name>-<digit>: flang-zig-* would also match flang-zig-wasm32-*.
built=""; for o in "${outputs[@]}"; do built="$built $(ls -t "$out/$target"/${o}-[0-9]*.conda | head -1)"; done
# flang-rt-zig's recipe has a second output since 23.1.5 build 0: libomp.
[[ "$pkg" == flang-rt-zig ]] && built="$built $(ls -t "$out/$target"/llvm-openmp-[0-9]*.conda | head -1)"
# shellcheck disable=SC2086
pixi exec --spec "python>=3.14" --spec pyyaml python "$root/scripts/check-stdlib-floor.py" "$recipe_dir/variants.yaml" $built
# osx packages are not relinked (recipes: binary_relocation false on osx,
# docs/10 2026-12-08), so nothing rewrites an absolute load path: check.
# shellcheck disable=SC2086
python "$root/vendor/zig-toolchain-core/tools/check-macho-relocatable/check-macho-relocatable.py" $built
# Reproducible packages (docs/10 2026-12-07): rewrite the per-build
# provenance (timestamps, local paths) to fixed values BEFORE the package
# enters the channel, so later stages record canonical dependency hashes.
# The output dir and the local channel both map to /rb-out: CI uses one
# directory for both, and the packages must match across the two.
# The epoch: SOURCE_DATE_EPOCH if set, else the release's fixed
# `source_date_epoch` in scripts/build-alignment.json. Python from the locked
# env (pixi run), so the zstd library version is pinned.
# shellcheck disable=SC2086
python "$root/vendor/zig-toolchain-core/tools/canonicalize-conda/canonicalize-conda.py" --epoch "$epoch" \
  --map "$out=/rb-out" --map "$root/channel=/rb-out" $built
# rattler-build also solves from its output dir as a channel: its index still
# holds the pre-canonical hashes, so re-index it (a stale entry failed the
# next stage with "hash mismatch", 2026-12-07).
pixi exec rattler-index fs "$out" --force
pixi exec --spec "python>=3.14" python "$root/scripts/publish-crossbuilt.py" "$out/$target" "$root/channel/$target"
# Keep src_cache: it holds the ~200 MB LLVM tarball every stage re-fetches
# otherwise (a transient GitHub error killed an omicron chain at stage 2 on
# 2026-09-30). Work trees are the space hogs; those go.
rm -rf "$out/bld"
