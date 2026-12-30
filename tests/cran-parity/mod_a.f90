module mod_a
  implicit none
  integer, parameter :: dp = kind(1.0d0)
  type :: vec
    real(dp), allocatable :: x(:)
    character(len=:), allocatable :: tag
  contains
    procedure :: norm2 => vec_norm2
  end type
  interface scale
    module procedure scale_r, scale_c
  end interface
contains
  pure function vec_norm2(self) result(r)
    class(vec), intent(in) :: self
    real(dp) :: r
    r = sqrt(sum(self%x**2))
  end function
  elemental function scale_r(a, s) result(r)
    real(dp), intent(in) :: a, s
    real(dp) :: r
    r = a * s
  end function
  elemental function scale_c(a, s) result(r)
    complex(dp), intent(in) :: a
    real(dp), intent(in) :: s
    complex(dp) :: r
    r = a * s
  end function
end module
