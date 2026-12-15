// GG-R4 K1f-bc: legătura jurnalului modulului BufCoherence.m (neschimbat) cu jurnalul K1f (stderr + primele 24 de linii ale procesului
// în jurnalul unificat, public; gg_kepler_fprintf din KeplerHAO.m). Inclus cu -include doar la compilarea BufCoherence.m în K1f.
#include <stdio.h>
int gg_kepler_fprintf(FILE *stream, const char *fmt, ...) __attribute__((format(printf, 2, 3)));
#define BC_LOGF(...) gg_kepler_fprintf(stderr, __VA_ARGS__)
