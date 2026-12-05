! Calls twice() from dll_lib.dll through its import library.
program dll_main
  double precision :: x
  x = 1.5d0
  call twice(x)
  if (abs(x - 3d0) > 1d-12) then
    print *, "DLL call FAILED:", x
    stop 1
  end if
  print *, "DLL call ok"
end program
