// libggmtlarchive · CORE2 · gardă SISTEMICĂ pentru arhivele Metal precompilate în procesele x86_64 NATIVE (fără HAO).
// Pe GeForce Kepler/OCLP, Metal 27 cade (SIGABRT „sliceIDForDevice: Target device architecture is nil”) la ORICE fișier de arhivă nevid
// (măsurat MBP91, GG-METAL-ARCHIVE-R3: 84/84). Garda face ce face deja Metal pentru un fișier gol: întoarce nil + NSError, iar apelantul
// (RenderBox, IconRendering, ...) ia ramura de eroare și compilează normal. Aceeași regulă ca garda g2 din libhao_identity (procesele HAO),
// aici pentru procesele native. Nu se activează în procesele HAO (libhao încărcat) și nu face nimic dacă Metal nu se încarcă.
#include <objc/runtime.h>
#include <objc/message.h>
#include <mach-o/dyld.h>
#include <sys/stat.h>
#include <unistd.h>
#include <string.h>
#include <stdatomic.h>
#include <os/log.h>

typedef id (*init_fn)(id, SEL, unsigned long, id, id, id *);
static init_fn g_orig; static atomic_int g_done;

static int hao_process(void) {
  for (uint32_t i = 0, n = _dyld_image_count(); i < n; i++) { const char *p = _dyld_get_image_name(i); if (p && strstr(p, "/usr/lib/hao/libhao")) return 1; }
  return 0;
}
static int nonempty_file(id url) {
  if (!url) return 0;
  const char *(*str)(id, SEL) = (void *)objc_msgSend;
  id path = ((id (*)(id, SEL))objc_msgSend)(url, sel_registerName("path")); if (!path) return 0;
  const char *c = str(path, sel_registerName("fileSystemRepresentation")); struct stat st;
  return c && stat(c, &st) == 0 && S_ISREG(st.st_mode) && st.st_size > 0 && access(c, R_OK) == 0;
}
static id guarded(id self, SEL _cmd, unsigned long opt, id dev, id url, id *err) {
  if (nonempty_file(url)) {
    if (err) {
      Class E = objc_getClass("NSError"); Class S = objc_getClass("NSString");
      id dom = ((id (*)(id, SEL, const char *))objc_msgSend)((id)S, sel_registerName("stringWithUTF8String:"), "MTLBinaryArchiveDomain");
      *err = ((id (*)(id, SEL, id, long, id))objc_msgSend)((id)E, sel_registerName("errorWithDomain:code:userInfo:"), dom, 1, nil);
    }
    os_log(OS_LOG_DEFAULT, "GG_C2_ARCHIVE guard: arhivă precompilată refuzată (dispozitiv legacy), apelantul compilează");
    ((void (*)(id, SEL))objc_msgSend)(self, sel_registerName("release"));
    return nil;
  }
  return g_orig(self, _cmd, opt, dev, url, err);
}
static void try_install(void) {
  if (atomic_load(&g_done)) return;
  Class c = objc_lookUpClass("_MTLBinaryArchive"); if (!c) return;
  Method m = class_getInstanceMethod(c, sel_registerName("initWithOptions:device:url:error:")); if (!m) return;
  if (atomic_exchange(&g_done, 1)) return;
  if (hao_process()) return;
  g_orig = (init_fn)method_setImplementation(m, (IMP)guarded);
  os_log(OS_LOG_DEFAULT, "GG_C2_ARCHIVE ADMISSION");
}
// _dyld_register_func_for_add_image: chemat după ce libobjc a înregistrat clasele imaginii și FĂRĂ blocajul runtime-ului objc
// (objc_addLoadImageFunc ține blocajul ⇒ objc_lookUpClass se blochează recursiv; găsit în proba de pe iMac 22:37).
static void on_image(const struct mach_header *mh, intptr_t slide) { (void)mh; (void)slide; try_install(); }
__attribute__((constructor)) static void gg_init(void) { _dyld_register_func_for_add_image(on_image); }
