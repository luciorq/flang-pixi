# Extract zig's materialized MinGW CRT into the layout flang's driver
# searches (user decision 2026-08-27: self-contained, no gcc_impl_win-64
# dependency — the Windows twin of the linux compiler-rt approach).
#
# Background (docs/10, "win-64 COMPLETE"): flang.exe's MinGW driver links
#   crt2.o crtbegin.o ... -lmingw32 -lgcc -lgcc_eh -lmoldname -lmingwex
#   -lmsvcrt -ladvapi32 -lshell32 -luser32 -lkernel32 ... crtend.o
# searching <prefix>\Library\x86_64-w64-mingw32\lib — none of which exist:
# zig keeps its MinGW CRT private, materialized on demand into its cache.
#
# Method: run one verbose `zig cc --target=x86_64-windows-gnu` link of a
# trivial program; zig prints the exact lld-link invocation listing every
# CRT artifact it built (crt2.obj, libmingw32.lib, compiler_rt.lib,
# zigc.lib, api-ms-win-crt-*.lib UCRT import libs, system import libs).
# Harvest those into GNU names:
#   crt2.obj                -> crt2.o
#   dllcrt2.obj             -> dllcrt2.o      (from a second, -shared link)
#   libmingw32.lib          -> libmingw32.a
#   compiler_rt.lib         -> libgcc.a        (zig's libgcc replacement)
#   zigc.lib + api-ms-*.lib -> libmsvcrt.a    (merged via llvm-ar MRI ADDLIB)
#   <sys>.lib               -> lib<sys>.a     (advapi32, kernel32, ...)
#   (empty archives)        -> libgcc_eh.a, libgcc_s.a, libmoldname.a, libmingwex.a
#                              (SEH exception model needs no gcc_eh; modern
#                              mingw-w64 merged mingwex/moldname into mingw32)
#   (empty objects)         -> crtbegin.o, crtend.o (zig links without them;
#                              ctor/dtor handling lives in crt2+mingw32 with
#                              lld; validated by the smoke link)
#
# Reproducible output (docs/10 2026-12-10): zig 0.17.1 compiles its Zig-
# language CRT parts (compiler_rt, zigc) on several threads, and the
# `__anon_<N>` symbol and section names in them change from run to run, even
# in the same directory. A single-job `zig build-exe -j1` gives the same bytes
# in every run, from any directory and with any CPU count (omega tests,
# x86_64-windows-gnu). This script builds them that way first, in a private
# empty zig cache, and takes compiler_rt.lib and zigc.lib from that build.
# The private cache matters: zig's cache key does not include -j, and the
# CMake build before this script has already put a multi-threaded
# compiler_rt in the shared cache under the same key; a -j1 build there
# reuses it (bc2258d: CI and the VM differed by the anon numbers, which
# follow the host's CPU count). Each archive is repacked with the bare object name: zig
# names the member with its cache path (the build directory). The empty
# crtbegin.o / crtend.o are compiled with -g0 from $work with relative names,
# so no CodeView record holds a path, a command line or the build time.
#
# Requires: ZIG_CC (zig activation), llvm-ar on PATH (llvm-zig host dep).
# Output dir passed as -DestLib (e.g. %LIBRARY_PREFIX%\x86_64-w64-mingw32\lib).
param(
    [Parameter(Mandatory=$true)][string]$DestLib,
    # zig target triple for the CRT to extract — x86_64-windows-gnu for
    # win-64, aarch64-windows-gnu for the win-arm64 cross build.
    [string]$ZigTarget = "x86_64-windows-gnu"
)
# "Continue", not "Stop": zig/llvm-ar write progress to stderr and PS turns
# any native stderr into a terminating NativeCommandError under Stop.
$ErrorActionPreference = "Continue"

