#!/usr/bin/env bash
#
# Stage 1 (unix): LLVM + MLIR + Clang + LLD, compiled with zig.
#
# READ docs/03-zig-toolchain-reference.md BEFORE EDITING. The three facts that
# drive everything in this file:
#
#   1. The conda-forge zig activation exports ZIG_CC / ZIG_CXX / ZIG_AR /
#      ZIG_RANLIB / ZIG_ASM / ZIG_LLD. It does NOT set CC / CXX. If you do not
#      point CMake at $ZIG_CC yourself, CMake silently finds the system gcc.
#   2. The zig wrappers filter the flags conda's gcc activation normally sets
#      (-march=, -fstack-protector-strong, -fno-plt, -stdlib=, -lgcc_s, ...).
#      Passing conda's stock CFLAGS/CXXFLAGS through is therefore noise at best
#      and misleading at worst. We start from a clean slate.
#   3. zig needs a writable global cache directory or it aborts with
#      AppDataDirUnavailable. The build sandbox may have no HOME.
#
set -euxo pipefail

# --- 3. zig cache ------------------------------------------------------------
export ZIG_GLOBAL_CACHE_DIR="${ZIG_GLOBAL_CACHE_DIR:-${SRC_DIR}/.zig-global-cache}"
mkdir -p "${ZIG_GLOBAL_CACHE_DIR}"

# --- upstream zig (zig_source == upstream; docs/19 §6a) ----------------------
# The ziglang.org archive is unpacked into $SRC_DIR/zig-upstream (recipe
# source list). Shims in place of conda's wrappers (docs/16 D3), with the
# defaults those inject: -mcpu=baseline unless the caller gives -mcpu=/-march=,
# and -target $ZIG_SHIM_TARGET unless the caller gives a target, and always
# -fno-sanitize=undefined first (zig cc's UBSan traps in unoptimized
# compiles would leave __ubsan_* references in our static archives; rzig and
# libs-zig-pixi's zig-toolchain pass the same default). On macOS a
# conda-form target (*-apple-darwin*, what CMAKE_*_COMPILER_TARGET carries for
# compiler-rt) is rewritten to $ZIG_SHIM_TARGET, the zig form that keeps the
# deployment floor (docs/16 D4; plain zig targets the build host, D2). One
# silent flag drop of conda's (D5) is kept: --exclude-libs, see the case below.
if [[ "${ZIG_SOURCE:-conda}" == upstream ]]; then
  ZIG="${SRC_DIR}/zig-upstream/zig"
  [[ -x "${ZIG}" ]] || { echo "ERROR: upstream zig not unpacked at ${ZIG}" >&2; exit 1; }
  case "${target_platform}" in
    osx-arm64) export ZIG_SHIM_TARGET="aarch64-macos.${MACOSX_DEPLOYMENT_TARGET:-11.0}-none" ;;
    osx-64)    export ZIG_SHIM_TARGET="x86_64-macos.${MACOSX_DEPLOYMENT_TARGET:-11.0}-none" ;;
  esac  # linux: set with ZIG_LINUX_ABI_TARGET below
  _shims="${SRC_DIR}/zig-shims"; mkdir -p "${_shims}"
  for _t in cc c++; do
    cat > "${_shims}/zig-${_t}" <<SHIM
#!/usr/bin/env bash
# llvm-zig: upstream zig ${_t} shim (docs/19 §6a.3 B)
cpu=-mcpu=baseline; tgt=; nxt=; lld=; dylib=; drop=0; link=x; args=()
for a in "\$@"; do
  if (( drop > 0 )); then drop=\$((drop - 1)); continue; fi
  if [[ -n "\$nxt" ]]; then
    nxt=; [[ "\$a" == *-apple-darwin* && -n "\${ZIG_SHIM_TARGET:-}" ]] && a="\$ZIG_SHIM_TARGET"
    args+=("\$a"); continue
  fi
  case "\$a" in
    -mcpu=*|-march=*) cpu= ;;
    -fuse-ld=lld) lld=x ;;
    -dynamiclib|-shared) dylib=x ;;
    -c|-S|-E|-M|-MM|-fsyntax-only) link= ;;
    # --exclude-libs ALL (MLIR's runtime libs, Linux): zig rejects it; conda's
    # zig dropped it (llvm-zig 0 exports ~2,300 LLVM symbols from them), so
    # drop it here too, in all three spellings CMake emits.
    -Wl,--exclude-libs,*|-Wl,-exclude-libs,*) continue ;;
    --exclude-libs|-exclude-libs)
      [[ "\${args[-1]:-}" == -Xlinker ]] && unset 'args[-1]'; drop=2; continue ;;
    -target) tgt=x; nxt=x ;;
    --target=*-apple-darwin*|-target=*-apple-darwin*)
      tgt=x; [[ -n "\${ZIG_SHIM_TARGET:-}" ]] && a="--target=\$ZIG_SHIM_TARGET" ;;
    --target=*|-target=*) tgt=x ;;
  esac
  args+=("\$a")
done
# -fuse-ld=lld on a macOS dylib link: ld64.lld, as conda's zig does (D7);
# upstream zig ignores the flag and its linker exports ___dso_handle.
if [[ -n "\$lld" && -n "\$dylib" && "\${ZIG_SHIM_TARGET:-}" == *-macos.* ]]; then
  exec "${_shims}/zig-ld64-dylib" "\${args[@]}"
