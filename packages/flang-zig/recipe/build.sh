#!/usr/bin/env bash
#
# Stage 2 (unix): standalone LLVM Flang against the stage-1 llvm-zig tree.
#
# Structurally this mirrors conda-forge/flang-feedstock's recipe/build.sh. The
# differences, all deliberate:
#
#   * compilers are $ZIG_CC / $ZIG_CXX, not conda's gcc
#   * BUILD_SHARED_LIBS=OFF, because stage 1 produced static archives (no
#     libLLVM.so — see llvm-zig/recipe/build.sh for why)
#   * LLVM_EXTERNAL_LIT / FLANG_INCLUDE_TESTS are off, so we don't need `lit`
#   * CMAKE_PROJECT_INCLUDE injects cmake-project-include.cmake, working around
#     a missing include(CMakePushCheckState) in flang's own
#     cmake/modules/FlangCommon.cmake — see that file for the full story. Only
#     surfaces in a standalone/out-of-tree flang build (this one, and
#     conda-forge's), not an in-tree LLVM super-build.
#
set -euxo pipefail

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
# flang-zig: upstream zig ${_t} shim (docs/19 §6a.3 B)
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
pre+=(-ffile-prefix-map=${SRC_DIR}=/usr/src/flang-zig -ffile-prefix-map=${PREFIX}=/opt/prefix -ffile-prefix-map=${BUILD_PREFIX}=/opt/build-prefix)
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

: "${ZIG_CC:?zig activation did not run}"
: "${ZIG_CXX:?zig activation did not run}"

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

unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS \
      DEBUG_CFLAGS DEBUG_CXXFLAGS DEBUG_CPPFLAGS \
      CC CXX AR RANLIB LD NM STRIP 2>/dev/null || true

# -g0: `zig cc`/`zig c++` emit full DWARF debug info by default, independent
# of -O2/-DNDEBUG. Without this, flang-22/bbc/tco etc. balloon to multi-GB
# each. See llvm-zig/recipe/build.sh for the full story and the confirming
# test. This alone does not fully fix flang-zig's package size, since it
# still statically links llvm-zig's .a archives, which carry their own
# embedded debug info until llvm-zig itself is rebuilt with this flag too.
# -mcpu=baseline: the conda wrapper injects it when absent; written out so the
# scripts also hold with upstream zig (decision 2026-10-10, docs/17 §9).
export CFLAGS="-O2 -fPIC -g0 -mcpu=baseline"
export CXXFLAGS="-O2 -fPIC -g0 -mcpu=baseline"
# macOS: -fvisibility=hidden works around a zig Mach-O linker bug (0.17.0,
# 0.17.1, 0.18.0-dev master; docs/10 2026-12-03): the weak-bind table is
# written without addends, so dyld rewrites every data pointer
# `&weak_symbol + k` (inline/template static members) to `&weak_symbol` at
# load. That emptied flang's host-folding tables (StaticMultimapView /
# TypeVectorStorage end pointers): no libm intrinsic folded, and
# `parameter :: pi = 4d0*atan(1d0)` was a hard error. Hidden definitions are
# not exported, so the linker emits no weak binds for them. The executables
# export nothing anyone needs (no plugins). Tripwire at the end of this
# script: check-macho-weak-addend.py.
if [[ "${target_platform}" == osx-* ]]; then
  CFLAGS+=" -fvisibility=hidden"
  CXXFLAGS+=" -fvisibility=hidden"
fi

# One flang compile job per 4 GB of free memory, 2..CPU_COUNT (variants.yaml
# has the reason; 2026-12-07).
if [[ -z "${FLANG_PARALLEL_COMPILE_JOBS:-}" ]]; then
  if [[ -r /proc/meminfo ]]; then
    _free_kb=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
  else
    _free_kb=$(( $(sysctl -n hw.memsize) / 1024 / 2 ))   # macOS: half of RAM
  fi
  FLANG_PARALLEL_COMPILE_JOBS=$(( _free_kb / (4 * 1024 * 1024) ))
  (( FLANG_PARALLEL_COMPILE_JOBS < 2 )) && FLANG_PARALLEL_COMPILE_JOBS=2
  (( FLANG_PARALLEL_COMPILE_JOBS > ${CPU_COUNT:-2} )) && FLANG_PARALLEL_COMPILE_JOBS=${CPU_COUNT:-2}
fi
echo "FLANG_PARALLEL_COMPILE_JOBS=${FLANG_PARALLEL_COMPILE_JOBS}"