New-Item -ItemType Directory -Force -Path $DestLib | Out-Null
$work = Join-Path $env:TEMP ("zigcrt-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $work -Force | Out-Null

Set-Content -Path "$work\t.c" -Value @('#include <stdio.h>', 'int main(void){ printf("x\n"); return 0; }')

# Single-job build of the same CRT (see the header) in a private, empty zig
# cache: its compiler_rt.lib and zigc.lib replace the ones on the harvest
# link line below.
if (-not $env:ZIG) { Write-Error "ZIG unset (build.bat sets it)"; exit 1 }
$sharedCache = $env:ZIG_GLOBAL_CACHE_DIR
$sharedLocal = $env:ZIG_LOCAL_CACHE_DIR
$env:ZIG_GLOBAL_CACHE_DIR = "$work\zc"
$env:ZIG_LOCAL_CACHE_DIR = "$work\zc"
Push-Location $work
& cmd /c "`"$env:ZIG`" build-exe -j1 -target $ZigTarget -lc -fstrip t.c --name t0 --verbose-link > `"$work\pre.txt`" 2>&1"
Pop-Location
$env:ZIG_GLOBAL_CACHE_DIR = $sharedCache
$env:ZIG_LOCAL_CACHE_DIR = $sharedLocal
$preLine = ([IO.File]::ReadAllText("$work\pre.txt") -split "`n" | Where-Object { $_ -match 'lld-link' } | Select-Object -First 1)
$zigParts = @{}
foreach ($t in ($preLine -split '\s+' | Where-Object { $_ -match '(^|[\\/])(compiler_rt|zigc)\.lib$' })) {
    $p = $t
    if ($p -notmatch '^[A-Za-z]:') { $p = Join-Path $work $p }
    if (Test-Path $p) { $zigParts[(Split-Path $p -Leaf)] = (Resolve-Path $p).Path }
}
if ($zigParts.Count -ne 2) {
    Write-Host "=== zig build-exe -j1 output ==="
    Write-Host ([IO.File]::ReadAllText("$work\pre.txt"))
    Write-Error "single-job zig build: compiler_rt.lib and zigc.lib not both found"; exit 1
}

# Repack a zig archive with bare member names (zig's names hold the cache
# path). Members are added in their original order; llvm-ar writes zero
# dates and ids on Windows.
function Repack-ZigLib([string]$Lib, [string]$Dest) {
    $dir = Split-Path $Lib -Parent
    $names = @(& llvm-ar t $Lib | ForEach-Object { Split-Path ($_.Trim()) -Leaf })
    if ($LASTEXITCODE -ne 0 -or $names.Count -eq 0) { Write-Error "llvm-ar t $Lib failed"; exit 1 }
    foreach ($n in $names) {
        if (-not (Test-Path (Join-Path $dir $n))) { Write-Error "$n (member of $Lib) not next to it"; exit 1 }
    }
    Remove-Item $Dest -Force -ErrorAction SilentlyContinue
    Push-Location $dir
    & llvm-ar rcsD $Dest @names
    $rc = $LASTEXITCODE
    Pop-Location
    if ($rc -ne 0) { Write-Error "llvm-ar repack of $Lib failed"; exit 1 }
}
# Capture via cmd redirect to a file: PS mangles native stderr into wrapped
# ErrorRecords (Out-String wraps at console width, splitting the long
# lld-link line and defeating the path regex).
& cmd /c "`"$env:ZIG_CC`" --target=$ZigTarget -v `"$work\t.c`" -o `"$work\t.exe`" > `"$work\v.txt`" 2>&1"
$out = [IO.File]::ReadAllText("$work\v.txt")

$lldLine = ($out -split "`n" | Where-Object { $_ -match 'lld-link' } | Select-Object -First 1)
if (-not $lldLine) {
    Write-Host "=== zig -v output (no lld-link line found) ==="
    Write-Host $out
    Write-Error "no lld-link line in zig -v output"; exit 1
}
Write-Host ("lld-link line length: " + $lldLine.Length)

# Every .obj/.lib argument on the link line. CRITICAL: when
# ZIG_GLOBAL_CACHE_DIR sits under the CWD (build.bat sets it to
# %SRC_DIR%\.zig-global-cache), zig prints RELATIVE paths
# (.zig-global-cache\o\<hash>\crt2.obj) - an absolute-only regex harvests
# nothing (the first packaged build shipped empty stubs because of this).
# Tokenize and resolve instead.
$tokens = $lldLine -split '\s+' | Where-Object { $_ -match '\.(obj|lib)$' -and $_ -notmatch '^-' }
$arts = @()
foreach ($t in $tokens) {
    $p = $t
    if ($p -notmatch '^[A-Za-z]:') { $p = Join-Path (Get-Location).Path $p }
    if (Test-Path $p) { $arts += (Resolve-Path $p).Path }
}
$arts = $arts | Sort-Object -Unique

Write-Host ("artifacts parsed: " + $arts.Count)
if ($arts.Count -eq 0) { Write-Host "=== lld-link line ==="; Write-Host $lldLine }
$apiSets = @()
foreach ($a in $arts) {
    $name = Split-Path $a -Leaf
    switch -Wildcard ($name) {
        't.obj'            { }
        't.lib'            { }
        'crt2.obj'         { Copy-Item $a (Join-Path $DestLib 'crt2.o') -Force }
        'libmingw32.lib'   { Copy-Item $a (Join-Path $DestLib 'libmingw32.a') -Force }
        'compiler_rt.lib'  { Repack-ZigLib $zigParts['compiler_rt.lib'] (Join-Path $DestLib 'libgcc.a') }
        'ubsan_rt.lib'     { }
        'zigc.lib'         { Repack-ZigLib $zigParts['zigc.lib'] "$work\zigc.lib"; $apiSets += "$work\zigc.lib" }
        'api-ms-*.lib'     { $apiSets += $a }
        default            { # system import libs: advapi32.lib -> libadvapi32.a
                             $base = [IO.Path]::GetFileNameWithoutExtension($name)
                             Copy-Item $a (Join-Path $DestLib ("lib" + $base + ".a")) -Force }
    }
}

# dllcrt2.o: the DLL entry object (DllMainCRTStartup) that flang's MinGW
# driver puts first on every `-shared` link. The .exe link above never
# builds it, so until flang-rt-zig 2 `flang -shared` failed with "could not
# open 'dllcrt2.o'" (docs/10 2026-12-04, found by r-zig-pixi). A second,
# -shared zig link makes zig materialize dllcrt2.obj; harvest only that.
& cmd /c "`"$env:ZIG_CC`" --target=$ZigTarget -shared -v `"$work\t.c`" -o `"$work\t.dll`" > `"$work\vdll.txt`" 2>&1"
$dllLine = ([IO.File]::ReadAllText("$work\vdll.txt") -split "`n" | Where-Object { $_ -match 'lld-link' } | Select-Object -First 1)
$dllcrt = $null
foreach ($t in ($dllLine -split '\s+' | Where-Object { $_ -match 'dllcrt2\.obj$' })) {
    $p = $t
    if ($p -notmatch '^[A-Za-z]:') { $p = Join-Path (Get-Location).Path $p }
    if (Test-Path $p) { $dllcrt = (Resolve-Path $p).Path }
}
if (-not $dllcrt) {
    Write-Host "=== zig -shared -v output (no dllcrt2.obj found) ==="
    Write-Host ([IO.File]::ReadAllText("$work\vdll.txt"))
    Write-Error "no dllcrt2.obj on the zig -shared link line"; exit 1
}
Copy-Item $dllcrt (Join-Path $DestLib 'dllcrt2.o') -Force

# Merge zigc + UCRT api-set import libs into libmsvcrt.a (the name flang's
# driver asks for). llvm-ar MRI ADDLIB merges archives member-safely.
$mri = @("create " + (Join-Path $DestLib 'libmsvcrt.a'))
foreach ($a in $apiSets) { $mri += ("addlib " + $a) }
$mri += "save"; $mri += "end"
$mriFile = Join-Path $work 'merge.mri'
# Write BOM-free (PS5.1 Set-Content sneaks BOMs in; llvm-ar's MRI parser
# chokes on them) and feed via cmd redirect, not the PS pipeline.
[IO.File]::WriteAllLines($mriFile, [string[]]$mri, (New-Object System.Text.UTF8Encoding($false)))
& cmd /c "llvm-ar -M < `"$mriFile`""
if ($LASTEXITCODE -ne 0) { Write-Error "llvm-ar MRI merge failed"; exit 1 }

# (zig 0.17: aarch64 wcstold present and __C_specific_handler resolved from the
# UCRT api set; the 0.16-era shim + libcompat_arm64.a are gone, docs/17 section 9.)

# Empty archives for the legacy names the driver emits. libgcc_s.a: a
# `-shared` link adds -lgcc_s before -lgcc (MinGW's shared libgcc import
# library); zig has none, and its helpers come from libgcc.a (compiler_rt)
# right after it. Missing until flang-rt-zig 2: E4 (docs/10 2026-12-06)
# found `flang -shared` failing on it in a clean env.
foreach ($n in @('libgcc_eh.a', 'libgcc_s.a', 'libmoldname.a', 'libmingwex.a')) {
    $p = Join-Path $DestLib $n
    Remove-Item $p -Force -ErrorAction SilentlyContinue
    & llvm-ar rcs $p
    if ($LASTEXITCODE -ne 0) { Write-Error "llvm-ar rcs $n failed"; exit 1 }
}

# Empty objects for crtbegin.o / crtend.o: -g0 and relative names from $work,
# so they hold no path, command line or build time (see the header).
Set-Content -Path "$work\empty.c" -Value ''
Push-Location $work
foreach ($n in @('crtbegin.o', 'crtend.o')) {
    & $env:ZIG_CC --target=$ZigTarget -c -g0 empty.c -o $n
    if ($LASTEXITCODE -ne 0) { Pop-Location; Write-Error "zig cc $n failed"; exit 1 }
    Copy-Item $n (Join-Path $DestLib $n) -Force
}
Pop-Location

Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
Write-Host "zig CRT extracted to $DestLib :"
Get-ChildItem $DestLib | ForEach-Object { Write-Host ("  " + $_.Name + "  " + $_.Length) }