fi
pre=(-fno-sanitize=undefined)
# Reproducible builds (docs/10 2026-12-07): the build directories, which
# differ per build, are mapped to fixed paths in __FILE__ and debug info.
pre+=(-ffile-prefix-map=${SRC_DIR}=/usr/src/llvm-zig -ffile-prefix-map=${PREFIX}=/opt/prefix -ffile-prefix-map=${BUILD_PREFIX}=/opt/build-prefix)
# Linux link lines: zig compiles glibc's start files itself, outside these
# flags, and their debug info records the build directory (llvm-zig's
# libexec utilities carried it, docs/10 2026-12-07); drop debug info at link.
[[ -n "\$link" && "${target_platform}" == linux-* ]] && pre+=(-Wl,--strip-debug)
# macOS link lines: zig's Mach-O UUID hashes the debug map (N_OSO, the input
# objects' absolute paths), so it followed the build directory even though
# the binaries are stripped later (omicron vs CI, 2026-12-08). -S: no debug map.
[[ -n "\$link" && "${target_platform}" == osx-* ]] && pre+=(-Wl,-S)
# macOS compile lines: CMake passes -isysroot <host SDK> on Apple hosts, and
# clang then writes the host SDK's version into every object's
# LC_BUILD_VERSION (26.4 on omicron, 15.5 on the CI runner: the static
# libraries differed, 2026-12-08). Pin it to the deployment target.
[[ -z "\$link" && "${target_platform}" == osx-* ]] && pre+=(-Xclang -target-sdk-version=${MACOSX_DEPLOYMENT_TARGET:-11.0})
[[ -n "\$cpu" ]] && pre+=("\$cpu")
[[ -z "\$tgt" && -n "\${ZIG_SHIM_TARGET:-}" ]] && pre+=(-target "\$ZIG_SHIM_TARGET")
exec "${ZIG}" ${_t} "\${pre[@]}" "\${args[@]}"
SHIM
  done
  # macOS dylib links that ask for lld (libomp, docs/16 §3d): zig-ld64-dylib.sh.
  install -m 755 "${RECIPE_DIR}/zig-ld64-dylib.sh" "${_shims}/zig-ld64-dylib"
  [[ -x "${BUILD_PREFIX}/bin/ld64.lld" ]] && export ZIG_LD64_LLD="${BUILD_PREFIX}/bin/ld64.lld"
  export ZIG_SHIM_DIR="${_shims}"
  # Deterministic archives (docs/10 2026-12-08): LLVM's ar / ranlib default
  # to real timestamps and uids on Darwin (omicron's and the CI runner's .a
  # files differed in the member headers); D / -D everywhere (the default
  # elsewhere anyway). ar's first argument is its operation-and-modifier word.
  cat > "${_shims}/zig-ar" <<SHIM
#!/bin/sh
case "\$1" in -*|*U*|"") exec "${ZIG}" ar "\$@" ;; esac
op="\$1"; shift
exec "${ZIG}" ar "\${op}D" "\$@"
SHIM
  printf '#!/bin/sh\nexec "%s" ranlib -D "$@"\n' "${ZIG}" > "${_shims}/zig-ranlib"
  # Apple hosts: LLVM's CMake (UseLibtool.cmake, Apple host AND target) makes
  # static libraries with `xcrun libtool -static`, not CMAKE_AR, and Apple's
  # libtool writes the real time and uid into every member header (omicron's
  # and the CI runner's .a files differed, 2026-12-08). This stand-in (given
  # as CMAKE_LIBTOOL on osx) runs zig ar in deterministic Darwin format.
  cat > "${_shims}/zig-libtool" <<SHIM
#!/usr/bin/env bash
out=; objs=()
while ((\$#)); do
  case "\$1" in
    -static|-no_warning_for_no_symbols) ;;
    -V) echo "flang-pixi zig-libtool (zig ar, deterministic)"; exit 0 ;;
    -o) shift; out="\$1" ;;
    *) objs+=("\$1") ;;
  esac
  shift
done
[[ -n "\$out" ]] || { echo "zig-libtool: no -o" >&2; exit 1; }
rm -f "\$out"
exec "${ZIG}" ar qcsD --format=darwin "\$out" "\${objs[@]}"
SHIM
  chmod +x "${_shims}"/zig-*
  export ZIG ZIG_CC="${_shims}/zig-cc" ZIG_CXX="${_shims}/zig-c++" ZIG_ASM="${_shims}/zig-cc" \
         ZIG_AR="${_shims}/zig-ar" ZIG_RANLIB="${_shims}/zig-ranlib"
  echo "upstream zig: $("${ZIG}" version) at ${ZIG}"
fi

# --- 1. compiler discovery ---------------------------------------------------
: "${ZIG_CC:?zig activation did not run — is zig_<target_platform> in requirements/build?}"
: "${ZIG_CXX:?zig activation did not run}"
: "${ZIG_AR:?zig activation did not run}"
: "${ZIG_RANLIB:?zig activation did not run}"