# --- host triple -------------------------------------------------------------
# Normally set by conda-forge's gcc/clang compiler activation, which we don't
# use (zig is our compiler). Without this fallback, CONDA_TOOLCHAIN_HOST stays
# empty and the driver-config-file block near the end of this script silently
# never runs — no <triple>-flang.cfg gets written, and `flang hello.f90`
# outside the build sandbox fails at RUNTIME with "libflang_rt.runtime.so:
# cannot open shared object file", because the produced binary has no rpath
# back to $PREFIX/lib. Found via `pixi run smoke` failing exactly that way on
# the first real link+run of our own flang; see docs/10-status-log.md. Kept in
# sync with the same fallback in llvm-zig/recipe/build.sh.
if [[ -z "${CONDA_TOOLCHAIN_HOST:-}" ]]; then
  case "${target_platform}" in
    linux-64)       CONDA_TOOLCHAIN_HOST="x86_64-conda-linux-gnu" ;;
    linux-aarch64)  CONDA_TOOLCHAIN_HOST="aarch64-conda-linux-gnu" ;;
    osx-64)         CONDA_TOOLCHAIN_HOST="x86_64-apple-darwin13.4.0" ;;
    osx-arm64)      CONDA_TOOLCHAIN_HOST="arm64-apple-darwin20.0.0" ;;
    *)              CONDA_TOOLCHAIN_HOST="" ;;
  esac
fi

# Sanity: fail immediately and legibly if stage 1 is not actually in the host
# prefix, rather than after CMake has produced a wall of "LLVM_DIR-NOTFOUND".
for f in lib/cmake/llvm/LLVMConfig.cmake \
         lib/cmake/clang/ClangConfig.cmake \
         lib/cmake/mlir/MLIRConfig.cmake; do
  test -f "${PREFIX}/${f}" || {
    echo "ERROR: ${PREFIX}/${f} missing — llvm-zig (stage 1) is not in the host prefix." >&2
    echo "       Did you run 'pixi run build-llvm' and publish it to ./channel?" >&2
    exit 1
  }
done

echo "== stage 1 build info =="
cat "${PREFIX}/share/llvm-zig/build-info.txt" || true

# --- cross compilation -------------------------------------------------------
# Same story as stage 1: flang's build runs tblgen (LLVM's, MLIR's and clang's)
# to generate sources, and those must be build-machine executables.
CMAKE_EXTRA=()

# Explicit glibc floor in the zig target — the conda-forge zig wrapper's
# implicit baseline changes between feedstock builds (2.31 in 13 → 2.17 in
# 15) and must match llvm-zig's archives. Same block in all four packages;
# rationale in llvm-zig/recipe/build.sh and docs/13.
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
if [[ "${build_platform}" != "${target_platform}" ]]; then
  echo "== cross build: ${build_platform} -> ${target_platform} =="
  case "${target_platform}" in
    linux-*) xsys=Linux ;;  osx-*) xsys=Darwin ;;  win-*) xsys=Windows ;;  *) xsys="" ;;
  esac
  case "${target_platform}" in
    *-64) xproc=x86_64 ;;  *-aarch64) xproc=aarch64 ;;  *-arm64) xproc=arm64 ;;  *) xproc="" ;;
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

# macOS: rpath to $PREFIX/lib for our own dylibs (zig injects no LC_RPATH).
# libc++ is static since 2026-09-30 (ZIG_LIB_DIR mirror above, docs/16).
if [[ "${target_platform}" == osx-* ]]; then
  # Relative rpath (docs/10 2026-12-08): the osx packages are not relinked
  # (binary_relocation: false, for reproducible signatures), so nothing would
  # rewrite an absolute $PREFIX/lib; @loader_path/../lib is LLVM's own Apple
  # default and what rattler-build's relinking used to produce.
  export LDFLAGS="-Wl,-rpath,@loader_path/../lib"
  CMAKE_EXTRA+=("-DCMAKE_INSTALL_RPATH=@loader_path/../lib")
  # deterministic static libraries on Apple hosts (zig-libtool above)
  [[ -x "${ZIG_SHIM_DIR:-}/zig-libtool" ]] && CMAKE_EXTRA+=("-DCMAKE_LIBTOOL=${ZIG_SHIM_DIR}/zig-libtool")
  # macOS ulimit -n defaults to 256; zig opens every static archive of a link
  # at once and flang-22's link list exceeds it (ProcessFdQuotaExceeded).
  # Same fix as llvm-zig/recipe/build.sh.
  ulimit -n 65536 2>/dev/null || ulimit -n 10240 2>/dev/null || ulimit -n 4096 2>/dev/null || true
