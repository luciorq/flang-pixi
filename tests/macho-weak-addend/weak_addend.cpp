#include <cstdio>
struct A { static constexpr int arr[4]{1,2,3,4}; };
template <int N> struct T { static constexpr int arr[4]{N,2,3,4}; };
int plain[4]{1,2,3,4};
static const int sarr[4]{1,2,3,4};
struct P { const int *p0, *p1, *p4; };
const P pA{&A::arr[0], &A::arr[1], &A::arr[0]+4};
const P pT{&T<7>::arr[0], &T<7>::arr[1], &T<7>::arr[0]+4};
const P pP{&plain[0], &plain[1], &plain[0]+4};
const P pS{&sarr[0], &sarr[1], &sarr[0]+4};
__attribute__((noinline)) void show(const char*n, const P* p){ std::printf("%s +1:%td +4:%td\n", n, p->p1-p->p0, p->p4-p->p0); }
int main(){ show("inline-static-member", &pA); show("template-static-member", &pT); show("global", &pP); show("static-const", &pS); }
