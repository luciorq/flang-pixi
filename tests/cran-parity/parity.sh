#!/usr/bin/env bash
# osx-arm64 parity: CRAN's experimental flang 23.1.1 (mac.r-project.org/tools)
# against flang-zig / flang-rt-zig from prefix.dev universe (docs/10
# 2026-12-25). Runs on an Apple Silicon Mac, e.g. omicron in
# ~/rz/flang-parity (LuLu: network only from ~/.pixi and ~/rz binaries):
#   mkdir -p ~/rz/flang-parity/kit; copy this directory's files and
#   tests/hello.f90 fold.f90 modules.f90 and tests/abi/ into kit/, and
#   flang-23.1.1-darwin22.6.0.tar.xz (sha256 d622136b...6d) into
#   ~/rz/flang-parity; then bash kit/parity.sh > parity.txt.
# Prints a report; writes nothing outside ~/rz/flang-parity.
set -uo pipefail
R=${PARITY_ROOT:-$HOME/rz/flang-parity}
K=$R/kit
cd "$R"
export PIXI_CACHE_DIR=$R/pixi-cache RATTLER_CACHE_DIR=$R/rattler-cache TMPDIR=$R/tmp
mkdir -p "$TMPDIR"
export SDKROOT="$(xcrun --show-sdk-path)"
PIXI=$HOME/.pixi/bin/pixi

# --- CRAN flang (its tarball extracted here, not under /opt/R) --------------
[ -d cran ] || { mkdir cran && tar -xJf flang-23.1.1-darwin22.6.0.tar.xz -C cran; }
CRAN=$R/cran/opt/R/flang-23
# Its bin/flang is a launcher that execs /opt/R/flang-23/bin/<triple>-flang-23
# by absolute path, and its dylibs name /opt/R/flang-23/lib: call the real
# driver through a wrapper with DYLD_LIBRARY_PATH (programs it links take
# its libflang_rt.runtime.0.dylib from there too).
# DYLD_FALLBACK_LIBRARY_PATH, not DYLD_LIBRARY_PATH: dyld reads it only for
# a library missing at its install name (CRAN's /opt/R/... ones), so our
# flang keeps the system's libraries (DYLD_LIBRARY_PATH put CRAN's libc++ in
# front and our flang-23 aborted with std::bad_cast). SIP drops DYLD_* when
# /bin/sh starts, so the wrapper sets it itself.
export DYLD_FALLBACK_LIBRARY_PATH="$CRAN/lib:$CRAN/lib/clang/23/lib/darwin:/usr/local/lib:/usr/lib"
# As CRAN's launcher (bin/flang-23) does: -fintrinsic-modules-path
# <root>/lib/clang/23/finclude/flang/<arch>-<os> (the driver's own triple
# carries the host's macOS version and never matches the shipped dir).
printf '#!/bin/sh\nDYLD_FALLBACK_LIBRARY_PATH="%s" exec "%s" -fintrinsic-modules-path "%s" "$@"\n' "$DYLD_FALLBACK_LIBRARY_PATH" "$CRAN/bin/aarch64-apple-darwin22.6.0-flang-23" "$CRAN/lib/clang/23/finclude/flang/arm64-apple-darwin22.6.0" > "$R/cran-flang"; chmod +x "$R/cran-flang"
echo "== CRAN flang"; "$R/cran-flang" --version 2>&1 | head -2
echo "  load commands of bin/flang-23 (non-system):"; otool -L "$CRAN/bin/flang-23" | grep -v -E '/usr/lib|/System' | sed 's/^/   /'

# --- ours: flang-zig + flang-rt-zig (+ conda-forge zig for the C side) -------
if [ ! -f ours/pixi.toml ]; then
  mkdir -p ours && cd ours
  $PIXI init . >/dev/null
  $PIXI workspace channel add https://prefix.dev/universe --prepend >/dev/null
  $PIXI add "flang-zig==23.1.5" "flang-rt-zig==23.1.5" "zig" >/dev/null
  cd "$R"
