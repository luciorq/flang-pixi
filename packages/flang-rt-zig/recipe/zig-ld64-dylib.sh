#!/usr/bin/env bash
# Mach-O dylib link with ld64.lld instead of zig's own linker: what
# conda-forge's zig does for -fuse-ld=lld (docs/16 D7), which upstream zig
# ignores. Why: zig's Mach-O linker exports ___dso_handle from every dylib
# (src/link/MachO/InternalObject.zig: N_SECT|N_EXT, no N_PEXT), and a dylib
# exporting it breaks Apple ld's link of an archive's static initializer on
# the same line (docs/16 §3d: `flang -fopenmp` with libflang_rt.runtime.a and
# -lomp). lld keeps it private. Called by the zig-cc/zig-c++ shims for a
# `-dynamiclib`/`-shared` link that carries -fuse-ld=lld on a macOS target.
# Translates the compiler-driver link line CMake produces into ld64.lld
# options; compile-only flags are dropped. Needs ZIG_LD64_LLD (lld-zig's
# ld64.lld), ZIG_SHIM_TARGET (<arch>-macos.<floor>-none) and an SDK (-L
# <sdk>/usr/lib on the line, or xcrun).
set -euo pipefail
: "${ZIG_LD64_LLD:?no ld64.lld (lld-zig) for the -fuse-ld=lld dylib link}"
case "${ZIG_SHIM_TARGET:-}" in
  aarch64-macos.*) arch=arm64 ;;
  x86_64-macos.*)  arch=x86_64 ;;
  *) echo "zig-ld64-dylib: ZIG_SHIM_TARGET=${ZIG_SHIM_TARGET:-} is not a macOS target" >&2; exit 1 ;;
esac
floor="${ZIG_SHIM_TARGET#*-macos.}"; floor="${floor%-none}"
# The linked SDK version goes into LC_BUILD_VERSION (and so into the content
# hash ld64.lld makes the UUID from): the host's xcrun SDK made libomp.dylib
# differ between omicron (26.4) and the CI runner (15.5), docs/10 2026-12-09.
# Pin it to the deployment floor, as the compile shims do for objects.
sdkver="$floor"
out=(-dylib -arch "$arch" -platform_version macos "$floor" "$sdkver")
inputs=(); nxt=
for a in "$@"; do
  if [[ -n "$nxt" ]]; then
    case "$nxt" in keep) out+=("$a") ;; esac
    nxt=; continue
  fi
  case "$a" in
    -o|-install_name|-current_version|-compatibility_version|-exported_symbols_list|-unexported_symbols_list|-framework)
      out+=("$a"); nxt=keep ;;
    -target|-isysroot|-arch|-include|-isystem|-I|-D|-U|-MF|-MT|-MQ|-x|-Xclang)
      nxt=drop ;;
    -Wl,*) IFS=, read -ra w <<< "${a#-Wl,}"; out+=("${w[@]}") ;;
    # libSystem and its aliases come from zig's bundled libSystem.tbd below,
    # not the host SDK: the SDK's tbd version went into LC_LOAD_DYLIB
    # (1356 on omicron, 1351 on the CI runner, docs/10 2026-12-09).
    -lSystem|-lc|-lm|-lpthread|-ldl) ;;
    -L*|-l*) out+=("$a") ;;
    -dynamiclib|-shared|-fuse-ld=*) ;;
    -*) ;;  # compile/driver-only flags (-O*, -f*, -W*, -m*, -g*, --target=...)
    *.o|*.a|*.dylib|*.tbd) inputs+=("$a") ;;
    *) ;;
  esac
done
# zig's compiler_rt, which zig's own link adds and libSystem does not cover
# (___divsc3/___divdc3 from libomp's complex atomics): built once per target
# from the same zig's lib/compiler_rt.zig, linked last. -fstrip: without it
# ld64.lld writes debug-map stabs naming this build-time archive into the
# dylib (E3 try 9, 2026-12-06).
: "${ZIG:?ZIG (the upstream zig) unset}"
crt="${ZIG_SHIM_DIR:-${TMPDIR:-/tmp}}/libcompiler_rt-${ZIG_SHIM_TARGET}.a"
if [[ ! -f "$crt" ]]; then
  "$ZIG" build-lib -target "$ZIG_SHIM_TARGET" -mcpu=baseline -O ReleaseFast -fPIC -fstrip \
    "$(dirname "$ZIG")/lib/compiler_rt.zig" --name compiler_rt -femit-bin="$crt"
fi
# -S: no debug map at all, so the LC_UUID cannot follow input paths (docs/10
# 2026-12-08, reproducible builds).
sys_tbd="$(dirname "$ZIG")/lib/libc/darwin/libSystem.tbd"
[[ -f "$sys_tbd" ]] || { echo "zig-ld64-dylib: no $sys_tbd" >&2; exit 1; }
exec "$ZIG_LD64_LLD" -S "${out[@]}" "${inputs[@]}" "$crt" "$sys_tbd"
