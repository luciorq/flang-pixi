@echo on
setlocal enabledelayedexpansion

REM ---------------------------------------------------------------------------
REM Stage 2 (Windows): standalone LLVM Flang against stage-1 llvm-zig.
REM See docs/05-platform-matrix.md, section "win-64", before editing.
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

if not defined ZIG_CC ( echo ERROR: ZIG_CC unset & exit /b 1 )
if not defined ZIG_CXX ( echo ERROR: ZIG_CXX unset & exit /b 1 )

REM -g0: zig cc/c++ emit full DWARF debug info by default, unrelated to
REM optimization flags -- see llvm-zig/recipe/build.bat and
REM docs/10-status-log.md for the full story and the Linux-side measurement.
if not defined CFLAGS set "CFLAGS="
if not defined CXXFLAGS set "CXXFLAGS="
set "CFLAGS=%CFLAGS% -g0 -mcpu=baseline"
set "CXXFLAGS=%CXXFLAGS% -g0 -mcpu=baseline"
REM -mcpu=baseline: the conda wrapper injects it when absent; written out so the
REM scripts also hold with upstream zig (decision 2026-10-10, docs/17 section 9).

set "ZIG_CC_CMAKE=%ZIG_CC:\=/%"
set "ZIG_CXX_CMAKE=%ZIG_CXX:\=/%"
set "ZIG_AR_CMAKE=%ZIG_AR:\=/%"
set "ZIG_RANLIB_CMAKE=%ZIG_RANLIB:\=/%"
set "RECIPE_DIR_CMAKE=%RECIPE_DIR:\=/%"
REM %SRC_DIR% expands with backslashes (C:\Users\...) and CMake reads \U
REM in "C:\Users" as an invalid character escape when the value crosses
REM try_compile boundaries. Forward-slash everything CMake sees.
set "SRC_DIR_CMAKE=%SRC_DIR:\=/%"

REM One flang compile job per 4 GB of free memory, at least 2, at most
REM CPU_COUNT (variants.yaml has the reason; 2026-12-07).
if not defined FLANG_PARALLEL_COMPILE_JOBS (
  for /f %%J in ('powershell -NoProfile -Command "[math]::Max(2,[math]::Min(%CPU_COUNT%,[math]::Floor((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/4194304)))"') do set "FLANG_PARALLEL_COMPILE_JOBS=%%J"
)
if not defined FLANG_PARALLEL_COMPILE_JOBS set "FLANG_PARALLEL_COMPILE_JOBS=2"
echo FLANG_PARALLEL_COMPILE_JOBS=%FLANG_PARALLEL_COMPILE_JOBS%

REM MinGW-w64/UCRT ABI, not MSVC -- see stage 1's build.bat for the full
REM rationale and docs/11-r-zig-integration.md for why R requires it.
if not defined ZIG_WIN_ABI_TARGET set "ZIG_WIN_ABI_TARGET=x86_64-windows-gnu"
set "WIN_ABI_ARGS=-DCMAKE_C_COMPILER_TARGET=%ZIG_WIN_ABI_TARGET%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_CXX_COMPILER_TARGET=%ZIG_WIN_ABI_TARGET%"
set "WIN_ABI_ARGS=%WIN_ABI_ARGS% -DCMAKE_ASM_FLAGS=--target=%ZIG_WIN_ABI_TARGET%"

if not exist "%LIBRARY_LIB%\cmake\mlir\MLIRConfig.cmake" (
  echo ERROR: llvm-zig ^(stage 1^) not found in the host prefix.
  exit /b 1
)

set "CROSS_ARGS="
REM rattler sets build_platform == target_platform in the script env for
REM cross builds too — the classic equality test NEVER detects cross here.
REM Test the target directly instead.
if not "%target_platform%"=="win-arm64" goto :native_build
REM Cross build. goto-style — see llvm-zig/recipe/build.bat for why
REM parenthesized set-blocks are unusable here.
echo == cross build to %target_platform% ==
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
REM zig 0.17 (both conda-forge and upstream builds) ships wcstold for
REM aarch64-windows-gnu and resolves __C_specific_handler from the UCRT api
REM set even with -lkernel32 ahead (docs/17 section 9); the wcstold shim and
REM libcompat_arm64.a that 0.16 needed (docs/10 2026-09-19) are gone since the
REM 2026-10-10 release.
:native_build
echo WIN_ABI_ARGS=%WIN_ABI_ARGS%
echo CROSS_ARGS=%CROSS_ARGS%

REM Upstream MinGW gap: RTBuilder.h's memcpy-fptr getModel specialization is
REM _MSC_VER-only but size_t is unsigned long long here too. See the patch
REM script for the full story (undefined getModel<...unsigned long long> at
REM the first .exe link otherwise).
powershell -ExecutionPolicy Bypass -File "%RECIPE_DIR%\patch-rtbuilder.ps1"
if %ERRORLEVEL% neq 0 exit /b 1

cmake -G Ninja -S flang -B build %WIN_ABI_ARGS% %CROSS_ARGS% ^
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
  -DCMAKE_MODULE_PATH="%SRC_DIR_CMAKE%/cmake/Modules" ^
  -DCMAKE_PROJECT_INCLUDE="%RECIPE_DIR_CMAKE%/cmake-project-include.cmake" ^
  -DBUILD_SHARED_LIBS=OFF ^
  -DLLVM_DIR="%LIBRARY_LIB%/cmake/llvm" ^
  -DLLVM_CMAKE_DIR="%LIBRARY_LIB%/cmake/llvm" ^
  -DCLANG_DIR="%LIBRARY_LIB%/cmake/clang" ^
  -DMLIR_DIR="%LIBRARY_LIB%/cmake/mlir" ^
  -DFLANG_INCLUDE_RUNTIME=OFF ^
  -DFLANG_INCLUDE_TESTS=OFF ^
  -DFLANG_INCLUDE_DOCS=OFF ^
  -DFLANG_PARALLEL_COMPILE_JOBS=%FLANG_PARALLEL_COMPILE_JOBS% ^
  -DLLVM_PARALLEL_LINK_JOBS=1
