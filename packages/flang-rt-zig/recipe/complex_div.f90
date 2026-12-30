! Complex division at run time: compiles to calls of compiler-rt's ___divdc3 /
! ___divsc3 (Apple's arm64 libSystem has neither), so the link needs the
! builtins archive in flang's resource dir (docs/10 2026-12-25: flang-rt-zig
! 8 on osx-arm64 failed this link, CRAN's flang 23.1.1 too). The operands
! come from an internal read, so nothing is folded at compile time.
program complex_div
  implicit none
  complex(8) :: a, b, q
  complex(4) :: c, d, r
  character(len=32) :: s = '(1.0,2.0) (1.0,3.0)'
  read(s, *) a, b
  c = cmplx(a, kind=4); d = cmplx(b, kind=4)
  q = a / b
  r = c / d
  ! (1+2i)/(1+3i) = (7 - i)/10
  if (abs(q - (0.7d0, -0.1d0)) > 1d-12) then
    print *, 'complex_div: FAILED (double)', q
    error stop 1
  end if
  if (abs(r - (0.7, -0.1)) > 1e-5) then
    print *, 'complex_div: FAILED (single)', r
    error stop 1
  end if
  print '(a,2f8.4)', ' complex_div: OK', q
end program