fi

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
# zig's `ar`/`ranlib` subcommands proved unreliable under Rosetta (osx-64:
# every archive create fails with "unable to open ... No such file or
# directory" while llvm-ar from our own llvm-zig works — docs/10
# 2026-09-04). llvm-zig is in the prefix for this stage anyway; prefer its
# llvm-ar/llvm-ranlib. BUILD_PREFIX first: on cross builds the PREFIX one
# is a foreign-arch binary.
AR_BIN="${ZIG_AR}"; RANLIB_BIN="${ZIG_RANLIB}"
for _p in "${BUILD_PREFIX}" "${PREFIX}"; do
  if [[ -x "${_p}/bin/llvm-ar" ]]; then
    AR_BIN="${_p}/bin/llvm-ar"; RANLIB_BIN="${_p}/bin/llvm-ranlib"; break
  fi
done

# --- WebAssembly compilers (wasm.yaml; decision 28b, 2026-12-15) -------------
# FLANG_WASM_TARGET (wasm32-unknown-emscripten / wasm64-unknown-emscripten)
# selects the wasm build: the source carries emscripten-forge's patches
# (wasm/ef-0001..0004) and the COMMON fix (wasm/0005); FLANG_WASM64 picks the
# compile-time type sizes of patch ef-0003; only the driver is built and it is
# installed as bin/<target>-flang (the driver takes its target from that name).
# Unset for flang-zig itself, which this block leaves unchanged.
if [[ -n "${FLANG_WASM_TARGET:-}" ]]; then
  echo "== flang for ${FLANG_WASM_TARGET} (FLANG_WASM64=${FLANG_WASM64:?FLANG_WASM64 must be ON or OFF}) =="
  CMAKE_EXTRA+=("-DFLANG_WASM64=${FLANG_WASM64}" "-DFLANG_RUNTIME_F128_MATH_LIB=")
fi

cmake -G Ninja -S flang -B build \
  ${CMAKE_EXTRA[@]+"${CMAKE_EXTRA[@]}"} \
  -DCMAKE_C_COMPILER="${ZIG_CC}" \
  -DCMAKE_CXX_COMPILER="${ZIG_CXX}" \
  -DCMAKE_ASM_COMPILER="${ZIG_CC}" \
  -DCMAKE_AR="${AR_BIN}" \
  -DCMAKE_RANLIB="${RANLIB_BIN}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DLLVM_APPEND_VC_REV=OFF \
  -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
  -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
  -DCMAKE_PREFIX_PATH="${PREFIX}" \
  -DCMAKE_CXX_STANDARD=17 \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
  -DCMAKE_MODULE_PATH="${SRC_DIR}/cmake/Modules" \
  -DCMAKE_PROJECT_INCLUDE="${RECIPE_DIR}/cmake-project-include.cmake" \
  -DBUILD_SHARED_LIBS=OFF \
  -DLLVM_DIR="${PREFIX}/lib/cmake/llvm" \
  -DLLVM_CMAKE_DIR="${PREFIX}/lib/cmake/llvm" \
  -DCLANG_DIR="${PREFIX}/lib/cmake/clang" \
  -DMLIR_DIR="${PREFIX}/lib/cmake/mlir" \
  -DFLANG_INCLUDE_RUNTIME=OFF \
  -DFLANG_INCLUDE_TESTS=OFF \
  -DFLANG_INCLUDE_DOCS=OFF \
  -DFLANG_PARALLEL_COMPILE_JOBS="${FLANG_PARALLEL_COMPILE_JOBS}" \
  -DLLVM_PARALLEL_LINK_JOBS=1

# Compile parallelism is capped by FLANG_PARALLEL_COMPILE_JOBS inside the flang
# job pool; the outer -j only governs everything else.
if [[ -n "${FLANG_WASM_TARGET:-}" ]]; then
  cmake --build build -j "${CPU_COUNT}" --target flang
  install -d "${PREFIX}/bin"
  install -m 755 "$(readlink -f build/bin/flang)" "${PREFIX}/bin/${FLANG_WASM_TARGET}-flang"
else
  cmake --build build -j "${CPU_COUNT}"
  cmake --install build
  test -x "${PREFIX}/bin/flang"
fi

MAJOR_VER="${PKG_VERSION%%.*}"