# --- zig lib-dir mirror: keep libc++ STATIC on every platform (docs/16) ------
# conda-forge's zig carries `Lld.zig-prefer-shared-libcxx`: any native link
# uses a SHARED libc++ whenever <zig-lib-dir>/../../lib/libc++.{so.1,1.dylib}
# exists — always on macOS (zig_impl_osx-* depends on libcxx), and on Linux
# the moment any host dep drags libcxx in. No flag opts out (-static-libstdc++
# is "unused", -stdlib= is stripped by the wrapper). ZIG_LIB_DIR pointed at a
# real directory of symlinks into zig's lib dir, with no lib/libc++ beside it,
# makes the probe miss and restores zig's bundled static libc++/libc++abi/
# libunwind. Measured on gamma (with libcxx present) and omicron, 2026-09-30.
# Upstream zig has no shared-libc++ preference (docs/19 §6a.5): no mirror;
# the allowlist tripwire below still proves libc++ is static.
if [[ "${target_platform}" != win-* && "${ZIG_SOURCE:-conda}" != upstream ]]; then
  _zig_lib_src="${BUILD_PREFIX}/lib/zig"
  [[ -d "${_zig_lib_src}" ]] || { echo "ERROR: zig lib dir not found at ${_zig_lib_src} (conda layout changed?)" >&2; exit 1; }
  ZIG_LIB_DIR="${SRC_DIR}/zig-libdir-mirror/lib/zig"
  rm -rf "${SRC_DIR}/zig-libdir-mirror"; mkdir -p "${ZIG_LIB_DIR}"
  for _e in "${_zig_lib_src}"/* "${_zig_lib_src}"/.[!.]*; do [[ -e "${_e}" ]] && ln -s "${_e}" "${ZIG_LIB_DIR}/"; done
  export ZIG_LIB_DIR
  # (0.17 feedstock track also probes ../../lib/zig-llvm/lib first — docs/17)
  if [[ -e "${ZIG_LIB_DIR}/../../lib/libc++.1.dylib" || -e "${ZIG_LIB_DIR}/../../lib/libc++.so.1" || -d "${ZIG_LIB_DIR}/../../lib/zig-llvm/lib" ]]; then
    echo "ERROR: ZIG_LIB_DIR mirror still has a libc++ sibling — the static-libc++ trick would not work" >&2; exit 1
  fi
  echo "ZIG_LIB_DIR=${ZIG_LIB_DIR} (static-libc++ mirror of ${_zig_lib_src})"
fi

echo "== zig toolchain =="
"${ZIG:-zig}" version
echo "ZIG_CC=${ZIG_CC}"
echo "ZIG_CXX=${ZIG_CXX}"

# --- 2. flag hygiene ---------------------------------------------------------
# Drop conda's gcc-shaped flags entirely. Anything we genuinely need we add
# below, explicitly.
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS \
      DEBUG_CFLAGS DEBUG_CXXFLAGS DEBUG_CPPFLAGS \
      CC CXX AR RANLIB LD NM STRIP 2>/dev/null || true

# -fPIC everywhere: stage 2 (flang) and stage 3 (flang-rt) link these static
# archives into shared objects.
#
# -g0: unlike stock Clang, `zig cc`/`zig c++` emit full DWARF debug info by
# DEFAULT — -O2/-O3/-DNDEBUG only control optimization and assertions, a
# separate axis from debug-info emission, and neither implies -g0. Left
# unset, every static archive here carries full .debug_info/.debug_loc/
# .debug_str, and every binary that statically links them (stage 2's
# flang-22, bbc, ...) inherits and duplicates all of it. Confirmed directly:
# the same zig c++ invocation on a trivial file dropped from 81 KB to 1.2 KB
# with -g0 added, nothing else changed. This is why llvm-zig/flang-zig ended
# up 60-150x larger than conda-forge's llvmdev+clangdev+mlir/flang, which
# strip (or never emit) debug info by default. See docs/10-status-log.md.
# -mcpu=baseline: the conda wrapper injects it when absent; written out so the
# scripts also hold with upstream zig (decision 2026-10-10, docs/17 §9).
export CFLAGS="-O2 -fPIC -g0 -mcpu=baseline"
export CXXFLAGS="-O2 -fPIC -g0 -mcpu=baseline"

# --- knobs from the recipe ---------------------------------------------------
LLVM_PROJECTS="${LLVM_PROJECTS:-clang;mlir}"
LLVM_TARGETS_TO_BUILD="${LLVM_TARGETS_TO_BUILD:-Native}"
LLVM_PARALLEL_LINK_JOBS="${LLVM_PARALLEL_LINK_JOBS:-1}"

# --- host triple -------------------------------------------------------------
# LLVM bakes its default target triple into the driver. Use the conda triple so
# the produced flang identifies itself consistently with the rest of the
# ecosystem. $CONDA_TOOLCHAIN_HOST is set by conda-forge's stdlib/compiler
# activation; fall back to zig's own idea of the host if it is absent.
if [[ -z "${CONDA_TOOLCHAIN_HOST:-}" ]]; then
  case "${target_platform}" in
    linux-64)       CONDA_TOOLCHAIN_HOST="x86_64-conda-linux-gnu" ;;
    linux-aarch64)  CONDA_TOOLCHAIN_HOST="aarch64-conda-linux-gnu" ;;
    osx-64)         CONDA_TOOLCHAIN_HOST="x86_64-apple-darwin13.4.0" ;;
    osx-arm64)      CONDA_TOOLCHAIN_HOST="arm64-apple-darwin20.0.0" ;;
    *)              CONDA_TOOLCHAIN_HOST="" ;;
  esac
fi

CMAKE_EXTRA=()

# Pin the glibc symbol-version floor into the zig target
# (x86_64-linux-gnu.2.17, not the bare triple). The conda-forge zig wrapper
# otherwise applies its own implicit glibc baseline, which changed from 2.31
# (zig-feedstock build 13) to 2.17 (build 15) and made these archives
# unlinkable by any later build (logf128 — docs/10 2026-09-03, docs/13).
# With an explicit floor, what we declare via c_stdlib_version/sysroot
# (variants.yaml) is exactly what the binaries require — no matter which
# feedstock build is current. Keep ZIG_GLIBC_FLOOR in sync with
# c_stdlib_version.
if [[ "${target_platform}" == linux-* ]]; then
  case "${target_platform}" in
    linux-64)      _zigarch=x86_64 ;;
    linux-aarch64) _zigarch=aarch64 ;;
  esac
  ZIG_GLIBC_FLOOR="${ZIG_GLIBC_FLOOR:-2.17}"
  ZIG_LINUX_ABI_TARGET="${_zigarch}-linux-gnu.${ZIG_GLIBC_FLOOR}"
  export ZIG_SHIM_TARGET="${ZIG_LINUX_ABI_TARGET}"
  CMAKE_EXTRA+=(
    "-DCMAKE_C_COMPILER_TARGET=${ZIG_LINUX_ABI_TARGET}"
    "-DCMAKE_CXX_COMPILER_TARGET=${ZIG_LINUX_ABI_TARGET}"
    "-DCMAKE_ASM_COMPILER_TARGET=${ZIG_LINUX_ABI_TARGET}"
  )

  # Pre-warm zig's global cache for this target BEFORE CMake runs. The
  # first-ever compile for a new -target builds zig's libc++/glibc stubs;
  # letting that happen inside CMake's compiler-feature detection has
  # (twice) corrupted the generated CMakeCXXCompiler.cmake with interleaved
  # output. One throwaway compile+link takes the cold path out of band.
  echo 'int main(){return 0;}' > "${SRC_DIR}/.zig-warmup.cpp"
  "${ZIG_CXX}" --target="${ZIG_LINUX_ABI_TARGET}" "${SRC_DIR}/.zig-warmup.cpp" \
    -o "${SRC_DIR}/.zig-warmup.out" || true
fi

if [[ -n "${CONDA_TOOLCHAIN_HOST}" ]]; then
  CMAKE_EXTRA+=(
    "-DLLVM_HOST_TRIPLE=${CONDA_TOOLCHAIN_HOST}"
    "-DLLVM_DEFAULT_TARGET_TRIPLE=${CONDA_TOOLCHAIN_HOST}"
  )
fi

# --- cross compilation -------------------------------------------------------
# LLVM's build generates C++ sources with tblgen, which must run on the BUILD
# machine. LLVM_NATIVE_TOOL_DIR (LLVM 16+) points at prebuilt native tools and
# skips the nested native sub-build entirely. The recipe puts a build-platform
# `llvm-zig` in requirements/build when cross, so $BUILD_PREFIX/bin has them.
if [[ "${build_platform}" != "${target_platform}" ]]; then
  echo "== cross build: ${build_platform} -> ${target_platform} =="
  test -x "${BUILD_PREFIX}/bin/llvm-tblgen" || {
    echo "ERROR: cross build needs a native llvm-zig in \$BUILD_PREFIX." >&2
    echo "       Build and publish llvm-zig for ${build_platform} first." >&2
    exit 1
  }
  # CMAKE_SYSTEM_NAME must be set for CMake to enter cross mode at all.
  case "${target_platform}" in
    linux-*) xsys=Linux ;;
    osx-*)   xsys=Darwin ;;
    win-*)   xsys=Windows ;;
    *)       xsys="" ;;
  esac
  case "${target_platform}" in
    *-64)      xproc=x86_64 ;;
    *-aarch64) xproc=aarch64 ;;
    *-arm64)   xproc=arm64 ;;
    *)         xproc="" ;;
  esac

  CMAKE_EXTRA+=(
    "-DCMAKE_SYSTEM_NAME=${xsys}"
    "-DCMAKE_SYSTEM_PROCESSOR=${xproc}"
    "-DLLVM_NATIVE_TOOL_DIR=${BUILD_PREFIX}/bin"
    "-DLLVM_TABLEGEN=${BUILD_PREFIX}/bin/llvm-tblgen"
    "-DMLIR_TABLEGEN_EXE=${BUILD_PREFIX}/bin/mlir-tblgen"
    "-DCLANG_TABLEGEN=${BUILD_PREFIX}/bin/clang-tblgen"
    "-DLLVM_CONFIG_PATH=${BUILD_PREFIX}/bin/llvm-config"
  )
fi

# macOS: conda-forge's llvmdev patches AddLLVM.cmake so shared libraries get
# SONAME-style handling like Linux. Keep the same patch here for consistency of
# the installed layout.
#
# Also macOS: our own dylibs (libclang-cpp, libLLVM-*.dylib) live in
# $PREFIX/lib and zig injects no LC_RPATH, so LDFLAGS seeds CMake's
# *_LINKER_FLAGS with an rpath at configure and CMAKE_INSTALL_RPATH covers
# installed binaries (CMAKE_BUILD_WITH_INSTALL_RPATH=ON). Until 2026-09-30
# this rpath also served conda's shared libc++; libc++ is static now (see
# the ZIG_LIB_DIR mirror above, docs/16), and libcxx is no longer a dep.
if [[ "${target_platform}" == osx-* ]]; then
  # macOS defaults `ulimit -n` to 256; zig's driver opens every input object
  # of a link at once, and libclang-cpp.dylib links all of clang (~2000
  # objects) -> "failed to open object ...: ProcessFdQuotaExceeded". Raise
  # the soft limit as high as the hard limit allows.
  ulimit -n 65536 2>/dev/null || ulimit -n 10240 2>/dev/null || ulimit -n 4096 2>/dev/null || true

  sed -i.bak "s/NOT APPLE AND ARG_SONAME/ARG_SONAME/g" llvm/cmake/modules/AddLLVM.cmake
  sed -i.bak "s/NOT APPLE AND NOT ARG_SONAME/NOT ARG_SONAME/g" llvm/cmake/modules/AddLLVM.cmake
  # Relative rpath (docs/10 2026-12-08): the osx packages are not relinked
  # (binary_relocation: false, for reproducible signatures), so nothing would
  # rewrite an absolute $PREFIX/lib; @loader_path/../lib is LLVM's own Apple
  # default and what rattler-build's relinking used to produce.
  export LDFLAGS="-Wl,-rpath,@loader_path/../lib"
  CMAKE_EXTRA+=("-DCMAKE_INSTALL_RPATH=@loader_path/../lib")
  # deterministic static libraries on Apple hosts (zig-libtool above)
  [[ -x "${ZIG_SHIM_DIR:-}/zig-libtool" ]] && CMAKE_EXTRA+=("-DCMAKE_LIBTOOL=${ZIG_SHIM_DIR}/zig-libtool")
  # clang's CMake records the host's Apple `ld -v` version in config.h
  # (HOST_LINK_VERSION, the driver's default -mlinker-version): 1266.8 on
  # omicron, 1167.5 on the CI runner, so the packages differed. Fixed value
  # (the older one); docs/10 2026-12-08.
  CMAKE_EXTRA+=("-DHOST_LINK_VERSION=1167.5")

  # dsymutil needs Apple's CoreFoundation framework headers, and zig's clang
  # does not add SDK framework search paths (frameworks are largely outside
  # zig's cross-compilation model). dsymutil bundles dSYM debug symbols —
  # nothing in the flang toolchain needs it. Same disable-the-irrelevant-tool
  # pattern as LLVM_TOOL_LLVM_EXEGESIS_BUILD on Linux.
  CMAKE_EXTRA+=("-DLLVM_TOOL_DSYMUTIL_BUILD=OFF")

  # libclang (the C API dylib) sets SOVERSION 1, which CMake turns into
  # `-compatibility_version 1` — zig's driver requires a full x.y.z there
  # and dies with "unable to parse -compatibility_version '1':
  # InvalidVersion". Nothing in the flang toolchain consumes libclang's
  # C API (flang links the C++ static archives), so disable it and its
  # dependent c-index-test instead of fighting the version parse.
  CMAKE_EXTRA+=("-DCLANG_TOOL_LIBCLANG_BUILD=OFF")
  CMAKE_EXTRA+=("-DCLANG_TOOL_C_INDEX_TEST_BUILD=OFF")

  # clang's static-analyzer example plugins and LLVM's BugpointPasses are
  # `-bundle` dylibs linked with `-Wl,-flat_namespace` — another ld64 flag
  # zig rejects outright. Nothing in the flang toolchain loads clang or
  # bugpoint plugins; disable both producers (osx-only gate: on Linux they
  # build fine and are merely dead weight already shipped in existing
  # packages). Verified via build.ninja that these were the ONLY
  # -flat_namespace targets in the graph.
  CMAKE_EXTRA+=("-DCLANG_PLUGIN_SUPPORT=OFF")
  CMAKE_EXTRA+=("-DLLVM_TOOL_BUGPOINT_PASSES_BUILD=OFF")

  # zig's driver mis-parses ld64's two-part `-exported_symbols_list <file>`
  # argument when it arrives as `-Wl,-exported_symbols_list,<file>` (or as two
  # separate -Wl tokens): the parse breaks zig's own libSystem/-syslibroot
  # injection and the link dies with "library not found for -lSystem" +
  # undefined _malloc/_atoi/etc. Only three targets use export files (libLTO,
  # libRemarks, libclang), via this one AddLLVM.cmake line. The `=` spelling
  # parses cleanly through zig. Trade-off, measured not assumed: with `=` the
  # export list is silently NOT applied (the dylib over-exports; verified via
  # nm on a minimal repro) — acceptable here because nothing consumes these
  # dylibs from our packages (flang links clang/LLVM statically; ADR-2).
  # Found at target 6008/6694 of the first osx-arm64 build; see
  # docs/10-status-log.md (2026-08-25).
  sed -i.bak3 "s/-Wl,-exported_symbols_list,/-Wl,-exported_symbols_list=/g" llvm/cmake/modules/AddLLVM.cmake

  # Same class of bug, next target down: zig's driver hard-rejects ld64's
  # `-sectcreate` ("unsupported linker arg"), which clang/tools/driver uses on
  # Apple to embed an Info.plist metadata section into bin/clang — purely
  # cosmetic version metadata, nothing reads it in a conda env. In LLVM 22 the
  # flag arrives via target_link_libraries(... PRIVATE "-Wl,-sectcreate,...")
  # — drop the item entirely (leaving `PRIVATE` with an empty list, which is
  # valid CMake; an empty-string item is NOT and poisons the link line). lldb
  # also uses -sectcreate but is not in LLVM_ENABLE_PROJECTS here. Found at
  # target 145/679 of the first osx-arm64 resume; see docs/10-status-log.md.
  sed -i.bak 's/"-Wl,-sectcreate,__TEXT,__info_plist,.*/)/' clang/tools/driver/CMakeLists.txt
