! COMMON block with no BLOCK DATA: fails on wasm without 0005 ("common
! symbols are not yet implemented for Wasm").
subroutine setblk(x)
  real :: x
  real :: a, b
  common /blk/ a, b
  a = x
  b = 2.0 * x
end subroutine setblk
