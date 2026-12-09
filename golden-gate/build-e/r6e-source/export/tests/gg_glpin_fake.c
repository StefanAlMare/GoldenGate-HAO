/* GG-GLPIN r2 local test: a fake legacy GL driver. Like GeForceGLDriver it creates a pthread key WITH a
 * destructor in its initializer and never deletes it before being unloaded. Built twice: modern binding
 * (__got in __DATA_CONST, chained fixups) and old binding (__la_symbol_ptr in __DATA, like the PSP drivers). */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
static pthread_key_t gg_fake_key;
static volatile int gg_fake_alive = 0x5a5a;
static void gg_fake_dtor(void *v) { gg_fake_alive++; fprintf(stderr, "FAKE_DTOR\n"); free(v); }
__attribute__((constructor)) static void gg_fake_init(void) {
    int r = pthread_key_create(&gg_fake_key, gg_fake_dtor);
    fprintf(stderr, "FAKE_INIT key=%lu rc=%d\n", (unsigned long)gg_fake_key, r);
}
__attribute__((visibility("default"))) void fake_touch(void) { pthread_setspecific(gg_fake_key, malloc(16)); }
__attribute__((visibility("default"))) unsigned long fake_key(void) { return (unsigned long)gg_fake_key; }
__attribute__((visibility("default"))) void fake_selfdelete(void) {
    fprintf(stderr, "FAKE_SELFDELETE rc=%d\n", pthread_key_delete(gg_fake_key));
}