fi

# --- configure ---------------------------------------------------------------
#
# Deliberate choices, each with a reason:
#
#   LLVM_BUILD_LLVM_DYLIB=OFF / LLVM_LINK_LLVM_DYLIB=OFF
#       A libLLVM.so built with zig's statically-linked libc++ would be a trap:
#       any downstream conda package linking it with gcc would mis-link. Static
#       archives keep the libc++ ABI sealed inside our own binaries.
#
#   LLVM_ENABLE_RTTI=ON
#       Matches conda-forge and is required by several MLIR/flang consumers.
#
#   LLVM_ENABLE_ZLIB/ZSTD/LIBXML2/TERMINFO/LIBEDIT=OFF
#       Every one of these is an optional dependency flang does not need, and
#       each is one more C library to get linking right through zig on three
#       platforms. Re-enable later, one at a time. See docs/09-risks.md R4.
#
#   LLVM_ENABLE_LIBCXX is intentionally NOT set: it would add `-stdlib=libc++`,
#       which the zig wrapper strips anyway. zig already defaults to its own
#       bundled libc++.
#
#   LLVM_INCLUDE_TESTS=OFF
#       We never run check-llvm here (too slow) — this is unrelated to tblgen
#       installation, which LLVM_INSTALL_UTILS/LLVM_INCLUDE_UTILS govern on
#       their own. Turning tests OFF also sidesteps a real problem: LLVM's
#       test/CMakeLists.txt wires several check-llvm-tools-* targets with a
#       hard add_dependencies() on the llvm-exegesis target regardless of
#       whether it is built, so leaving tests ON while exegesis is OFF (below)
#       fails CMake's generate step outright ("dependency target llvm-exegesis
#       ... does not exist"). Found by running the actual build; see
#       docs/10-status-log.md.
#
#   LLVM_TOOL_LLVM_EXEGESIS_BUILD=OFF
#       llvm-exegesis's SubProcess benchmarking mode references glibc's
#       __rseq_size/__rseq_offset (thread-local rseq registration symbols),
#       which only exist in glibc >= 2.35. Our sysroot pins an older glibc
#       floor on purpose (c_stdlib_version in variants.yaml), so the link
#       fails with "undefined symbol: __rseq_size". llvm-exegesis is a
#       microarchitecture benchmarking tool, irrelevant to building flang —
#       disable it rather than raise the glibc floor for its sake.
#
# CMAKE_BUILD_WITH_INSTALL_RPATH=ON avoids a specific failure mode:
# `packages/<pkg>/.pixi` may be a symlink to a roomier disk (see
# docs/07-local-workflow.md, "Disk space on constrained or shared hosts").
# $PREFIX/$BUILD_PREFIX then refer to the LOGICAL (symlinked) path, but the
# linker can embed the REAL (canonical, post-symlink) path in a binary's
# RUNPATH. At `cmake --install` time, CMake's file(RPATH_CHANGE) does a
# literal byte-for-byte match against the OLD rpath it recorded at configure
# time (the logical path) and fails when the binary's actual embedded rpath
# (the real path) does not match, even though both refer to the identical
# file. Building directly with the install rpath sidesteps the rewrite step
# entirely, since old==new before it would even run. Found via flang-zig's
# stage-2 build failing on `bin/bbc`'s install step with exactly this
# mismatch; see docs/10-status-log.md. Safe here because the build tree's
# bin/../lib layout matches the install prefix's.
# Reused work dirs keep a stale build tree whose CMake cache resurrects
# dropped components (lld survived BOTH the projects-list change AND an
# explicit LLVM_TOOL_LLD_BUILD=OFF this way). ninja recompiles everything
# after pixi's source re-copy regardless, so a fresh tree costs nothing.
rm -rf build

