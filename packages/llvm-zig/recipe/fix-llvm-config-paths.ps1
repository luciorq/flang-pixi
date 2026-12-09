# Reproducible builds (docs/10 2026-12-08): llvm-config compiles in the source
# and build directories (BuildVariables.inc, written at configure time); they
# differ per build. Same rewrite as build.sh, for Windows. Fails if a build
# path is left. Run from the work dir after the CMake configure.
$f = 'build\tools\llvm-config\BuildVariables.inc'
if (-not (Test-Path $f)) { Write-Error "$f not generated"; exit 1 }
$s = [IO.File]::ReadAllText($f)
$d = $env:SRC_DIR.TrimEnd('\')
$forms = @($d.Replace('\', '\\'), $d.Replace('\', '/'), $d)
foreach ($x in $forms) {
  $s = $s.Replace("$x/build", '/usr/src/llvm-zig/build').Replace("$x\build", '/usr/src/llvm-zig/build').Replace("$x\\build", '/usr/src/llvm-zig/build')
  $s = $s.Replace($x, '/usr/src/llvm-zig')
}
[IO.File]::WriteAllText($f, $s)
foreach ($x in $forms) { if ($s.Contains($x)) { Write-Error "build path left in $f"; exit 1 } }
Write-Host "llvm-config paths rewritten in $f"
