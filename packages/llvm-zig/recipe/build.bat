@echo on
setlocal enabledelayedexpansion

REM ---------------------------------------------------------------------------
REM Stage 1 (Windows): LLVM + MLIR + Clang + LLD, compiled with zig.
REM
REM Windows is the leg with the most at stake: it is the only platform where a
REM MinGW-ABI flang does not exist anywhere, which is why r-zig-pixi still uses
REM MinGW gfortran there. Read docs/11-r-zig-integration.md before editing.
REM
REM The zig activation on Windows sets ZIG_CC / ZIG_CXX / ZIG_AR / ZIG_RANLIB /
REM ZIG_RC / ZIG_RC_CMAKE, all pointing at .exe wrappers in %LIBRARY_BIN%.
REM ---------------------------------------------------------------------------

if not defined ZIG_GLOBAL_CACHE_DIR set "ZIG_GLOBAL_CACHE_DIR=%SRC_DIR%\.zig-global-cache"
if not exist "%ZIG_GLOBAL_CACHE_DIR%" mkdir "%ZIG_GLOBAL_CACHE_DIR%"

REM --- upstream zig (zig_source == upstream; docs/19 section 6a) -------------
REM The ziglang.org zip is unpacked into %SRC_DIR%\zig-upstream (recipe source
REM list). CMake wants an executable per tool and a .cmd is not one, so build
REM zig-shim.zig (option B, a multi-call Zig program; the same file on every
REM platform, decision 5a) with that zig and the vendored zig-toolchain-core
REM (recipe source zig-toolchain-core\, module ztc), and copy it as
REM zig-cc/c++/ar/ranlib/rc.exe NEXT TO zig.exe (the shim runs %%ZIG%%, the
REM zig.exe in its own directory). Its header lists what it adds.
if not "%ZIG_SOURCE%"=="upstream" goto :zig_ready
set "ZIG=%SRC_DIR%\zig-upstream\zig.exe"
if not exist "%ZIG%" ( echo ERROR: upstream zig not unpacked at %ZIG% & exit /b 1 )
"%ZIG%" version
"%ZIG%" build-exe -O ReleaseSafe --dep ztc "-Mroot=%RECIPE_DIR%\zig-shim.zig" "-Mztc=%SRC_DIR%\zig-toolchain-core\src\root.zig" -femit-bin="%SRC_DIR%\zig-upstream\zig-shim.exe"
if errorlevel 1 ( echo ERROR: building zig-shim.exe failed & exit /b 1 )
for %%T in (cc c++ ar ranlib rc) do copy /y "%SRC_DIR%\zig-upstream\zig-shim.exe" "%SRC_DIR%\zig-upstream\zig-%%T.exe" >nul
set "ZIG_CC=%SRC_DIR%\zig-upstream\zig-cc.exe"
set "ZIG_CXX=%SRC_DIR%\zig-upstream\zig-c++.exe"
set "ZIG_ASM=%SRC_DIR%\zig-upstream\zig-cc.exe"
set "ZIG_AR=%SRC_DIR%\zig-upstream\zig-ar.exe"
set "ZIG_RANLIB=%SRC_DIR%\zig-upstream\zig-ranlib.exe"
set "ZIG_RC=%SRC_DIR%\zig-upstream\zig-rc.exe"
set "ZIG_RC_CMAKE=%SRC_DIR:\=/%/zig-upstream/zig-rc.exe"
if "%target_platform%"=="win-arm64" ( set "ZIG_SHIM_TARGET=aarch64-windows-gnu" ) else ( set "ZIG_SHIM_TARGET=x86_64-windows-gnu" )
"%ZIG_CC%" --version
:zig_ready

if not defined ZIG_CC (
  echo ERROR: ZIG_CC unset - zig activation did not run.
  exit /b 1
)
if not defined ZIG_CXX (
  echo ERROR: ZIG_CXX unset - zig activation did not run.
  exit /b 1
)

echo == zig toolchain ==
"%ZIG%" version
echo ZIG_CC=%ZIG_CC%
echo ZIG_CXX=%ZIG_CXX%

