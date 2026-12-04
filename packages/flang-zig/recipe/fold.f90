! Constant folding through the host math library (docs/10 2026-12-03).
! Every PARAMETER below needs flang's host-runtime folding tables; a flang
! whose tables are broken (zig Mach-O weak-bind addend bug) rejects them
! with "cannot be computed as a constant value". Compile with
! -fsyntax-only; the test fails on any error.
module fold_probe
  implicit none
  real(4), parameter :: a4 = atan(1.0_4), c4 = acos(0.5_4), l4 = log(2.0_4), e4 = exp(1.0_4)
  real(4), parameter :: p4 = 2.0_4**(-2.5_4)
  real(8), parameter :: a8 = atan(1.0_8), c8 = acos(0.5_8), l8 = log(2.0_8), e8 = exp(1.0_8)
  real(8), parameter :: p8 = 2.0_8**(-52.5_8)
  double precision, parameter :: pi = 4d0*datan(1d0)
  real(8), parameter :: t8 = atan2(1.0_8, 1.0_8)
  complex(8), parameter :: z8 = exp((0.0_8, 1.0_8))
end module fold_probe
