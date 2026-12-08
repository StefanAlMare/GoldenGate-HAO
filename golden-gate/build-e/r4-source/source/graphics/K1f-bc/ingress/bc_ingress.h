// GG-R4 ingress (WSG r2 + BUFCOH): legătura jurnalului modulului BufCoherence.m (neschimbat) cu jurnalul unificat al WindowServer.
// Inclus cu -include doar la compilarea BufCoherence.m în ingress. gg_bufcoh_log e în ws_bufcoh.c (ascuns, neexportat).
#include <stdio.h>
__attribute__((visibility("hidden"), format(printf, 1, 2))) void gg_bufcoh_log(const char *fmt, ...);
#define BC_LOGF(...) gg_bufcoh_log(__VA_ARGS__)
