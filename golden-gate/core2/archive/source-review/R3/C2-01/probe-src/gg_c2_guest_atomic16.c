/* GG-C2 guest atomic16 (arm64): 2 writers store complementary 128-bit patterns, 2 readers count torn pairs.
 * Also a CAS counter: N threads x M increments of a 128-bit counter must end exact. */
#include <stdio.h>
#include <stdint.h>
#include <stdatomic.h>
#include <pthread.h>
#define ITER 200000
static _Alignas(16) _Atomic __int128 cell, ctr;
static _Atomic int stop;
static unsigned long torn[2];
static void *writer(void *a) { uint64_t k = (uintptr_t)a ? ~0ull : 0x5555555555555555ull;
  for (int i = 0; i < ITER; i++) atomic_store(&cell, ((__int128)k << 64) | k); return 0; }
static void *reader(void *a) { int id = (int)(uintptr_t)a; unsigned long t = 0;
  while (!atomic_load(&stop)) { __int128 v = atomic_load(&cell); if ((uint64_t)(v >> 64) != (uint64_t)v) t++; } torn[id] = t; return 0; }
static void *adder(void *a) { for (int i = 0; i < ITER / 4; i++) { __int128 o = atomic_load(&ctr); while (!atomic_compare_exchange_weak(&ctr, &o, o + ((__int128)1 << 64) + 1)); } return 0; }
int main(void) {
  pthread_t w[2], r[2], c[4];
  for (int i = 0; i < 2; i++) pthread_create(&r[i], 0, reader, (void *)(uintptr_t)i);
  for (int i = 0; i < 2; i++) pthread_create(&w[i], 0, writer, (void *)(uintptr_t)i);
  for (int i = 0; i < 2; i++) pthread_join(w[i], 0);
  atomic_store(&stop, 1);
  for (int i = 0; i < 2; i++) pthread_join(r[i], 0);
  for (int i = 0; i < 4; i++) pthread_create(&c[i], 0, adder, 0);
  for (int i = 0; i < 4; i++) pthread_join(c[i], 0);
  __int128 v = atomic_load(&ctr);
  printf("torn=%lu ctr_hi=%llu ctr_lo=%llu expected=%d %s\n", torn[0] + torn[1], (unsigned long long)(v >> 64), (unsigned long long)v, ITER,
         (torn[0] + torn[1] == 0 && (uint64_t)v == ITER && (uint64_t)(v >> 64) == ITER) ? "PASS" : "FAIL");
  return 0;
}
