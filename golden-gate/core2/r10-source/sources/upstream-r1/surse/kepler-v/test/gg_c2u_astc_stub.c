// GG-C2U-05 (CORE2) · doar pentru proba de pe iMac: jurnalul lui libGGKeplerFramebuffer (gg_kepler_fprintf) spre stderr.
#include <stdarg.h>
#include <stdio.h>
int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt); int n = vfprintf(stream ? stream : stderr, fmt, ap); va_end(ap); return n;
}
