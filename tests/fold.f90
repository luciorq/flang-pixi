! Compile-time folding through the host math library (docs/10 2026-12-03).
! Every PARAMETER below is folded by flang's host-runtime tables; a flang
! whose tables are broken (zig Mach-O weak-bind addend bug, macOS
! flang-zig 23.1.5 build 0) rejects them with "cannot be computed as a
! constant value". At run time each folded value is compared with the
! same expression evaluated by the program's own libm.
program fold
  implicit none
  real(4), parameter :: a4 = atan(1.0_4), c4 = acos(0.5_4), l4 = log(2.0_4), e4 = exp(1.0_4)
  real(4), parameter :: p4 = 2.0_4**(-2.5_4)
  real(8), parameter :: a8 = atan(1.0_8), c8 = acos(0.5_8), l8 = log(2.0_8), e8 = exp(1.0_8)
  real(8), parameter :: p8 = 2.0_8**(-52.5_8)
  double precision, parameter :: pi = 4d0*datan(1d0)
  real(4) :: x4(5)
  real(8) :: x8(6)
  real(8) :: one8 = 1.0_8, two8 = 2.0_8, half8 = 0.5_8
  real(4) :: one4 = 1.0_4, two4 = 2.0_4, half4 = 0.5_4
  x4 = [atan(one4), acos(half4), log(two4), exp(one4), two4**(-2.5_4)]
  x8 = [atan(one8), acos(half8), log(two8), exp(one8), two8**(-52.5_8), 4d0*datan(one8)]
  if (any(abs([a4, c4, l4, e4, p4] - x4) > 4*spacing(x4))) then
    print *, 'real(4) folded values differ from run time:', [a4, c4, l4, e4, p4], x4
    error stop 1
  end if
  if (any(abs([a8, c8, l8, e8, p8, pi] - x8) > 4*spacing(x8))) then
    print *, 'real(8) folded values differ from run time:', [a8, c8, l8, e8, p8, pi], x8
    error stop 1
  end if
  print '(a,f18.15)', 'fold ok, pi = ', pi
end program fold