# --- deduplicate flang-new -----------------------------------------------
# LLVM's own install() logic produces bin/flang-new as a full, independent
# copy of bin/flang-<major> — verified byte-identical via md5sum on this
# build. Upstream never bothered fixing this because with shared linking the
# driver binary is ~56 KB, so the duplication costs them nothing; statically
# linked here, each copy is 1+ GB. Only collapse it if still identical for
# THIS build (guards against a future flang version where they diverge —
# silently symlinking mismatched binaries would be worse than leaving the
# duplicate). See docs/10-status-log.md.
flang_new="${PREFIX}/bin/flang-new"
flang_versioned="${PREFIX}/bin/flang-${MAJOR_VER}"
if [[ -n "${FLANG_WASM_TARGET:-}" ]]; then
  :  # wasm build: one executable, nothing to deduplicate
elif [[ -f "${flang_new}" && -f "${flang_versioned}" ]] && cmp -s "${flang_new}" "${flang_versioned}"; then
  rm -f "${flang_new}"
  ln -s "$(basename "${flang_versioned}")" "${flang_new}"
  echo "flang-new deduplicated -> $(basename "${flang_versioned}")"
else
  echo "WARNING: flang-new and flang-${MAJOR_VER} differ or are missing; not deduplicating" >&2
fi

# --- strip installed binaries ------------------------------------------------
# -g0 (above) stops DWARF debug info from being generated in the first place,
# but static linking still pulls a full ELF symbol table (.symtab/.strtab)
# from every statically-linked object into every executable. Verified
# directly: stripping flang-22 (already -g0'd) dropped it from 1.28 GB to
# 147 MB, a further ~9x. Using llvm-zig's own llvm-strip (a run dependency,
# so guaranteed present) rather than any host `strip`, matching ADR-1's
# "no system tools" rule. --strip-all is safe here: nothing in bin/ is ever
# dlopen()'d, and --strip-all does not touch .dynsym (needed to resolve
# libc/libm/etc at load time) — only .symtab/.strtab, which nothing at
# runtime reads. See docs/10-status-log.md for the measurement.
STRIP_BIN="${PREFIX}/bin/llvm-strip"
# Cross builds: PREFIX's llvm-strip is a target-arch binary that cannot run
# here; the native one in BUILD_PREFIX (present only when cross) can strip
# foreign-arch ELFs fine.
[[ -x "${BUILD_PREFIX}/bin/llvm-strip" ]] && STRIP_BIN="${BUILD_PREFIX}/bin/llvm-strip"
if [[ -x "${STRIP_BIN}" ]]; then
  echo "== stripping installed executables with ${STRIP_BIN} =="
  find "${PREFIX}/bin" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' f; do
    "${STRIP_BIN}" --strip-all "${f}" 2>/dev/null || true
  done
else
  echo "WARNING: llvm-strip not found at ${STRIP_BIN}, skipping strip pass" >&2
fi