if %ERRORLEVEL% neq 0 exit /b 1

cmake --build build -j %CPU_COUNT%
if %ERRORLEVEL% neq 0 exit /b 1

cmake --install build
if %ERRORLEVEL% neq 0 exit /b 1

if not exist "%LIBRARY_BIN%\flang.exe" (
  echo ERROR: flang.exe was not installed.
  exit /b 1
)

REM Nothing below reads the CMake build tree: drop it before rattler-build
REM packages. With it in place, C: on kappa fell from 25 GB to 7 GB free
REM during flang-zig's packaging and tests (docs/10 2026-12-06, E6).
rmdir /s /q build

REM Deduplicate flang-new.exe / flang-<major>.exe -- mirrors the unix
REM build.sh dedup (same binary installed twice under different names).
REM Unverified on Windows: fc /b for byte comparison, hardlink via mklink
REM /H since Windows lacks a portable symlink-without-privilege option.
for /f "delims=." %%V in ("%PKG_VERSION%") do set "MAJOR_VER=%%V"
set "FLANG_NEW=%LIBRARY_BIN%\flang-new.exe"
set "FLANG_VERSIONED=%LIBRARY_BIN%\flang-%MAJOR_VER%.exe"
if exist "%FLANG_NEW%" if exist "%FLANG_VERSIONED%" (
  fc /b "%FLANG_NEW%" "%FLANG_VERSIONED%" >nul 2>nul
  if !ERRORLEVEL! equ 0 (
    del /f "%FLANG_NEW%"
    mklink /H "%FLANG_NEW%" "%FLANG_VERSIONED%" >nul
    echo flang-new.exe deduplicated -^> flang-%MAJOR_VER%.exe
  ) else (
    echo WARNING: flang-new.exe and flang-%MAJOR_VER%.exe differ; not deduplicating
  )
)

REM Driver config: route linking through our ld.lld (lld-zig run dep) --
REM without this the MinGW driver invokes bare `ld`, which does not exist
REM in the env. The Windows analog of the unix flang.cfg block. The CRT
REM the driver then finds is extracted by flang-rt-zig (stage 3).
REM LLVM >= 23: intrinsic .mod files live in flang-rt's resource dir under a
REM triple-named directory the driver only finds by exact-name match; point
REM it there explicitly (flang-rt-zig renames the dir to this conda triple).
REM See the unix build.sh and docs/10 2026-09-17.
set "FINC_TRIPLE=x86_64-w64-mingw32"
if "%target_platform%"=="win-arm64" set "FINC_TRIPLE=aarch64-w64-mingw32"
REM NOTE: no inner double quotes here -- cmd toggles its quote state on every
REM `"` (backslash-escaped or not), which put <CFGDIR> outside quotes and
REM turned it into an I/O redirection (first win-64 23.1.1 build).
set "CFG_EXTRA="
REM (win-arm64 no longer needs -lcompat_arm64: zig 0.17, docs/17 section 9)
powershell -Command "$x = '-fuse-ld=lld' + [char]10 + '-fintrinsic-modules-path <CFGDIR>/../lib/clang/%MAJOR_VER%/finclude/flang/%FINC_TRIPLE%' + [char]10; if ('%CFG_EXTRA%') { $x += '%CFG_EXTRA%' + [char]10 }; [IO.File]::WriteAllText('%LIBRARY_BIN%\flang.cfg', $x)"
if not exist "%LIBRARY_BIN%\flang.cfg" ( echo ERROR: flang.cfg not written & exit /b 1 )
REM Compile-only variant for use outside conda (docs/19; template in the
REM recipe dir): the intrinsic-modules line alone. Not read by default.
powershell -NoProfile -Command "(Get-Content -Raw '%RECIPE_DIR%\flang-compile.cfg.in').Replace('@MAJOR@','%MAJOR_VER%').Replace('@FINC_TRIPLE@','%FINC_TRIPLE%') | Set-Content -NoNewline -Encoding ascii '%LIBRARY_BIN%\flang-compile.cfg'"
if not exist "%LIBRARY_BIN%\flang-compile.cfg" ( echo ERROR: flang-compile.cfg not written & exit /b 1 )

REM Strip installed executables -- mirrors the unix build.sh strip pass.
set "STRIP_BIN=%LIBRARY_BIN%\llvm-strip.exe"
REM Cross: the host llvm-strip is a foreign-arch binary -- use the native
REM one from BUILD_PREFIX (llvm-strip handles foreign COFF fine).
if "%target_platform%"=="win-arm64" set "STRIP_BIN=%BUILD_PREFIX%\Library\bin\llvm-strip.exe"
if exist "%STRIP_BIN%" (
  echo == stripping installed executables with %STRIP_BIN% ==
  for %%F in ("%LIBRARY_BIN%\*.exe") do "%STRIP_BIN%" --strip-all "%%F" 2>nul
) else (
  echo WARNING: llvm-strip.exe not found at %STRIP_BIN%, skipping strip pass
)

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
