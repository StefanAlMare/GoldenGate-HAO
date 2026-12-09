/* GG-C2 (CORE2) laboratory only: linked into upstream tests/oracle/atomic16.c on the iMac so that the
 * Penryn paths run on a CPU that has SSE4.2 and AVX. Before main (the oracle and unit tests have no option
 * parsing: stubs_oracle.c): GG_C2_CLEAR=1 clears HAO_CPU_SSE42 and HAO_CPU_ATOM16; GG_C2_CLEAR=penryn clears
 * every optional feature (HAO_CPU_ALL), the feature word a Q9300 has. Never part of the runtime. */
#include "hao/opts.h"
#include "hao/cpufeat.h"
#include <stdlib.h>
#include <string.h>
__attribute__((constructor)) static void gg_c2_clear(void)
{
    const char *e = getenv("GG_C2_CLEAR");
    if (e && !strcmp(e, "1")) hao_opt.cpu_clear |= HAO_CPU_SSE42 | HAO_CPU_ATOM16;
    if (e && !strcmp(e, "penryn")) hao_opt.cpu_clear |= HAO_CPU_ALL;
}