REM -g0: `zig cc`/`zig c++` emit full DWARF debug info by DEFAULT, unrelated
REM to optimization flags -- confirmed on Linux (see build.sh), unverified
REM here but the same zig binary/defaults apply. Without this every static
REM archive and binary balloons; llvm-zig/flang-zig ended up 60-150x larger
REM than conda-forge's equivalents on Linux before this was found. See
REM docs/10-status-log.md.
if not defined CFLAGS set "CFLAGS="
if not defined CXXFLAGS set "CXXFLAGS="
set "CFLAGS=%CFLAGS% -g0 -mcpu=baseline"
set "CXXFLAGS=%CXXFLAGS% -g0 -mcpu=baseline"
REM -mcpu=baseline: the conda wrapper injects it when absent; written out so the
REM scripts also hold with upstream zig (decision 2026-10-10, docs/17 section 9).

REM CMake wants forward slashes for compiler paths on Windows.
set "ZIG_CC_CMAKE=%ZIG_CC:\=/%"
set "ZIG_CXX_CMAKE=%ZIG_CXX:\=/%"
set "ZIG_AR_CMAKE=%ZIG_AR:\=/%"
set "ZIG_RANLIB_CMAKE=%ZIG_RANLIB:\=/%"

if not defined LLVM_PROJECTS set "LLVM_PROJECTS=clang;mlir"
if not defined LLVM_TARGETS_TO_BUILD set "LLVM_TARGETS_TO_BUILD=Native"
if not defined LLVM_PARALLEL_LINK_JOBS set "LLVM_PARALLEL_LINK_JOBS=1"

REM ===========================================================================
REM WINDOWS ABI: MinGW-w64/UCRT, *not* MSVC. This is the whole point of the
REM Windows leg — see docs/11-r-zig-integration.md.
REM
REM R's gnuwin32 build and `zig cc`'s -windows-gnu target are both MinGW.
REM conda-forge's own flang_win-64 targets x86_64-pc-windows-msvc, which is
REM why r-zig-pixi had to drop it and fall back to MinGW gfortran. A
REM MinGW-ABI flang does not exist anywhere; producing one is this project's
REM reason to exist on Windows.
REM
REM zig_win-64's wrappers default to `-target x86_64-windows-msvc`
REM (zig-feedstock: zig_triplet, selected by xc_w64 which is true for the
REM native package too). The wrapper only injects its own -target when the
REM caller supplies none, so passing ours explicitly wins.
REM
REM zig ships the MinGW CRT to make this work: zig-feedstock's own
REM testing/test_mingw_crt.py asserts libucrt.a and libwinpthread.a are
REM present -- UCRT + winpthread, matching conda-forge's MinGW gcc world.
REM
REM Two DIFFERENT settings, do not conflate them:
REM   CMAKE_{C,CXX}_COMPILER_TARGET -> the ABI flang.exe ITSELF is built to
REM   LLVM_DEFAULT_TARGET_TRIPLE    -> the ABI flang EMITS CODE FOR  <-- the
REM                                    one R actually cares about
REM ===========================================================================
if not defined ZIG_WIN_ABI_TARGET set "ZIG_WIN_ABI_TARGET=x86_64-windows-gnu"
if not defined LLVM_WIN_TRIPLE    set "LLVM_WIN_TRIPLE=x86_64-w64-windows-gnu"

set "WIN_ABI_ARGS=-DCMAKE_C_COMPILER_TARGET=%ZIG_WIN_ABI_TARGET%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_CXX_COMPILER_TARGET=%ZIG_WIN_ABI_TARGET%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_ASM_COMPILER_TARGET=%ZIG_WIN_ABI_TARGET%"
REM CMAKE_ASM_COMPILER_TARGET does NOT propagate --target to .S compiles
REM (observed: blake3_sse2_x86-64_windows_gnu.S built with no --target, zig
REM fell back to its MSVC default and died with WindowsSdkNotFound). Pass
REM it as a plain flag, which always reaches the command line.
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_ASM_FLAGS=--target=%ZIG_WIN_ABI_TARGET%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DLLVM_HOST_TRIPLE=%LLVM_WIN_TRIPLE%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DLLVM_DEFAULT_TARGET_TRIPLE=%LLVM_WIN_TRIPLE%"

