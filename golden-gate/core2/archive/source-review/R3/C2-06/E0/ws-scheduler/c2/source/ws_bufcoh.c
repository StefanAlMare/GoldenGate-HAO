// GG-R4 BUFCOH în ingress-ul WindowServer (GG-ISS-035 = GG-ISSUE-17, pâlpâirea cu NVIDIA): unitate de traducere nouă în
// libGGMetalABIIngress, alături de WSG r2 (gate4.c, cache_namespace.c, ws_display_guard.c, trampoline.s rămân neschimbate).
// Activare: DOAR în WindowServer 53B401F5 (aceeași identitate ca match_main din gate4.c și constructorul ws_display_guard.c: calea
//   GG_WS_PATH + LC_UUID). În orice alt proces constructorul nu face nimic și nu scrie nimic.
// Instalare: sincronă, din constructor (după inițializarea dependențelor: libobjc, Foundation, Metal), NU din notificarea dyld:
//   fără fire, fără dispatch (selecția planificatorului clasic din gate4 cere firul principal singur), fără notificare add-image.
//   Modulul BufCoherence.m (neschimbat, sha f7029790) agață clasele din drivere la inițializarea lor (_objc_addWillInitializeClassFunc).
//   Dacă modulul e deja instalat de altă imagine încărcată înainte, gg_bufcoh_install() deleagă acolo (o singură instalare pe proces).
// Jurnal: liniile GG_BUFCOH merg în jurnalul unificat (public), ca GG_WS_CA_DISPLAY_GUARD, și în stderr.
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach/machine.h>
#include <os/log.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "gg_ws_profile.h"
#include "bc_ingress.h"

extern int gg_bufcoh_install(void);

void gg_bufcoh_log(const char *fmt, ...) {
    char line[256];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    size_t n = strlen(line); if (n && line[n - 1] == '\n') line[n - 1] = 0;
    os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT, "%{public}s", line);
    fprintf(stderr, "%s\n", line);
}
static int gg_bc_is_ws(void) {
    const struct mach_header_64 *h = (const void *)_dyld_get_image_header(0);
    const char *path = _dyld_get_image_name(0);
    if (!h || !path || strcmp(path, GG_WS_PATH) || h->magic != MH_MAGIC_64 || h->cputype != CPU_TYPE_X86_64 ||
        h->ncmds > 4096 || h->sizeofcmds > 1048576) return 0;
    const unsigned char *p = (const void *)(h + 1), *end = p + h->sizeofcmds;
    for (uint32_t i = 0; i < h->ncmds; i++) {
        if ((size_t)(end - p) < 8) return 0;
        const struct load_command *lc = (const void *)p;
        if (lc->cmdsize < 8 || lc->cmdsize > (size_t)(end - p)) return 0;
        if (lc->cmd == LC_UUID && lc->cmdsize >= sizeof(struct uuid_command))
            return !memcmp(((const struct uuid_command *)lc)->uuid, gg_ws_uuid, 16);
        p += lc->cmdsize;
    }
    return 0;
}
__attribute__((constructor)) static void gg_ws_bufcoh_ctor(void) {
    if (!gg_bc_is_ws()) return;              /* tăcut în afara WindowServer 53B401F5 */
    gg_bufcoh_install();                     /* jurnal: „GG_BUFCOH armed …” sau „GG_BUFCOH disabled” */
}