fi
OURS=$R/ours/.pixi/envs/default
echo "== ours"; (cd ours && $PIXI list | grep -E "^(flang-zig|flang-rt-zig|lld-zig|llvm-openmp|zig) ")
"$OURS/bin/flang" --version 2>&1 | head -2
ZIGBIN=$(ls "$OURS"/bin/zig* 2>/dev/null | head -1); [ -x "$OURS/bin/zig" ] && ZIGBIN="$OURS/bin/zig"
CC=("$ZIGBIN" cc -target aarch64-macos.13.0-none)
echo "  C side: ${CC[*]} ($("$ZIGBIN" version))"

rt_of() { ls "$1"/lib/clang/*/lib/*/libflang_rt.runtime.a 2>/dev/null | head -1; }
RT_cran=$(rt_of "$CRAN"); RT_ours=$(rt_of "$OURS")
echo "  runtime CRAN: $RT_cran"; echo "  runtime ours: $RT_ours"
FC_cran="$R/cran-flang"; FC_ours="$OURS/bin/flang"

W=$(mktemp -d "$R/run.XXXX"); cd "$W"; echo "  work: $W"

run() { # run <label> <cmd...>: run a built program, print its output tagged
  local l="$1"; shift
  local o; o=$("$@" 2>&1); local rc=$?
  printf '%s\n' "$o" | sed "s/^/[$l] /"; echo "[$l] rc=$rc"
}

echo; echo "== 1. the repo's smoke programs, each compiler with its own runtime (-O2)"
for f in "$K"/hello.f90 "$K"/fold.f90 "$K"/modules.f90 "$K"/num.f90 "$K"/numnc.f90; do
  n=$(basename "$f" .f90)
  for c in cran ours; do
    fc=FC_$c; mkdir -p $c; ( cd $c && "${!fc}" -O2 "$f" -o "$n" ) 2>&1 | sed "s/^/[$c $n build] /"
    [ -x "$c/$n" ] && run "$c $n" "./$c/$n" > "$c/$n.out" || echo "[$c $n] BUILD FAILED" > "$c/$n.out"
  done
  if cmp -s <(sed 's/^\[[a-z]* /[/' cran/$n.out) <(sed 's/^\[[a-z]* /[/' ours/$n.out); then echo "  $n: same output"
  else echo "  $n: OUTPUT DIFFERS"; diff <(sed 's/^\[[a-z]* /[/' cran/$n.out) <(sed 's/^\[[a-z]* /[/' ours/$n.out) | sed 's/^/    /'; fi
done
echo "  numnc.f90 (ours):"; sed "s/^/    /" ours/numnc.out
for o in O0 O3; do
  for c in cran ours; do fc=FC_$c; ( cd $c && "${!fc}" -$o "$K/numnc.f90" -o num_$o ) >/dev/null 2>&1; run "$c" "./$c/num_$o" > $c/num_$o.out; done
  cmp -s <(sed 's/^\[[a-z]*\] //' cran/num_$o.out) <(sed 's/^\[[a-z]*\] //' ours/num_$o.out) && echo "  numnc -$o: same output" || { echo "  numnc -$o: OUTPUT DIFFERS"; diff <(sed 's/^\[[a-z]*\] //' cran/num_$o.out) <(sed 's/^\[[a-z]*\] //' ours/num_$o.out) | sed 's/^/    /'; }
done

echo; echo "== 2. ABI probe (tests/abi: Fortran half by each flang, C half by zig cc)"
"${CC[@]}" -O2 -c "$K/abi/c_side.c" -o c_side.o
for c in cran ours; do
  fc=FC_$c; rt=RT_$c; rt=${!rt}
  "${!fc}" -O2 -c "$K/abi/fortran_side.f90" -o fs_$c.o && \
  "${!fc}" c_side.o fs_$c.o -o abi_$c -L"$(dirname "$rt")" -lflang_rt.runtime && run "abi $c" ./abi_$c | tail -4
done