# And the HOST PREFIX is reused across runs in the same build dir too:
# files installed by PREVIOUS generations persist in $PREFIX and get
# packaged even when the current build never produces them (how bin/lld
# survived three rebuild attempts after the project was dropped). Purge
# lld leftovers explicitly; no-op in a fresh dir.
rm -f "${PREFIX}"/bin/lld "${PREFIX}"/bin/ld.lld "${PREFIX}"/bin/ld64.lld \
      "${PREFIX}"/bin/lld-link "${PREFIX}"/bin/wasm-ld
rm -f "${PREFIX}"/lib/liblld*.a
rm -rf "${PREFIX}/include/lld" "${PREFIX}/lib/cmake/lld"

# LLVM_HAS_LOGF128 is forced OFF: whether zig's glibc stubs export logf128
# depends on the zig-feedstock's glibc baseline (present in build 13, gone in
# 15), so auto-detection bakes a non-reproducible symbol dependency into the
# static archives that breaks downstream lld/flang links.
cmake -G Ninja -S llvm -B build \
  -DCMAKE_C_COMPILER="${ZIG_CC}" \
  -DCMAKE_CXX_COMPILER="${ZIG_CXX}" \
  -DCMAKE_ASM_COMPILER="${ZIG_CC}" \
  -DCMAKE_AR="${ZIG_AR}" \
  -DCMAKE_RANLIB="${ZIG_RANLIB}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DLLVM_APPEND_VC_REV=OFF \
  -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
  -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
  -DCMAKE_PREFIX_PATH="${PREFIX}" \
  -DCMAKE_CXX_STANDARD=17 \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
  -DPython3_EXECUTABLE="${BUILD_PREFIX}/bin/python" \
  -DLLVM_ENABLE_PROJECTS="${LLVM_PROJECTS}" \
  -DLLVM_TARGETS_TO_BUILD="${LLVM_TARGETS_TO_BUILD}" \
  -DLLVM_PARALLEL_LINK_JOBS="${LLVM_PARALLEL_LINK_JOBS}" \
  -DLLVM_ENABLE_RTTI=ON \
  -DLLVM_ENABLE_ASSERTIONS=OFF \
  -DLLVM_ENABLE_ZLIB=OFF \
  -DLLVM_ENABLE_ZSTD=OFF \
  -DLLVM_ENABLE_LIBXML2=OFF \
  -DLLVM_ENABLE_TERMINFO=OFF \
  -DLLVM_ENABLE_LIBEDIT=OFF \
  -DLLVM_ENABLE_LIBPFM=OFF \
  -DLLVM_BUILD_LLVM_DYLIB=OFF \
  -DLLVM_LINK_LLVM_DYLIB=OFF \
  -DLLVM_INCLUDE_BENCHMARKS=OFF \
  -DLLVM_INCLUDE_DOCS=OFF \
  -DLLVM_INCLUDE_EXAMPLES=OFF \
  -DLLVM_INCLUDE_GO_TESTS=OFF \
  -DLLVM_INCLUDE_TESTS=OFF \
  -DLLVM_INCLUDE_UTILS=ON \
  -DLLVM_INSTALL_UTILS=ON \
  -DLLVM_UTILS_INSTALL_DIR=libexec/llvm \
  -DCLANG_INCLUDE_TESTS=OFF \
  -DCLANG_INCLUDE_DOCS=OFF \
  -DMLIR_INCLUDE_TESTS=OFF \
  -DMLIR_INCLUDE_DOCS=OFF \
  -DLLD_INCLUDE_TESTS=OFF \
  -DLLVM_TOOL_LLVM_EXEGESIS_BUILD=OFF \
  -DLLVM_TOOL_LLD_BUILD=OFF \
  -DLLVM_HAS_LOGF128=OFF \
  ${CMAKE_EXTRA[@]+"${CMAKE_EXTRA[@]}"}

