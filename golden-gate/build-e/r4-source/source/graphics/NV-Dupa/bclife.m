// GG-R4-NV-Dupa / bclife — durata de viață a marcajului BUFCOH pe biblioteca INSTALATĂ (handover GG-E-R4-GO-PHYSICAL-R1 §C, „lifetime”).
// Marcajul „convertit” e un obiect asociat fără retain; runtime-ul ObjC îl șterge la dealocarea resursei. Întrebarea: o resursă nouă,
// NECONVERTITĂ, creată la adresa unei resurse convertite eliberate, moștenește marcajul (și i se sar didModifyRange:/synchronizeResource:)?
// Așteptat: NU. Plus coerența unui buffer convertit după N cicluri.
//   bclife intel|nvidia N        (biblioteca prin GG_BC_LIB și bcshim.o, ca P13c; GG_BUFCOH_DISABLE=1 = A/B)
// Pe fiecare iterație: a = Managed 4 KiB (sub prag: convertit pe NVIDIA) → didModifyRange (control pozitiv: sărit) → eliberat;
//   b = Managed 512 KiB (peste prag: rămâne Managed, nemarcat) → didModifyRange (NU trebuie sărit); la fiecare 50: synchronizeResource:b
//   într-un blit (NU trebuie sărit) și synchronizeResource:a2 (convertit: sărit). Se numără de câte ori b a primit exact adresa lui a.
// Doar citire; procesul propriu; nimic instalat. Compilat FĂRĂ ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int gg_bufcoh_install(void); int gg_bufcoh_state(void); void gg_bufcoh_stats(unsigned *, unsigned *, unsigned *, unsigned *);
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  const char *g = argc > 1 ? argv[1] : "nvidia"; int N = argc > 2 ? atoi(argv[2]) : 2000; if (N < 50) N = 50;
  int r = gg_bufcoh_install(); int st = gg_bufcoh_state();
  id<MTLDevice> dev = nil; NSArray *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) if ((!strcmp(g, "intel")) == (d.lowPower ? 1 : 0)) dev = d;
  if (!dev) { printf("BCL fără dispozitiv %s\nBCL REZULTAT FAIL\n", g); return 3; }
  const char *dn = dev.name.UTF8String; BOOL conv = !dev.hasUnifiedMemory && st == 2;
  printf("BCL %s: hasUnifiedMemory=%d, install=%d, stare=%d → conversie așteptată: %s; N=%d\n", dn, dev.hasUnifiedMemory, r, st, conv ? "DA" : "NU", N);
  unsigned b0 = 0, t0 = 0, m0 = 0, s0 = 0; gg_bufcoh_stats(&b0, &t0, &m0, &s0);
  id<MTLCommandQueue> q = [dev newCommandQueue];
  int reuse = 0, badA = 0, badB = 0, leakMod = 0, leakSync = 0, okModA = 0, okSyncA = 0, nsync = 0;
  for (int i = 0; i < N; i++) { @autoreleasepool {
    id<MTLBuffer> a = [dev newBufferWithLength:4096 options:MTLResourceStorageModeManaged];
    uintptr_t pa = (uintptr_t)a;
    if (!a) badA++;
    else {
      if (a.storageMode != (conv ? MTLStorageModeShared : MTLStorageModeManaged)) badA++;
      unsigned m1 = 0, m2 = 0; gg_bufcoh_stats(NULL, NULL, &m1, NULL);
      ((uint8_t *)a.contents)[0] = (uint8_t)i; [a didModifyRange:NSMakeRange(0, 16)];
      gg_bufcoh_stats(NULL, NULL, &m2, NULL);
      if ((m2 - m1) == (conv ? 1u : 0u)) okModA++;
      [a release];
    }
    id<MTLBuffer> b = [dev newBufferWithLength:512 * 1024 options:MTLResourceStorageModeManaged];
    if (!b) badB++;
    else {
      if ((uintptr_t)b == pa) reuse++;
      if (b.storageMode != MTLStorageModeManaged) badB++;
      unsigned m1 = 0, m2 = 0; gg_bufcoh_stats(NULL, NULL, &m1, NULL);
      ((uint8_t *)b.contents)[0] = (uint8_t)i; [b didModifyRange:NSMakeRange(0, 16)];
      gg_bufcoh_stats(NULL, NULL, &m2, NULL);
      if (m2 != m1) leakMod++;
      if (i % 50 == 0) {
        id<MTLBuffer> a2 = [dev newBufferWithLength:4096 options:MTLResourceStorageModeManaged];
        unsigned s1 = 0, s2 = 0, s3 = 0; gg_bufcoh_stats(NULL, NULL, NULL, &s1);
        id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
        [be synchronizeResource:b]; gg_bufcoh_stats(NULL, NULL, NULL, &s2);
        [be synchronizeResource:a2]; gg_bufcoh_stats(NULL, NULL, NULL, &s3);
        [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
        if (s2 != s1) leakSync++;
        if ((s3 - s2) == (conv ? 1u : 0u)) okSyncA++;
        nsync++; [a2 release];
      }
      [b release];
    }
  } }
  unsigned b1 = 0, t1 = 0, m1 = 0, s1 = 0; gg_bufcoh_stats(&b1, &t1, &m1, &s1);
  printf("BCL %s: adrese refolosite (b la adresa lui a): %d din %d; a cu mod greșit: %d; b cu mod greșit: %d\n", dn, reuse, N, badA, badB);
  printf("BCL %s: control pozitiv a (didModifyRange sărit doar dacă e convertit): %d/%d; synchronizeResource pe a2: %d/%d\n", dn, okModA, N, okSyncA, nsync);
  printf("BCL %s: b NECONVERTIT tratat ca CONVERTIT: didModifyRange %d, synchronizeResource %d (așteptat 0 și 0)\n", dn, leakMod, leakSync);
  printf("BCL %s: contoare modul: buffere convertite +%u, didModifyRange sărite +%u, sincronizări sărite +%u\n", dn, b1 - b0, m1 - m0, s1 - s0);
  // coerența după N cicluri: un buffer convertit scris de CPU, citit de GPU prin blit (fără didModifyRange)
  id<MTLBuffer> c = [dev newBufferWithLength:65536 options:MTLResourceStorageModeManaged];
  id<MTLBuffer> d = [dev newBufferWithLength:65536 options:MTLResourceStorageModeShared];
  uint8_t *cp = (uint8_t *)c.contents; for (int k = 0; k < 65536; k++) cp[k] = (uint8_t)(k * 7 + 3);
  if (!conv) [c didModifyRange:NSMakeRange(0, 65536)];
  memset(d.contents, 0, 65536);
  id<MTLCommandBuffer> cb = [q commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
  [be copyFromBuffer:c sourceOffset:0 toBuffer:d destinationOffset:0 size:65536]; [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
  int diff = 0; const uint8_t *dp = (const uint8_t *)d.contents; for (int k = 0; k < 65536; k++) if (dp[k] != (uint8_t)(k * 7 + 3)) diff++;
  printf("BCL %s: coerența după %d cicluri (64 KiB scris de CPU, citit de GPU): %d octeți diferiți (așteptat 0)\n", dn, N, diff);
  int ok = !badA && !badB && !leakMod && !leakSync && okModA == N && okSyncA == nsync && diff == 0 && !cb.error;
  printf("BCL REZULTAT %s %s\n", ok ? "PASS" : "FAIL", dn);
  return ok ? 0 : 1;
}}
