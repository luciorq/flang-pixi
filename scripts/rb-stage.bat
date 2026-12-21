@echo off
REM Windows twin of rb-stage.sh: build one package with standalone rattler-build
REM (variants.yaml honoured) and copy the result into channel\<subdir>.
REM   scripts\rb-stage.bat <package> [target_platform] [extra rattler-build args...]
REM   (extra args as in rb-stage.sh, e.g. -c https://prefix.dev/universe so a
REM   stage finds a published package its tests need)
REM Env: RB_OUT (output/work dir, default %ROOT%\rb-out), RB_TEST (native|skip).
setlocal EnableDelayedExpansion
set "PKG=%~1"
if "%PKG%"=="" ( echo usage: rb-stage.bat ^<package^> [target_platform] & exit /b 1 )
set "ROOT=%~dp0.."
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
set "HOST=win-64"
set "TARGET=%~2"
if "%TARGET%"=="" set "TARGET=%HOST%"
set "EXTRA="
:argloop
if "%~3"=="" goto argsdone
set "EXTRA=!EXTRA! %3"
shift /3
goto argloop
:argsdone
set "BP="
set "TEST=%RB_TEST%"
if not "%TARGET%"=="%HOST%" (
  set "BP=--build-platform %HOST%"
  if "!TEST!"=="" set "TEST=skip"
)
if "!TEST!"=="" set "TEST=native"
if "%RB_OUT%"=="" set "RB_OUT=%ROOT%\rb-out"
if not exist "%RB_OUT%" mkdir "%RB_OUT%"
REM A failed stage leaves its work tree behind; clear it BEFORE building too
REM (2026-10-07: 20 GB of a failed win-arm64 attempt filled kappa's disk).
rmdir /s /q "%RB_OUT%\bld" 2>nul
set "CHAN=file:///%ROOT:\=/%/channel"
echo == rattler-build %PKG% -^> %TARGET% (build %HOST%, test=!TEST!, out=%RB_OUT%)
REM The release epoch: --exclude-newer for the solver and the canonical stamp (rb-stage.sh has the reason)
set "EPOCH=%SOURCE_DATE_EPOCH%"
if "!EPOCH!"=="" for /f %%E in ('python -c "import json; print(json.load(open(r'%ROOT%\scripts\build-alignment.json'))['source_date_epoch'])"') do set "EPOCH=%%E"
for /f %%T in ('python -c "import datetime; print(datetime.datetime.fromtimestamp(int('!EPOCH!'), datetime.UTC).strftime('%%Y-%%m-%%dT%%H:%%M:%%SZ'))"') do set "EXCLUDE_NEWER=%%T"
rattler-build build --exclude-newer !EXCLUDE_NEWER! --recipe "%ROOT%\packages\%PKG%\recipe\recipe.yaml" --variant-config "%ROOT%\packages\%PKG%\recipe\variants.yaml" --target-platform %TARGET% !BP! --test !TEST! -c "%CHAN%" -c conda-forge --output-dir "%RB_OUT%" !EXTRA!
if errorlevel 1 exit /b 1
REM tripwire: no C-stdlib floor above the recipe's c_stdlib_version
for /f "delims=" %%F in ('dir /b /o-d "%RB_OUT%\%TARGET%\%PKG%-*.conda"') do ( set "BUILT=%RB_OUT%\%TARGET%\%%F" & goto :gotbuilt )
:gotbuilt
REM flang-rt-zig's recipe has a second output since 23.1.5 build 0: libomp.
set "BUILT_OMP="
if "%PKG%"=="flang-rt-zig" for /f "delims=" %%F in ('dir /b /o-d "%RB_OUT%\%TARGET%\llvm-openmp-2*.conda"') do if not defined BUILT_OMP set "BUILT_OMP="%RB_OUT%\%TARGET%\%%F""
pixi exec --spec "python>=3.14" --spec pyyaml python "%ROOT%\scripts\check-stdlib-floor.py" "%ROOT%\packages\%PKG%\recipe\variants.yaml" "!BUILT!" !BUILT_OMP!
if errorlevel 1 exit /b 1
python "%ROOT%\vendor\zig-toolchain-core\tools\check-macho-relocatable\check-macho-relocatable.py" "!BUILT!" !BUILT_OMP!
if errorlevel 1 exit /b 1
REM Reproducible packages (rb-stage.sh has the reason, docs/10 2026-12-07):
REM fixed timestamps and paths before the package enters the channel.
if "!EPOCH!"=="" ( echo rb-stage: no epoch ^(SOURCE_DATE_EPOCH or source_date_epoch in build-alignment.json^) & exit /b 1 )
python "%ROOT%\vendor\zig-toolchain-core\tools\canonicalize-conda\canonicalize-conda.py" --epoch !EPOCH! --map "%RB_OUT%=/rb-out" --map "%ROOT%\channel=/rb-out" "!BUILT!" !BUILT_OMP!
if errorlevel 1 exit /b 1
REM re-index the output dir too: rattler-build solves from it (rb-stage.sh)
pixi exec rattler-index fs "%RB_OUT%" --force
if errorlevel 1 exit /b 1
pixi exec --spec "python>=3.14" python "%ROOT%\scripts\publish-crossbuilt.py" "%RB_OUT%\%TARGET%" "%ROOT%\channel\%TARGET%"
if errorlevel 1 exit /b 1
rmdir /s /q "%RB_OUT%\bld" 2>nul
REM src_cache is kept on purpose (source tarball reuse across stages; see rb-stage.sh)
exit /b 0
