// Doar pentru construirea privată a candidatului DSGUARD ca bibliotecă separată (în K1f funcția vine din KeplerHAO.m).
#include <stdarg.h>
#include <stdio.h>
__attribute__((visibility("hidden"))) int gg_kepler_fprintf(FILE *s, const char *f, ...) { va_list a; va_start(a, f); int r = vfprintf(s, f, a); va_end(a); return r; }