# --- driver configuration file ----------------------------------------------
# conda-forge's clangdev writes <target>-flang.cfg so the driver picks up the
# environment's lib dir and (on Linux) the conda sysroot. Do the same, otherwise
# a `flang hello.f90` in an activated env will not find libflang_rt or the
# sysroot's crt objects.
#
# -fuse-ld=lld / --rtlib=compiler-rt: flang.exe is a genuine Clang-derived
# driver (not `zig cc`) and does its own classic GNU/Linux toolchain probing
# at RUNTIME — left to its defaults it looks for the system `ld` and for
# GCC's crtbeginS.o/crtendS.o/libgcc, none of which exist anywhere in this
# toolchain by design (ADR-1, no GCC at all). `-fuse-ld=lld` routes through
# lld-zig's ld.lld (the runtime dependency; was llvm-zig's before the
# lld-zig split, see docs/10-status-log.md 2026-08-25) instead of
# whatever `ld` happens to be on the host's PATH. `--rtlib=compiler-rt`
# makes the driver look for LLVM's own GCC-independent CRT objects and
# builtins library, which flang-rt-zig (stage 3) builds alongside flang-rt —
# see that package's build.sh for the COMPILER_RT_BUILD_CRT=ON side. Found
# via `pixi run smoke`'s first real link+run; see docs/10-status-log.md.
# The wasm compilers get no config file: they only compile (-c); emscripten
# links, and the caller points -fintrinsic-modules-path at emscripten-forge's
# libflang-rt modules.
if [[ -n "${CONDA_TOOLCHAIN_HOST:-}" && -z "${FLANG_WASM_TARGET:-}" ]]; then
  cfg="${PREFIX}/bin/${CONDA_TOOLCHAIN_HOST}-flang.cfg"
  {
    echo '$-Wl,-L,<CFGDIR>/../lib'
    echo '$-Wl,-rpath,<CFGDIR>/../lib'
    # LLVM >= 23: the intrinsic .mod files (__fortran_type_info & co) are
    # installed by flang-rt under lib/clang/<major>/finclude/flang/<triple>/,
    # and the driver's default lookup (clang's getTargetSubDirPath) only
    # accepts a directory named EXACTLY after its own target triple — on
    # macOS that string carries the OS version (arm64-apple-macosx26.0.0),
    # so no fixed directory name can ever match. flang-rt-zig therefore
    # installs the modules under the conda triple and we point the driver at
    # that directory explicitly (user paths take precedence over the
    # default). Without this, any program using derived types dies with
    # "runtime derived type info descriptor was not generated" (first seen
    # on osx-arm64 with 23.1.1; see docs/10 2026-09-17).
    echo "-fintrinsic-modules-path <CFGDIR>/../lib/clang/${PKG_VERSION%%.*}/finclude/flang/${CONDA_TOOLCHAIN_HOST}"
    if [[ "${target_platform}" == linux-* ]]; then
      echo '$-Wl,-rpath-link,<CFGDIR>/../lib'
      echo "--sysroot=<CFGDIR>/../${CONDA_TOOLCHAIN_HOST}/sysroot"
      echo '-fuse-ld=lld'
      echo '--rtlib=compiler-rt'
    fi
  } > "${cfg}"
  # The driver looks for <triple>-flang.cfg *and* flang.cfg; provide both so it
  # works whether or not the caller passes --target.
  cp "${cfg}" "${PREFIX}/bin/flang.cfg"
  # Compile-only variant for use outside conda (docs/19; template in the
  # recipe dir): the intrinsic-modules line alone. Not read by default — the
  # driver loads flang.cfg — so it changes nothing for conda users.
  sed -e "s|@MAJOR@|${PKG_VERSION%%.*}|g" -e "s|@FINC_TRIPLE@|${CONDA_TOOLCHAIN_HOST}|g" \
    "${RECIPE_DIR}/flang-compile.cfg.in" > "${PREFIX}/bin/flang-compile.cfg"
fi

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
  for c in "${PREFIX}/bin/flang-new" "${PREFIX}"/bin/flang-[0-9]* "${PREFIX}/bin/${FLANG_WASM_TARGET:-none}-flang"; do
    [[ -f "$c" ]] && check_glibc_ceiling "$c"
  done
fi

# Record the exact zig toolchain this package was built with — the audit
# trail for zig-feedstock coupling issues (docs/13).
_tc_dir="${PREFIX}/share/${PKG_NAME:-flang-zig}"   # flang-zig, flang-zig-wasm32, flang-zig-wasm64
mkdir -p "${_tc_dir}"
{
  echo "zig_source=${ZIG_SOURCE:-conda}"
  if [[ "${ZIG_SOURCE:-conda}" == upstream ]]; then
    echo "zig_upstream=$("${ZIG}" version) (ziglang.org archive, sha256 pinned in recipe.yaml)"
  fi
  echo "zig_conda_package=$(ls "${BUILD_PREFIX}"/conda-meta/zig*_*.json 2>/dev/null | xargs -rn1 basename | tr '\n' ' ')"
  echo "zig_abi_target=${ZIG_LINUX_ABI_TARGET:-wrapper-default}"
} > "${_tc_dir}/zig-toolchain.txt"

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
  # zig Mach-O weak-bind addend bug (docs/10 2026-12-03): no data pointer
  # into a weak definition may lose its offset at load.
  _tw_wod=""; for _c in "${BUILD_PREFIX}/bin/llvm-objdump" "${PREFIX}/bin/llvm-objdump"; do [[ -x "${_c}" ]] && { _tw_wod="${_c}"; break; }; done
  [[ -n "${_tw_wod}" ]] || _tw_fail "llvm-objdump not found; cannot run the weak-addend tripwire"
  # Only files this recipe produced: $PREFIX also holds llvm-zig's host
  # tools (its llvm-readobj has 3 lost offsets in code flang does not link).
  python "${RECIPE_DIR}/check-macho-weak-addend.py" --objdump "${_tw_wod}" --new-in-prefix "${PREFIX}" \
    || _tw_fail "a Mach-O binary loses pointer offsets at load (zig weak-bind addend bug, docs/10 2026-12-03)"
fi