echo; echo "== 3. module files across compilers (module by one, program by the other)"
for m in cran ours; do for p in cran ours; do
  d=mod_${m}_${p}; mkdir -p $d; fm=FC_$m; fp=FC_$p
  ( cd $d && "${!fm}" -O2 -c "$K/mod_a.f90" -o mod_a.o && "${!fp}" -O2 -c "$K/use_a.f90" -o use_a.o && "${!fp}" mod_a.o use_a.o -o prog ) > $d/build.log 2>&1
  if [ -x $d/prog ]; then echo "  module $m, program $p: $(./$d/prog | tr '\n' '|')"; else echo "  module $m, program $p: BUILD FAILED: $(head -3 $d/build.log | tr '\n' ' ')"; fi
done; done
echo "  mod_a.mod headers: cran $(head -c 60 mod_cran_cran/mod_a.mod | head -1) | ours $(head -c 60 mod_ours_ours/mod_a.mod | head -1)"

echo; echo "== 4. objects across runtimes (compile with one flang, link with the other's driver and runtime)"
for f in numnc modules; do
  for c in cran ours; do fc=FC_$c; "${!fc}" -O2 -c "$K/$f.f90" -o ${f}_$c.o 2>/dev/null; done
  for o in cran ours; do for l in cran ours; do
    fl=FC_$l; "${!fl}" ${f}_$o.o -o x_${f}_${o}_${l} > /dev/null 2>&1 && r=$(./x_${f}_${o}_${l} 2>&1 | md5 -q) || r="LINK/RUN FAILED"
    echo "  $f: object $o, driver+runtime $l: output md5 $r"
  done; done
done

echo; echo "== 5. intrinsic module files and runtime symbols"
mods_cran=$(dirname "$(ls "$CRAN"/lib/clang/*/finclude/flang/*/iso_fortran_env.mod | head -1)")
mods_ours=$(dirname "$(ls "$OURS"/lib/clang/*/finclude/flang/*/iso_fortran_env.mod "$OURS"/include/flang/iso_fortran_env.mod 2>/dev/null | head -1)")
echo "  dirs: $mods_cran | $mods_ours"
for m in iso_fortran_env iso_c_binding ieee_arithmetic __fortran_builtins __fortran_type_info omp_lib; do
  a="$mods_cran/$m.mod"; b="$mods_ours/$m.mod"
  if [ -f "$a" ] && [ -f "$b" ]; then cmp -s "$a" "$b" && s=identical || s="differ ($(diff "$a" "$b" | grep -c '^[<>]') lines)"; else s="missing: $( [ -f "$a" ] || echo cran ) $( [ -f "$b" ] || echo ours )"; fi
  echo "  $m.mod: $s"
done
nm -gUj "$RT_cran" 2>/dev/null | grep -v ':$' | sort -u > syms_cran.txt
nm -gUj "$RT_ours" 2>/dev/null | grep -v ':$' | sort -u > syms_ours.txt
echo "  runtime defined globals: cran $(wc -l < syms_cran.txt), ours $(wc -l < syms_ours.txt); only cran $(comm -23 syms_cran.txt syms_ours.txt | wc -l), only ours $(comm -13 syms_cran.txt syms_ours.txt | wc -l)"
echo "  _Fortran* only in cran (first 15):"; comm -23 syms_cran.txt syms_ours.txt | grep '^__Fortran' | head -15 | sed 's/^/    /'
echo "  _Fortran* only in ours (first 15):"; comm -13 syms_cran.txt syms_ours.txt | grep '^__Fortran' | head -15 | sed 's/^/    /'
echo "  minos: cran $(otool -l "$RT_cran" | grep -A3 LC_BUILD_VERSION | awk '/minos/{print $2}' | sort | uniq -c | tr '\n' ' ') | ours $(otool -l "$RT_ours" | grep -A3 LC_BUILD_VERSION | awk '/minos/{print $2}' | sort | uniq -c | tr '\n' ' ')"
echo "PARITY DONE"