REM ---------------------------------------------------------------------------
REM Cross build: win-64 -> win-arm64.
REM
REM This is the ONLY cross path in the project, and it is not optional:
REM conda-forge publishes zig_win-arm64 exclusively into the win-64 subdir, so
REM there is no native win-arm64 toolchain to build with.
REM
REM tblgen must run on the build machine, so we hand LLVM a previously built
REM native (win-64) llvm-zig via LLVM_NATIVE_TOOL_DIR. The recipe adds it to
REM requirements/build when build_platform != target_platform.
REM
REM IMPORTANT: the win-64 llvm-zig used here must have been built with AArch64
REM in LLVM_TARGETS_TO_BUILD, or its tools cannot handle the arm64 target.
REM See docs/05-platform-matrix.md.
REM ---------------------------------------------------------------------------
set "CROSS_ARGS="
REM rattler sets build_platform == target_platform in the script env for
REM cross builds too — the classic equality test NEVER detects cross here.
REM Test the target directly instead.
if not "%target_platform%"=="win-arm64" goto :native_build
REM Cross build (win-64 -> win-arm64). NOTE goto-style flow, NOT a
REM parenthesized block: delayed expansion (!VAR!) is inactive in the
REM packaged conda_build.bat context, and %VAR% inside (...) expands at
REM parse time — both silently produced garbage cmake args on the first
REM cross attempt (literal !NATIVE_BIN_CMAKE! and a leftover x86_64
REM triple). Straight-line code expands %VAR% correctly per line.
echo == cross build to %target_platform% ==
if not exist "%BUILD_PREFIX%\Library\bin\llvm-tblgen.exe" (
  echo ERROR: cross build needs a native llvm-zig in BUILD_PREFIX.
  exit /b 1
)
set "NATIVE_BIN_CMAKE=%BUILD_PREFIX:\=/%/Library/bin"
set "CROSS_ARGS=-DCMAKE_SYSTEM_NAME=Windows -DCMAKE_SYSTEM_PROCESSOR=ARM64"
set "CROSS_ARGS=%CROSS_ARGS% -DLLVM_NATIVE_TOOL_DIR=%NATIVE_BIN_CMAKE%"
set "CROSS_ARGS=%CROSS_ARGS% -DLLVM_TABLEGEN=%NATIVE_BIN_CMAKE%/llvm-tblgen.exe"
set "CROSS_ARGS=%CROSS_ARGS% -DMLIR_TABLEGEN_EXE=%NATIVE_BIN_CMAKE%/mlir-tblgen.exe"
set "CROSS_ARGS=%CROSS_ARGS% -DCLANG_TABLEGEN=%NATIVE_BIN_CMAKE%/clang-tblgen.exe"
set "CROSS_ARGS=%CROSS_ARGS% -DLLVM_CONFIG_PATH=%NATIVE_BIN_CMAKE%/llvm-config.exe"
set "WIN_ABI_ARGS=-DCMAKE_C_COMPILER_TARGET=aarch64-windows-gnu"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_CXX_COMPILER_TARGET=aarch64-windows-gnu"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_ASM_FLAGS=--target=aarch64-windows-gnu"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DLLVM_HOST_TRIPLE=aarch64-w64-windows-gnu"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DLLVM_DEFAULT_TARGET_TRIPLE=aarch64-w64-windows-gnu"
REM The MLIR ExecutionEngine runner-utils DLLs stay off on the cross leg:
REM flang never uses the JIT/runners (the zig 0.16 wcstold gap that first
REM forced this is fixed in 0.17, docs/17 section 9; kept for parity).
set "CROSS_ARGS=%CROSS_ARGS% -DMLIR_ENABLE_EXECUTION_ENGINE=OFF"
REM zig 0.17 (both conda-forge and upstream builds) ships wcstold for
REM aarch64-windows-gnu and resolves __C_specific_handler from the UCRT api
REM set even with -lkernel32 ahead (docs/17 section 9); the wcstold shim and
REM libcompat_arm64.a that 0.16 needed (docs/10 2026-09-19) are gone since the
REM 2026-10-10 release.
:native_build
echo WIN_ABI_ARGS=%WIN_ABI_ARGS%
echo CROSS_ARGS=%CROSS_ARGS%

