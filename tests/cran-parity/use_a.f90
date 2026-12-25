program use_a
  use mod_a
  implicit none
  type(vec) :: v
  complex(dp) :: z(3)
  v%x = [3.0_dp, 4.0_dp, 12.0_dp]
  v%tag = 'abc'
  z = scale([(1.0_dp, 2.0_dp), (0.5_dp, -1.0_dp), (0.0_dp, 0.0_dp)], 2.0_dp)
  print '(a,1x,f0.6,1x,i0)', v%tag, v%norm2(), size(v%x)
  print '(6(f0.3,1x))', z
end program
