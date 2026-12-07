// GG-METAL-KEPLER-R1 — forced include for Encoder.m only (clang -include kepler_log.h).
// Routes the encoder's own fprintf(stderr,…) diagnostics through gg_kepler_fprintf (KeplerHAO.m), which
// still writes them to stderr and also keeps the first lines of a process in the unified log.
// The encoder source itself stays byte-identical to the validated one.
#include <stdio.h>
int gg_kepler_fprintf(FILE *stream,const char *fmt,...) __attribute__((format(printf,2,3)));
#define fprintf gg_kepler_fprintf
