// Golden Gate: independent HAO-owned ABI adapter, private candidate.
// R4: this library remains inert until its HAO ingress calls prepare. No OS spoof.
// Activate only via a verified graphics-demand ingress, before a GPU client.
#include <stddef.h>
#include <stdint.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <mach/machine.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include "convert.h"
#include "diag.h"
#include "signature.h"
#include <stdatomic.h>
#include <inttypes.h>
#define PUB __attribute__((visibility("default")))
static const unsigned char metal_uuid[16]={0x48,0xf1,0x71,0xcd,0xfa,0xce,0x36,0xbc,0xb4,0x93,0x35,0xd0,0x97,0x29,0x95,0x2e};
static const unsigned char intel_uuid[16]={0xd5,0xce,0x00,0x08,0xca,0xe6,0x34,0xe9,0x90,0xe3,0x7f,0x28,0xf9,0x89,0xa2,0xcb};
static const unsigned char nvidia_uuid[16]={0x8e,0xca,0x20,0xa6,0xe8,0xbc,0x35,0x89,0xa3,0x28,0xdc,0x87,0xb4,0x62,0xf4,0xbc};
static const char *metal_path="/System/Library/Frameworks/Metal.framework/Versions/A/Metal";
static const char *intel_path="/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver";
static const char *nvidia_path="/System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver";
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
static IMP render_orig,color_orig;static ptrdiff_t render_off,color_off;static int ready;static char render_key,color_key;
static void report(const char *s){gg_diag("GG_E_R4_ABI %s",s);}
static bool uuid_at(const struct mach_header_64 *h,const unsigned char *want){
 if(!h||h->magic!=MH_MAGIC_64||h->cputype!=CPU_TYPE_X86_64||h->ncmds>4096||h->sizeofcmds>1048576)return false;
 const unsigned char *p=(const void *)(h+1),*end=p+h->sizeofcmds;
 for(uint32_t i=0;i<h->ncmds;i++){if((size_t)(end-p)<8)return false;const struct load_command *lc=(const void*)p;if(lc->cmdsize<8||lc->cmdsize>(size_t)(end-p))return false;if(lc->cmd==LC_UUID&&lc->cmdsize>=sizeof(struct uuid_command))return !memcmp(((const struct uuid_command*)lc)->uuid,want,16);p+=lc->cmdsize;}return false;
}
static const char *basename_of(const char *s){const char *q=s?strrchr(s,'/'):NULL;return q?q+1:(s?s:"");}
static bool owner(const void *p,const char *path,const unsigned char *uuid){
 Dl_info d={0};return p&&dladdr(p,&d)&&d.dli_fname&&!strcmp(basename_of(d.dli_fname),basename_of(path))&&uuid_at(d.dli_fbase,uuid);
}
static void caller_report(const char *stage,const void *ra){
 Dl_info d={0};if(dladdr(ra,&d)&&d.dli_fname&&d.dli_fbase)
  gg_diag("GG_E_R4_ABI %s caller=%s offset=0x%" PRIxPTR,stage,basename_of(d.dli_fname),(uintptr_t)ra-(uintptr_t)d.dli_fbase);
 else gg_diag("GG_E_R4_ABI %s caller=unknown",stage);
}
static bool legacy(const void *p){return owner(p,intel_path,intel_uuid)||owner(p,nvidia_path,nvidia_uuid);}
#include "archive_guard.h"
#include "gl_tsd_pin.h"
#include "kepler_native_admit.h"   /* GG-KEPLER-NATIVE-ADMIT r1 (R6C) */
#include "air_amplification.h"   /* GG-LEGACY-METAL-AIR-AMPLIFICATION r1 (S4, GG-ISS-060); armed by the compiler guard */
#include "compiler_guard.h"       /* GG-METAL-COMPILER-GUARD r1 (S3, GG-ISS-052) */
static bool pointer_method(Method m,const char *tag){
 if(!m){gg_diag("GG_E_R4_ABI R4R1 METHOD_MISSING tag=%s",tag);return false;}
 unsigned n=method_getNumberOfArguments(m);
 char *r=method_copyReturnType(m),*a=method_copyArgumentType(m,0),*b=method_copyArgumentType(m,1);
 bool ok=gg_signature_ok(n,r,a,b);
 gg_diag("GG_E_R4_ABI R4R1 METHOD_%s tag=%s argc=%u return=%.120s self=%.24s cmd=%.24s",ok?"ABI_OK":"ABI_REFUSED",tag,n,r?r:"(null)",a?a:"(null)",b?b:"(null)");
 free(r);free(a);free(b);return ok;
}
static bool actual_layout(const char *cls,const char *encoding,const char *tag,size_t size,Method *m,ptrdiff_t *offset){
 Class c=objc_lookUpClass(cls);if(!c){gg_diag("GG_E_R4_ABI PROFILE_WAIT class=%s",cls);return false;}
 Ivar v=class_getInstanceVariable(c,"_private");
 if(!v||!ivar_getTypeEncoding(v)){gg_diag("GG_E_R4_ABI PROFILE_REFUSED no ivar class=%s",cls);return false;}
 if(strcmp(ivar_getTypeEncoding(v),encoding)){gg_diag("GG_E_R4_ABI PROFILE_REFUSED encoding class=%s",cls);return false;}
 ptrdiff_t o=ivar_getOffset(v);size_t instance=class_getInstanceSize(c);
 if(o<0||(size_t)o>instance||instance-(size_t)o!=size){gg_diag("GG_E_R4_ABI PROFILE_REFUSED size class=%s offset=%td size=%zu expected=%zu",cls,o,instance,size);return false;}
 Method mm=class_getInstanceMethod(c,sel_registerName("_descriptorPrivate"));
 if(!pointer_method(mm,tag)){gg_diag("GG_E_R4_ABI PROFILE_REFUSED method encoding class=%s",cls);return false;}
 if(!owner((void*)method_getImplementation(mm),metal_path,metal_uuid)){caller_report("PROFILE_REFUSED IMP owner",(void*)method_getImplementation(mm));return false;}
 unsigned n=0;Method *list=class_copyMethodList(c,&n);bool own=false;for(unsigned i=0;i<n;i++)if(list[i]==mm)own=true;free(list);
 if(!own){gg_diag("GG_E_R4_ABI PROFILE_REFUSED inherited class=%s",cls);return false;}
 *m=mm;*offset=o;gg_diag("GG_E_R4_ABI PROFILE_OK class=%s offset=%td size=%zu",cls,o,size);return true;
}
static void *storage(id obj,const void *key,size_t size){
 id d=objc_getAssociatedObject(obj,key);
 if(!d){
  Class cls=objc_lookUpClass("NSMutableData");if(!cls)return NULL;
  id a=((id(*)(id,SEL))objc_msgSend)((id)cls,sel_registerName("alloc"));if(!a)return NULL;
  d=((id(*)(id,SEL,size_t))objc_msgSend)(a,sel_registerName("initWithLength:"),size);if(!d)return NULL;
  objc_setAssociatedObject(obj,key,d,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
  ((void(*)(id,SEL))objc_msgSend)(d,sel_registerName("release"));
  d=objc_getAssociatedObject(obj,key);
 }
 if(!d||((size_t(*)(id,SEL))objc_msgSend)(d,sel_registerName("length"))!=size)return NULL;
 return ((void *(*)(id,SEL))objc_msgSend)(d,sel_registerName("mutableBytes"));
}
static _Atomic unsigned other_render,legacy_render,other_color,legacy_color;
static void *render_hook(id self,SEL cmd){
 const void *ra=__builtin_return_address(0);
 void *p=((void *(*)(id,SEL))render_orig)(self,cmd);
 if(!legacy(ra)){if(atomic_fetch_add(&other_render,1)<3)caller_report("RENDER_NATIVE_UNCHANGED",ra);return p;}
 unsigned n=atomic_fetch_add(&legacy_render,1);if(n<8)caller_report("RENDER_LEGACY_ENTER",ra);
 if(!p||p!=(unsigned char*)self+render_off){report("REFUSED unexpected render private pointer");return p;}
 // Verify the live object that the old driver will read; never invent layouts.
 // Do not dereference a raw pointer as an ObjC object. Obtain the actual getter result first.
 SEL vdsel=sel_registerName("vertexDescriptor");Method vdmethod=class_getInstanceMethod(object_getClass(self),vdsel);
 char *type=vdmethod?method_copyReturnType(vdmethod):NULL;
 bool good=vdmethod&&method_getNumberOfArguments(vdmethod)==2&&type&&gg_unqual(type)[0]=='@'&&owner((void*)method_getImplementation(vdmethod),metal_path,metal_uuid);free(type);
 if(!good){report("REFUSED vertexDescriptor getter contract");return p;}
 id vd=((id(*)(id,SEL))objc_msgSend)(self,vdsel);
 uintptr_t actual=(uintptr_t)gg_get64((const unsigned char*)p+GG_NEW_VERTEX_DESCRIPTOR);
 if(actual!=(uintptr_t)vd){report("REFUSED actual vertexDescriptor does not match native field");return p;}
 if(vd&&!class_getInstanceMethod(object_getClass(vd),sel_registerName("layouts"))){report("REFUSED native vertexDescriptor lacks layouts");return p;}
 pthread_mutex_lock(&lock);
 if(!ready){pthread_mutex_unlock(&lock);report("REFUSED incomplete adapter activation");return p;}
 void *out=storage(self,&render_key,GG_OLD_SIZE);bool ok=out&&gg_render_convert(out,GG_OLD_SIZE,p,GG_NEW_SIZE)&&gg_get64((unsigned char*)out+GG_OLD_VERTEX_DESCRIPTOR)==actual;
 pthread_mutex_unlock(&lock);
 if(!ok){report("REFUSED render conversion or receiver validation");return p;}
 if(n<8)gg_diag("GG_E_R4_ABI RENDER_CONVERTED receiver=%s native=0x110 legacy=0x100",vd?class_getName(object_getClass(vd)):"nil");
 return out;
}
static void *color_hook(id self,SEL cmd){const void *ra=__builtin_return_address(0);void *p=((void *(*)(id,SEL))color_orig)(self,cmd);if(!legacy(ra)){if(atomic_fetch_add(&other_color,1)<2)caller_report("COLOR_NATIVE_UNCHANGED",ra);return p;}unsigned n=atomic_fetch_add(&legacy_color,1);if(n<4)caller_report("COLOR_LEGACY_ENTER",ra);if(!p||p!=(unsigned char*)self+color_off){report("REFUSED unexpected color private pointer");return p;}
 bool b=((BOOL(*)(id,SEL))objc_msgSend)(self,sel_registerName("isBlendingEnabled"))!=0;
 uint64_t converted=0;if(!gg_color_convert(&converted,8,p,GG_COLOR_SIZE,b)){report("REFUSED unsupported color field value");return p;}
 pthread_mutex_lock(&lock);void *out=ready?storage(self,&color_key,8):NULL;if(out)memcpy(out,&converted,8);pthread_mutex_unlock(&lock);if(out&&n<4)report("COLOR_CONVERTED");return out?out:p;
}
PUB int gg_metal_abi_status(void){pthread_mutex_lock(&lock);int r=ready;pthread_mutex_unlock(&lock);return r;}
PUB int gg_metal_abi_prepare(void){
 gg_glpin_install(); /* GG-LEGACY-GL-TSD-PIN r1: independent of the ABI admission below */
 pthread_mutex_lock(&lock);if(ready){pthread_mutex_unlock(&lock);return 1;}
 Method a=NULL,b=NULL;ptrdiff_t ao=0,bo=0;bool render_ok=actual_layout("MTLRenderPipelineDescriptorInternal",GG_RENDER_ENCODING,"MTLRenderPipelineDescriptorPrivate",GG_NEW_SIZE,&a,&ao);
 bool color_ok=actual_layout("MTLRenderPipelineColorAttachmentDescriptorInternal",GG_COLOR_ENCODING,"MTLRenderPipelineAttachmentDescriptorPrivate",GG_COLOR_SIZE,&b,&bo);
 bool ok=render_ok&&color_ok;
 if(ok){Class c=objc_lookUpClass("MTLRenderPipelineColorAttachmentDescriptorInternal");Method m=class_getInstanceMethod(c,sel_registerName("isBlendingEnabled"));char *t=m?method_copyReturnType(m):NULL;ok=m&&method_getNumberOfArguments(m)==2&&(gg_hidden(t,'c')||gg_hidden(t,'B'))&&owner((void*)method_getImplementation(m),metal_path,metal_uuid);if(!ok)gg_diag("GG_E_R4_ABI R4R1 BLEND_GETTER_REFUSED return=%.100s argc=%u",t?t:"(null)",m?method_getNumberOfArguments(m):0);free(t);}
 if(!ok){pthread_mutex_unlock(&lock);gg_diag("GG_E_R4_ABI REFUSED pair admission render=%d color=%d",(int)render_ok,(int)color_ok);return 0;}
 render_orig=method_getImplementation(a);color_orig=method_getImplementation(b);render_off=ao;color_off=bo;
 IMP olda=method_setImplementation(a,(IMP)render_hook);if(olda!=render_orig){method_setImplementation(a,olda);pthread_mutex_unlock(&lock);report("REFUSED concurrent render hook");return 0;}
 IMP oldb=method_setImplementation(b,(IMP)color_hook);if(oldb!=color_orig){method_setImplementation(b,oldb);method_setImplementation(a,render_orig);pthread_mutex_unlock(&lock);report("REFUSED concurrent color hook");return 0;}
 (void)gg_archive_install();
 ready=1;pthread_mutex_unlock(&lock);report("PREPARED exact descriptor ABI; legacy callers only");return 1;
}