REM The zig wrapper .exe on Windows strips embedded quotes when it re-spawns
REM zig, so llvm-config's add_compile_definitions(CMAKE_CFG_INTDIR="$<CONFIG>")
REM reaches the compiler as a bare identifier ("use of undeclared identifier
REM 'Release'", found at target 5935/6659 of the first win-64 build).
REM llvm-config.cpp guards every use with #if defined(CMAKE_CFG_INTDIR), so
REM simply removing the define compiles cleanly. Idempotent line filter.
powershell -Command "$f='llvm/tools/llvm-config/CMakeLists.txt'; (Get-Content $f) | Where-Object { $_ -notmatch 'add_compile_definitions.CMAKE_CFG_INTDIR' } | Set-Content $f"
if %ERRORLEVEL% neq 0 (
  echo ERROR: llvm-config CMakeLists filter failed - is powershell on PATH?
  echo        SYSTEM-context tasks need C:\Windows\System32\WindowsPowerShell\v1.0 in PATH.
  exit /b 1
)

REM Stale-build-tree defense — see build.sh comment.
rmdir /s /q build 2>nul
REM Stale-host-prefix defense (see build.sh): previous generations' lld
REM files persist in the reused prefix and would get packaged.
del /q "%LIBRARY_BIN%\lld.exe" "%LIBRARY_BIN%\ld.lld.exe" "%LIBRARY_BIN%\ld64.lld.exe" "%LIBRARY_BIN%\lld-link.exe" "%LIBRARY_BIN%\wasm-ld.exe" 2>nul
del /q "%LIBRARY_LIB%\lld*.lib" 2>nul
rmdir /s /q "%LIBRARY_PREFIX%\include\lld" 2>nul
rmdir /s /q "%LIBRARY_LIB%\cmake\lld" 2>nul

cmake -G Ninja -S llvm -B build %WIN_ABI_ARGS% %CROSS_ARGS% ^
  -DCMAKE_C_COMPILER="%ZIG_CC_CMAKE%" ^
  -DCMAKE_CXX_COMPILER="%ZIG_CXX_CMAKE%" ^
  -DCMAKE_ASM_COMPILER="%ZIG_CC_CMAKE%" ^
  -DCMAKE_AR="%ZIG_AR_CMAKE%" ^
  -DCMAKE_RANLIB="%ZIG_RANLIB_CMAKE%" ^
  -DCMAKE_RC_COMPILER="%ZIG_RC_CMAKE%" ^
  -DCMAKE_BUILD_TYPE=Release ^
  -DLLVM_APPEND_VC_REV=OFF ^
  -DCMAKE_INSTALL_PREFIX="%LIBRARY_PREFIX%" ^
  -DCMAKE_PREFIX_PATH="%LIBRARY_PREFIX%" ^
  -DCMAKE_CXX_STANDARD=17 ^
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON ^
  -DPython3_EXECUTABLE="%BUILD_PREFIX%\python.exe" ^
  -DLLVM_ENABLE_PROJECTS="%LLVM_PROJECTS%" ^
  -DLLVM_TARGETS_TO_BUILD="%LLVM_TARGETS_TO_BUILD%" ^
  -DLLVM_PARALLEL_LINK_JOBS="%LLVM_PARALLEL_LINK_JOBS%" ^
  -DLLVM_ENABLE_RTTI=ON ^
  -DLLVM_ENABLE_ASSERTIONS=OFF ^
  -DLLVM_ENABLE_ZLIB=OFF ^
  -DLLVM_ENABLE_ZSTD=OFF ^
  -DLLVM_ENABLE_LIBXML2=OFF ^
  -DLLVM_ENABLE_TERMINFO=OFF ^
  -DLLVM_BUILD_LLVM_DYLIB=OFF ^
  -DLLVM_LINK_LLVM_DYLIB=OFF ^
  -DLLVM_INCLUDE_BENCHMARKS=OFF ^
  -DLLVM_INCLUDE_DOCS=OFF ^
  -DLLVM_INCLUDE_EXAMPLES=OFF ^
  -DLLVM_INCLUDE_TESTS=OFF ^
  -DLLVM_INCLUDE_UTILS=ON ^
  -DLLVM_INSTALL_UTILS=ON ^
  -DCLANG_INCLUDE_TESTS=OFF ^
  -DCLANG_INCLUDE_DOCS=OFF ^
  -DMLIR_INCLUDE_TESTS=OFF ^
  -DMLIR_INCLUDE_DOCS=OFF ^
  -DLLD_INCLUDE_TESTS=OFF ^
  -DLLVM_TOOL_LLVM_EXEGESIS_BUILD=OFF ^
  -DLLVM_TOOL_LLD_BUILD=OFF ^
  -DLLVM_HAS_LOGF128=OFF
if %ERRORLEVEL% neq 0 exit /b 1

REM Reproducible builds: llvm-config's compiled-in build paths (build.sh has the reason)
powershell -NoProfile -ExecutionPolicy Bypass -File "%RECIPE_DIR%\fix-llvm-config-paths.ps1"
if %ERRORLEVEL% neq 0 exit /b 1
cmake --build build -j %CPU_COUNT%
if %ERRORLEVEL% neq 0 exit /b 1

cmake --install build
if %ERRORLEVEL% neq 0 exit /b 1

REM tblgen safety net - see the unix script for the rationale.
for %%T in (llvm-tblgen mlir-tblgen clang-tblgen) do (
  if not exist "%LIBRARY_BIN%\%%T.exe" (
    if exist "build\bin\%%T.exe" copy /Y "build\bin\%%T.exe" "%LIBRARY_BIN%\%%T.exe"
  )
)

REM Nothing below reads the CMake build tree: drop it now. On kappa an
REM X86;AArch64 build tree plus rattler-build's packaging of the ~5 GB
REM install took C: from 25 GB to 4.6 GB free (docs/10 2026-12-06, E6);
REM other sessions share that disk.
rmdir /s /q build

REM Strip installed binaries and plugin DLLs -- mirrors the unix build.sh
REM strip pass (llvm-strip --strip-all/--strip-unneeded). Unverified on
REM Windows; llvm-strip.exe existence/behavior not yet confirmed there.
set "STRIP_BIN=%LIBRARY_BIN%\llvm-strip.exe"
REM Cross: the host llvm-strip is a foreign-arch binary -- use the native
REM one from BUILD_PREFIX (llvm-strip handles foreign COFF fine).
if "%target_platform%"=="win-arm64" set "STRIP_BIN=%BUILD_PREFIX%\Library\bin\llvm-strip.exe"
if exist "%STRIP_BIN%" (
  echo == stripping installed binaries with %STRIP_BIN% ==
  for %%F in ("%LIBRARY_BIN%\*.exe") do "%STRIP_BIN%" --strip-all "%%F" 2>nul
  for %%F in ("%LIBRARY_BIN%\*.dll") do "%STRIP_BIN%" --strip-unneeded "%%F" 2>nul
) else (
  echo WARNING: llvm-strip.exe not found at %STRIP_BIN%, skipping strip pass
)

if not exist "%LIBRARY_PREFIX%\share\llvm-zig" mkdir "%LIBRARY_PREFIX%\share\llvm-zig"
(
  echo llvm_version=%PKG_VERSION%
  echo llvm_projects=%LLVM_PROJECTS%
  echo llvm_targets=%LLVM_TARGETS_TO_BUILD%
  echo cxx_runtime=zig-bundled-libc++ ^(static^)
) > "%LIBRARY_PREFIX%\share\llvm-zig\build-info.txt"

REM Reset ERRORLEVEL: on cross builds the host llvm-strip.exe is a
REM foreign-arch binary whose failed invocations (tolerated per-file via
REM 2>nul) otherwise leave a poisoned exit code that fails the whole
REM script AFTER a successful build.
ver >nul

REM --- tripwire (docs/18 section 6.6): load-time imports = OS DLLs + UCRT api-sets only
REM Positive allowlist (KERNEL32/ntdll/ADVAPI32/SHELL32/ole32/VERSION + api-ms-win-crt-*);
REM a VCRUNTIME140/MSVCP140/libc++/libwinpthread/libomp import fails the build here,
REM not at a consumer. Cross: the native llvm-objdump from BUILD_PREFIX, like strip.
set "OBJDUMP_BIN=%LIBRARY_BIN%\llvm-objdump.exe"
if "%target_platform%"=="win-arm64" set "OBJDUMP_BIN=%BUILD_PREFIX%\Library\bin\llvm-objdump.exe"
powershell -ExecutionPolicy Bypass -File "%RECIPE_DIR%\check-imports.ps1" -ObjDump "%OBJDUMP_BIN%" -Dir "%LIBRARY_BIN%"
if %ERRORLEVEL% neq 0 exit /b 1
