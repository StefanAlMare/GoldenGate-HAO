/* test_aks57 r2 — calificarea offline a GG-HAO-IDENTITY-AKS57 r2 (r5j). Nativ x86_64, fără sudo, nimic instalat.
 * A: decizia pură (gg_aks57_scalar_count) pe toate formele cererii: doar forma legacy exactă trece 2 -> 1.
 * B: identificarea cererii AppleKeyStore: serviciul unei conexiuni (unde kernelul îl spune), apelantul (biblioteca client
 *    AppleKeyStore.framework, încărcată aici cu dlopen) și predicatul combinat pe conexiunea AppleKeyStore reală.
 * C: contractul kextului de pe această mașină, citire pură (selectorul 57 = starea unui partener, aici unul inexistent, numai zerouri):
 *    cu 2 valori scalare -> kIOReturnBadArgument așteptat (defectul); cu 1 -> orice alt răspuns (cererea e citită).
 *    Nu se trimite nicio cheie, niciun identificator real, nimic care să schimbe starea AppleKeyStore. */
#include "gg_aks57.h"
#include <mach/mach.h>
#include <dlfcn.h>
#include <string.h>
static int pass, fail, nv;
#define OK(c, ...) do { if (c) { pass++; printf("PASS  "); } else { fail++; printf("FAIL  "); } printf(__VA_ARGS__); printf("\n"); } while (0)
int main(void)
{
    uint64_t in0[2] = {0, 0}, in1[2] = {0, 7};
    uint8_t is[16] = {0}, os_[64] = {0};
    size_t osn = sizeof os_;
    OK(gg_aks57_scalar_count(57, in0, 2, is, sizeof is, os_, &osn) == 1, "A1 forma legacy exactă (57, 2 scalare, a doua 0, structuri) -> 1");
    OK(gg_aks57_scalar_count(57, in1, 2, is, sizeof is, os_, &osn) == 2, "A2 v2 (a doua scalară != 0) -> neschimbat");
    OK(gg_aks57_scalar_count(56, in0, 2, is, sizeof is, os_, &osn) == 2, "A3 alt selector (56) -> neschimbat");
    OK(gg_aks57_scalar_count(58, in0, 2, is, sizeof is, os_, &osn) == 2, "A4 alt selector (58) -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 1, is, sizeof is, os_, &osn) == 1, "A5 deja o scalară -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 3, is, sizeof is, os_, &osn) == 3, "A6 trei scalare -> neschimbat");
    OK(gg_aks57_scalar_count(57, NULL, 2, is, sizeof is, os_, &osn) == 2, "A7 fără vectorul scalar -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 2, NULL, 0, os_, &osn) == 2, "A8 fără structura de intrare -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 2, is, 0, os_, &osn) == 2, "A9 structura de intrare de lungime 0 -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 2, is, sizeof is, NULL, &osn) == 2, "A10 fără structura de ieșire -> neschimbat");
    OK(gg_aks57_scalar_count(57, in0, 2, is, sizeof is, os_, NULL) == 2, "A11 fără lungimea ieșirii -> neschimbat");
    OK(gg_aks_service_kind(mach_task_self()) == 0, "B1 un port care nu e o conexiune IOKit nu e AppleKeyStore");
    OK(gg_aks_service_kind(MACH_PORT_NULL) == 0, "B2 portul nul nu e AppleKeyStore");
    OK(!gg_aks_caller((const void *)&main), "B3 codul acestui test nu e biblioteca client AppleKeyStore");
    OK(!gg_aks_caller(NULL), "B4 o adresă nulă nu e biblioteca client AppleKeyStore");
    static const char *const fw[] = {"/System/Library/PrivateFrameworks/AppleKeyStore.framework/AppleKeyStore",
                                     "/System/Library/PrivateFrameworks/AppleKeyStore.framework/Versions/A/AppleKeyStore"};
    const void *aks_fn = NULL;
    for (unsigned k = 0; k < 2 && !aks_fn; k++) { void *h = dlopen(fw[k], RTLD_LAZY | RTLD_LOCAL); if (h) aks_fn = dlsym(h, "aks_remote_peer_get_state"); }
    if (!aks_fn) aks_fn = dlsym(RTLD_DEFAULT, "aks_remote_peer_get_state");
    Dl_info di; memset(&di, 0, sizeof di);
    if (!aks_fn) { nv++; printf("NOT_VERIFIED  B5 aks_remote_peer_get_state nu se găsește (AppleKeyStore.framework nu se încarcă aici)\n"); }
    else {
        dladdr(aks_fn, &di);
        printf("INFO  B5 aks_remote_peer_get_state în %s\n", di.dli_fname ? di.dli_fname : "(necunoscut)");
        OK(gg_aks_caller(aks_fn), "B5 codul AppleKeyStore.framework (aks_remote_peer_get_state) e recunoscut ca apelant");
    }
    io_service_t svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleKeyStore"));
    if (svc == IO_OBJECT_NULL) { nv++; printf("NOT_VERIFIED  B6/C serviciul AppleKeyStore nu e în registru\n"); }
    else {
        io_connect_t c = IO_OBJECT_NULL; kern_return_t o = IOServiceOpen(svc, mach_task_self(), 0, &c);
        if (o != KERN_SUCCESS) { nv++; printf("NOT_VERIFIED  B6/C IOServiceOpen AppleKeyStore: 0x%08x (fără drept de deschidere)\n", (unsigned)o); }
        else {
            io_service_t gs = IO_OBJECT_NULL; kern_return_t g = IOConnectGetService(c, &gs);
            if (g == KERN_SUCCESS && gs) IOObjectRelease(gs);
            printf("INFO  B6 IOConnectGetService pe conexiunea AppleKeyStore: 0x%08x; gg_aks_service_kind = %d\n", (unsigned)g, gg_aks_service_kind(c));
            OK(gg_aks_service_kind(c) != 0, "B6 conexiunea AppleKeyStore reală nu e luată drept alt serviciu");
            if (aks_fn) OK(gg_aks_target(c, aks_fn), "B7 predicatul complet: conexiunea AppleKeyStore reală + apelant AppleKeyStore.framework -> se traduce");
            else { nv++; printf("NOT_VERIFIED  B7 fără adresa din AppleKeyStore.framework\n"); }
            OK(!gg_aks_target(c, (const void *)&main), "B8 aceeași conexiune, alt apelant -> nu se traduce");
            uint64_t q[2] = {0, 0}; uint8_t qi[16] = {0}, qo[64]; size_t qon = sizeof qo; uint32_t oc = 0;
            kern_return_t k2 = IOConnectCallMethod(c, 57, q, 2, qi, sizeof qi, NULL, &oc, qo, &qon);
            qon = sizeof qo; oc = 0;
            kern_return_t k1 = IOConnectCallMethod(c, 57, q, 1, qi, sizeof qi, NULL, &oc, qo, &qon);
            printf("INFO  C kextul local, selector 57 (partener inexistent): 2 scalare -> 0x%08x, 1 scalară -> 0x%08x\n", (unsigned)k2, (unsigned)k1);
            OK(k2 == kIOReturnBadArgument, "C1 cu 2 scalare kextul răspunde kIOReturnBadArgument (defectul descris de KGP)");
            OK(k1 != kIOReturnBadArgument, "C2 cu 1 scalară kextul citește cererea (alt răspuns decât kIOReturnBadArgument)");
            IOServiceClose(c);
        }
        IOObjectRelease(svc);
    }
    printf("REZULTAT_TEST_AKS57 PASS=%d FAIL=%d NOT_VERIFIED=%d\n", pass, fail, nv);
    return fail ? 1 : 0;
}