# --- build -------------------------------------------------------------------
# CPU_COUNT is set by rattler-build. Compile parallelism is fine; it is the
# *link* steps that blow up memory, and those are throttled above.
# Reproducible builds (docs/10 2026-12-07): llvm-config compiles in the
# source and build directories (--src-root / --obj-root, BuildVariables.inc,
# written at configure time). They differ per build; replace them.
_bv=build/tools/llvm-config/BuildVariables.inc
[[ -f "${_bv}" ]] || { echo "ERROR: ${_bv} not generated" >&2; exit 1; }
sed -i.bak -e "s#${SRC_DIR}/build#/usr/src/llvm-zig/build#g" -e "s#${SRC_DIR}#/usr/src/llvm-zig#g" "${_bv}" && rm -f "${_bv}.bak"
grep -q "${SRC_DIR}" "${_bv}" && { echo "ERROR: build path left in ${_bv}" >&2; exit 1; }
cmake --build build -j "${CPU_COUNT}"
cmake --install build

# --- tblgen safety net -------------------------------------------------------
# Stage 2 (standalone flang) needs llvm-tblgen / mlir-tblgen / clang-tblgen to
# exist in $PREFIX/bin. Whether each is installed by default has varied across
# LLVM releases and with LLVM_UTILS_INSTALL_DIR, so copy any that are missing
# rather than discovering it an hour into stage 2.
for tg in llvm-tblgen mlir-tblgen clang-tblgen mlir-linalg-ods-yaml-gen mlir-pdll; do
  if [[ ! -x "${PREFIX}/bin/${tg}" && -x "build/bin/${tg}" ]]; then
    cp "build/bin/${tg}" "${PREFIX}/bin/${tg}"
  fi
