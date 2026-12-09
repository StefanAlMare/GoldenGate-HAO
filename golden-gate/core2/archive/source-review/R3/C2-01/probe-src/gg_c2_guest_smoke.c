/* GG-C2 guest smoke (arm64): exercises CRC32C, 64-bit NEON compare, CNT, LDP/STP pairs, CASP via atomics. */
#include <stdio.h>
#include <stdint.h>
#include <stdatomic.h>
#include <arm_acle.h>
#include <arm_neon.h>
int main(void) {
    uint32_t c = 0; for (uint32_t i = 0; i < 1000; i++) c = __crc32cd(c, (uint64_t)i * 0x9E3779B97F4A7C15ull);
    int64x2_t a = {5, -7}, b = {3, 9}; uint64x2_t gt = vcgtq_s64(a, b);
    uint8x16_t v = vdupq_n_u8(0xF1); uint8_t pc = vaddvq_u8(vcntq_u8(v));
    _Atomic __int128 x = 0; __int128 e = 0; atomic_compare_exchange_strong(&x, &e, ((__int128)7 << 64) | 9);
    __int128 r = atomic_load(&x);
    printf("crc=%08x gt=%llx,%llx cnt=%u pair=%llx:%llx\n", c, (unsigned long long)gt[0], (unsigned long long)gt[1], pc,
           (unsigned long long)(r >> 64), (unsigned long long)r);
    return 0;
}
