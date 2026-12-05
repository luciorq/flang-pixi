! Built into a DLL by the flang-rt-zig Windows test: `flang -shared` needs
! dllcrt2.o from extract-zig-crt.ps1 (docs/10 2026-12-04).
subroutine twice(x)
  double precision, intent(inout) :: x
  x = 2d0*x
end subroutine