done

# --- strip installed binaries and plugin libraries ---------------------------
# -g0 (above) stops DWARF debug info from being generated in the first place,
# but static linking still pulls a full ELF symbol table (.symtab/.strtab)
# from every statically-linked object into every executable — verified
# directly on flang-zig's binaries: stripping cut an already-`-g0`'d flang-22
# from 1.28 GB to 147 MB, a further ~9x. Using this build's own just-installed
# llvm-strip (not any host `strip`), matching ADR-1's "no system tools" rule.
# --strip-all for bin/ executables: nothing here is ever dlopen()'d, and it
# does not touch .dynsym (needed at load time). --strip-unneeded for the few
# .so plugin libraries (clang's static-analyzer plugins, bugpoint passes):
# the conventional, more conservative choice for anything dynamically loaded.
# See docs/10-status-log.md for the measurement.
STRIP_BIN="${PREFIX}/bin/llvm-strip"
# Cross builds: PREFIX's llvm-strip is a target-arch binary that cannot run
# here; the native one in BUILD_PREFIX (present only when cross) can strip
# foreign-arch ELFs fine.
[[ -x "${BUILD_PREFIX}/bin/llvm-strip" ]] && STRIP_BIN="${BUILD_PREFIX}/bin/llvm-strip"
if [[ -x "${STRIP_BIN}" ]]; then
  echo "== stripping installed binaries with ${STRIP_BIN} =="
  find "${PREFIX}/bin" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' f; do
    "${STRIP_BIN}" --strip-all "${f}" 2>/dev/null || true
  done
  find "${PREFIX}/lib" -name '*.so*' -type f -print0 | while IFS= read -r -d '' f; do
    "${STRIP_BIN}" --strip-unneeded "${f}" 2>/dev/null || true
  done
else
  echo "WARNING: llvm-strip not found at ${STRIP_BIN}, skipping strip pass" >&2
fi

# --- record how this was built -----------------------------------------------
# Stage 2/3 and future sessions should be able to see the exact configuration
# without re-reading this script.
mkdir -p "${PREFIX}/share/llvm-zig"
{
  echo "llvm_version=${PKG_VERSION}"
  echo "zig_version=$("${ZIG:-zig}" version)"
  echo "llvm_projects=${LLVM_PROJECTS}"
  echo "llvm_targets=${LLVM_TARGETS_TO_BUILD}"
  echo "host_triple=${CONDA_TOOLCHAIN_HOST}"
  echo "zig_source=${ZIG_SOURCE:-conda}"
  if [[ "${ZIG_SOURCE:-conda}" == upstream ]]; then
    echo "zig_upstream=$("${ZIG}" version) (ziglang.org archive, sha256 pinned in recipe.yaml)"
  fi
  echo "zig_conda_package=$(ls "${BUILD_PREFIX}"/conda-meta/zig*_*.json 2>/dev/null | xargs -rn1 basename | tr '\n' ' ')"
  echo "zig_abi_target=${ZIG_LINUX_ABI_TARGET:-wrapper-default}"
  echo "cxx_runtime=zig-bundled-libc++ (static; ZIG_LIB_DIR=${ZIG_LIB_DIR:-unset})"
} > "${PREFIX}/share/llvm-zig/build-info.txt"

# Build-time tripwire for zig-feedstock glibc-baseline drift (docs/13): fail
# here, loudly, if anything we ship requires glibc newer than the declared
# floor — not at some future consumer's link.
check_glibc_ceiling() {
  local f="$1" od="" cand ceil
  for cand in "${BUILD_PREFIX}/bin/llvm-objdump" "${PREFIX}/bin/llvm-objdump" objdump; do
    command -v "$cand" >/dev/null 2>&1 && { od="$cand"; break; }
  done
  [[ -z "$od" ]] && { echo "WARNING: no objdump; skipping glibc ceiling check for $f" >&2; return 0; }
  ceil=$("$od" -T "$f" 2>/dev/null | grep -oE 'GLIBC_[0-9]+\.[0-9]+(\.[0-9]+)?' | sed 's/^GLIBC_//' | sort -uV | tail -1)
  [[ -z "$ceil" ]] && return 0
  if [[ "$(printf '%s\n' "$ceil" "${ZIG_GLIBC_FLOOR}" | sort -V | tail -1)" != "${ZIG_GLIBC_FLOOR}" ]]; then
    echo "ERROR: $f requires GLIBC_${ceil} > declared floor ${ZIG_GLIBC_FLOOR} — zig baseline drift? see docs/13" >&2
    exit 1
  fi
  echo "glibc ceiling OK: $f (${ceil} <= floor ${ZIG_GLIBC_FLOOR})"
}
if [[ "${target_platform}" == linux-* ]]; then
  ZIG_GLIBC_FLOOR="${ZIG_GLIBC_FLOOR:-2.17}"
  check_glibc_ceiling "${PREFIX}/bin/llvm-tblgen"
  for c in "${PREFIX}"/bin/clang-[0-9]*; do [[ -f "$c" ]] && check_glibc_ceiling "$c"; done
