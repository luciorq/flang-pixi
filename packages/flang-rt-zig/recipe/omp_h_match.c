/* Build-time check for the 0003 patch (decision 48a): R's Rinternals.h
   remaps `match` to Rf_match, and a package may include it before omp.h.
   Compiled with -fopenmp against the installed omp.h by build.sh and
   build.bat; compile only, so cross builds run it too. */
#define match Rf_match
#include <omp.h>
int Rf_match = 1;
int omp_h_match_check(void) { return match + omp_is_initial_device(); }
