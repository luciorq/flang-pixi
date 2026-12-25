program num
  implicit none
  integer, parameter :: dp = kind(1.0d0), n = 64
  real(dp) :: a(n,n), b(n,n), c(n,n), x, s
  complex(dp) :: z, w
  integer :: i, j
  do j = 1, n
    do i = 1, n
      a(i,j) = sin(real(i*j, dp)) / real(i + j, dp)
      b(i,j) = cos(real(i - j, dp)) * 1.0e-3_dp
    end do
  end do
  c = matmul(a, b)
  print '(a,es25.17)', 'matmul sum ', sum(c)
  print '(a,es25.17)', 'matmul max ', maxval(abs(c))
  s = 0
  do i = 1, 100000
    x = real(i, dp) * 1.0e-4_dp
    s = s + exp(-x) * log(1.0_dp + x) + atan2(x, 1.0_dp - x) + x**1.5_dp
  end do
  print '(a,es25.17)', 'intrinsics ', s
  z = (1.5_dp, -0.25_dp); w = (0.0_dp, 1.0_dp)
  do i = 1, 50
    z = z * w + sqrt(z) / (z + (1.0_dp, 0.0_dp))
  end do
  print '(a,2es25.17)', 'complex    ', z
  print '(a,es25.17)', 'bessel     ', bessel_j0(2.5_dp) + bessel_yn(2, 3.5_dp)
  print '(a,es25.17)', 'gamma/erf  ', gamma(4.3_dp) + erf(0.7_dp) + erfc_scaled(3.0_dp)
  print '(a,es25.17)', 'norm2      ', norm2(a)
  print '(a,i0,1x,i0)', 'nearest/spacing ', exponent(spacing(1.0_dp)), digits(1.0_dp)
  write(*,'(a)', advance='no') 'list-directed: '
  print *, 1.0_dp/3.0_dp, 2.5e-310_dp, -0.0_dp, huge(1.0_dp)
end program
