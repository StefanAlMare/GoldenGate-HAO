/* gg-mapadmit.c (GG-L17, 18.12.2026): oaspetele probei de admitere a cache-ului AOT mapat sub o limită de memorie.
 * 4000 de funcții mici, cu ramificații și bucle (multe blocuri AOT), toate rulate o dată; rezultatul e determinist. */
#include <stdio.h>
#define F(n) __attribute__((noinline)) unsigned f##n(unsigned x) { unsigned r = x * (n##u) + 1u; \
    if (r & 1u) r ^= 0x9e37u * ((n##u) + 3u); else r += ((n##u) << 3); \
    for (unsigned i = 0; i < (x & 3u); i++) r = r * 31u + i; \
    switch (r & 3u) { case 0: r += 7u; break; case 1: r ^= 0x55u; break; case 2: r -= (n##u); break; default: r = (r >> 1) | 1u; } \
    return r; }
#define F10(n) F(n##0) F(n##1) F(n##2) F(n##3) F(n##4) F(n##5) F(n##6) F(n##7) F(n##8) F(n##9)
#define F100(n) F10(n##0) F10(n##1) F10(n##2) F10(n##3) F10(n##4) F10(n##5) F10(n##6) F10(n##7) F10(n##8) F10(n##9)
#define F1000(n) F100(n##0) F100(n##1) F100(n##2) F100(n##3) F100(n##4) F100(n##5) F100(n##6) F100(n##7) F100(n##8) F100(n##9)
F1000(1) F1000(2) F1000(3) F1000(4)
#define P(n) f##n,
#define P10(n) P(n##0) P(n##1) P(n##2) P(n##3) P(n##4) P(n##5) P(n##6) P(n##7) P(n##8) P(n##9)
#define P100(n) P10(n##0) P10(n##1) P10(n##2) P10(n##3) P10(n##4) P10(n##5) P10(n##6) P10(n##7) P10(n##8) P10(n##9)
#define P1000(n) P100(n##0) P100(n##1) P100(n##2) P100(n##3) P100(n##4) P100(n##5) P100(n##6) P100(n##7) P100(n##8) P100(n##9)
static unsigned (*const tab[])(unsigned) = { P1000(1) P1000(2) P1000(3) P1000(4) };
int main(void)
{
    unsigned s = 0;
    for (unsigned k = 0; k < sizeof tab / sizeof tab[0]; k++) s = s * 33u + tab[k](s + k);
    printf("GG-MAPADMIT n=%u sum=%u\n", (unsigned)(sizeof tab / sizeof tab[0]), s);
    return 0;
}