fi

# --- tripwires (docs/18 §6.6, docs/16): load-time deps = libc only; macOS floor kept
# Fail here, not at a consumer's load: (1) every ELF / Mach-O under $PREFIX
# may depend on the C library and the loader ONLY — an allowlist, so a shared
# libc++/libstdc++ (the zig-feedstock shared-libc++ preference, if the
# ZIG_LIB_DIR mirror above stopped working), zlib, libxml2, libomp or anything
# else fails the build (positive form of the contract since 2026-10-06;
# measured clean on all 18 published files); (2) on
# macOS every Mach-O, archive members included, must be built for at most
# MACOSX_DEPLOYMENT_TARGET (flang-rt-zig shipped minos 13.0 against a declared
# 11.0 floor until 2026-09-30 because the conda wrapper drops the version when
# it translates a conda triple).
_tw_fail() { echo "ERROR: $*" >&2; exit 1; }
if [[ "${target_platform}" == linux-* ]]; then
  # Allowlist (docs/18 §6.6): glibc's own libraries and the loader, nothing
  # else. librt/libresolv/libutil are the pre-2.34 split libraries the 2.17
  # target links; they are glibc too. Measured clean on all 18 published
  # files (2026-10-06) before this became the rule.
  _tw_allow_elf='^(libc|libm|libdl|libpthread|librt|libresolv|libutil)\.so\.[0-9]+$|^ld-linux[-a-z0-9_]*\.so\.[0-9]+$'
  _tw_od=""; for _c in "${BUILD_PREFIX}/bin/llvm-objdump" "${PREFIX}/bin/llvm-objdump" objdump; do command -v "${_c}" >/dev/null 2>&1 && { _tw_od="${_c}"; break; }; done
  if [[ -n "${_tw_od}" ]]; then
    _tw_n=0
    while IFS= read -r -d '' _f; do
      # Shared libraries under $PREFIX/lib may also need SIBLINGS shipped in
      # the same lib dir (llvm-zig's MLIR runner libraries load each other);
      # executables stay libc-only. First seen on the 2026-10-06 release.
      _needed=$("${_tw_od}" -p "${_f}" 2>/dev/null | awk '/^ *NEEDED/{print $2}' | grep -v -E "${_tw_allow_elf}" | while read -r _n; do [[ "${_f}" == "${PREFIX}/lib/"* && -e "${PREFIX}/lib/${_n}" ]] || echo "${_n}"; done || true)
      [[ -n "${_needed}" ]] && _tw_fail "${_f} needs a library outside the libc allowlist: $(echo ${_needed} | tr '\n' ' ') — docs/18 §6.6 (a shared libc++/libstdc++ here means the ZIG_LIB_DIR mirror stopped working, docs/16)"
      _tw_n=$((_tw_n+1))
    done < <(find "${PREFIX}/bin" "${PREFIX}/lib" -type f \( -perm -u+x -o -name '*.so*' \) -print0 2>/dev/null)
    echo "load-dep allowlist OK: ${_tw_n} ELF files, glibc + loader only (docs/18 §6.6)"
  else
    echo "WARNING: no objdump; skipping the load-dep allowlist tripwire" >&2
  fi
elif [[ "${target_platform}" == osx-* ]]; then
  _tw_floor="${MACOSX_DEPLOYMENT_TARGET:-11.0}"; _tw_n=0
  _tw_allow_macho='^/usr/lib/libSystem\.B\.dylib$'
  command -v otool >/dev/null 2>&1 || _tw_fail "otool not found; cannot run the Mach-O tripwire"
  while IFS= read -r -d '' _f; do
    file "${_f}" 2>/dev/null | grep -qE 'Mach-O|ar archive' || continue
    # Allowlist (docs/18 §6.6): only libSystem may be loaded. LC_LOAD_* and
    # LC_REEXPORT_DYLIB are counted; a dylib's own LC_ID_DYLIB is not.
    # Dylibs under $PREFIX/lib may load SIBLINGS from the same dir via @rpath
    # (llvm-zig's MLIR runner dylibs do); executables stay libSystem-only.
    _loads=$(otool -l "${_f}" 2>/dev/null | awk '/LC_(LOAD|LOAD_WEAK|REEXPORT|LAZY_LOAD|LOAD_UPWARD)_DYLIB/{c=1} c&&/ name /{print $2; c=0}' | grep -v -E "${_tw_allow_macho}" | while read -r _n; do [[ "${_f}" == "${PREFIX}/lib/"* && "${_n}" == @rpath/* && -e "${PREFIX}/lib/${_n#@rpath/}" ]] || echo "${_n}"; done || true)
    [[ -n "${_loads}" ]] && _tw_fail "${_f} loads a library outside the libc allowlist: $(echo ${_loads} | tr '\n' ' ') — docs/18 §6.6 (a shared libc++ here means the ZIG_LIB_DIR mirror stopped working, docs/16)"
    _minos=$(otool -l "${_f}" 2>/dev/null | awk '/LC_BUILD_VERSION/{b=1} b&&/minos/{print $2; b=0}' | sort -uV | tail -1)
    if [[ -n "${_minos}" && "$(printf '%s\n' "${_minos}" "${_tw_floor}" | sort -V | tail -1)" != "${_tw_floor}" ]]; then
      _tw_fail "${_f} is built for macOS ${_minos} > declared floor ${_tw_floor} (docs/16 D4: pass a zig-form --target with the version)"
    fi
    _tw_n=$((_tw_n+1))
  done < <(find "${PREFIX}/bin" "${PREFIX}/lib" -type f \( -perm -u+x -o -name '*.dylib' -o -name '*.a' \) -print0 2>/dev/null)
  echo "load-dep allowlist OK: ${_tw_n} Mach-O files, libSystem only, minos <= ${_tw_floor} (docs/18 §6.6, docs/16)"
fi
