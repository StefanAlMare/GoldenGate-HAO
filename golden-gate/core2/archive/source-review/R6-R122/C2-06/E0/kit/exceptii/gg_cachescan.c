// GG-C2-61 · CORE2 · ISS-040 · doar citire în memoria proprie. Caută în cache-ul dyld x86_64 mapat valoarea nefixată 0x0020019008070c10
// (pointerul de personality pe care libunwind îl apelează în symptomsd/corespotlightd/managedcorespotlightd, identic și pe MBP91),
// raportează unde se află (imagine, segment, secțiune) și adresele reale ale rutinelor de personality, ca să se vadă ce trebuia să fie.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <setjmp.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <signal.h>
static sigjmp_buf jb; static void onsig(int x){ siglongjmp(jb,1); }
extern const void *_dyld_get_shared_cache_range(size_t *len);
static const char *where(const void *p, char *sec, size_t n){
  for(uint32_t i=0;i<_dyld_image_count();i++){ const struct mach_header_64 *h=(const void*)_dyld_get_image_header(i); intptr_t sl=_dyld_get_image_vmaddr_slide(i);
    const struct load_command *lc=(const void*)(h+1);
    for(uint32_t k=0;k<h->ncmds;k++,lc=(const void*)((const char*)lc+lc->cmdsize)){ if(lc->cmd!=LC_SEGMENT_64) continue; const struct segment_command_64 *sg=(const void*)lc;
      uintptr_t a=sg->vmaddr+sl; if((uintptr_t)p<a||(uintptr_t)p>=a+sg->vmsize) continue;
      const struct section_64 *s=(const void*)(sg+1); snprintf(sec,n,"%s",sg->segname);
      for(uint32_t j=0;j<sg->nsects;j++) if((uintptr_t)p>=s[j].addr+sl && (uintptr_t)p<s[j].addr+sl+s[j].size) snprintf(sec,n,"%s,%s",sg->segname,s[j].sectname);
      return _dyld_get_image_name(i); } }
  return "?"; }

static uint64_t uleb(const uint8_t **p){ uint64_t r=0; int sh=0; uint8_t c; do{ c=*(*p)++; r|=(uint64_t)(c&0x7f)<<sh; sh+=7; }while(c&0x80); return r; }
static int64_t sleb(const uint8_t **p){ int64_t r=0; int sh=0; uint8_t c; do{ c=*(*p)++; r|=(int64_t)(c&0x7f)<<sh; sh+=7; }while(c&0x80); if(sh<64&&(c&0x40)) r|=-((int64_t)1<<sh); return r; }
static uint64_t encp(const uint8_t **p,uint8_t e,int *ind,uint64_t *slotaddr){ const uint8_t *s=*p; int64_t v=0;
  switch(e&0x0f){ case 0x00: v=*(const int64_t*)s; *p+=8; break; case 0x0b: v=*(const int32_t*)s; *p+=4; break; case 0x03: v=*(const uint32_t*)s; *p+=4; break;
    case 0x0c: v=*(const int64_t*)s; *p+=8; break; case 0x04: v=*(const int64_t*)s; *p+=8; break; default: return 0; }
  if((e&0x70)==0x10) v+=(int64_t)(uintptr_t)s; *ind=(e&0x80)!=0; *slotaddr=(uint64_t)v; return (uint64_t)v; }
static int ehscan(const char *nm,const struct mach_header_64 *mh,int show,const uint8_t *b,uint64_t want,int *bad){
  unsigned long sz=0; const uint8_t *eh=getsectiondata((const void*)mh,"__TEXT","__eh_frame",&sz); if(!eh) return 0; const uint8_t *e=eh+sz; int cies=0;
  for(const uint8_t *p=eh;p+4<=e;){ uint64_t len=*(const uint32_t*)p; const uint8_t *q=p+4; if(!len) break; if(len==0xffffffff){ len=*(const uint64_t*)q; q+=8; }
    const uint8_t *next=q+len; uint32_t id=*(const uint32_t*)q; q+=4;
    if(id==0){ uint8_t ver=*q++; const char *aug=(const char*)q; q+=strlen(aug)+1; uleb(&q); sleb(&q); if(ver==1) q++; else uleb(&q);
      if(aug[0]=='z'){ uleb(&q); for(const char *a=aug+1;*a;a++){ if(*a=='P'){ uint8_t en=*q++; int ind=0; uint64_t sa=0; uint64_t v=encp(&q,en,&ind,&sa);
            uint64_t pers=ind?*(const uint64_t*)(uintptr_t)v:v; Dl_info d={0}; dladdr((void*)pers,&d); cies++;
            if(!d.dli_sname || pers==want){ (*bad)++; printf("GG_SCAN   EH %s CIE@0x%lx personality %s slot=0x%llx = 0x%016llx → %s\n",nm,(unsigned long)(p-(const uint8_t*)mh),ind?"indirect":"direct",(unsigned long long)v,(unsigned long long)pers,d.dli_sname?:"NERESOLVAT"); }
            else if(show) printf("GG_SCAN   EH %s CIE personality → %s\n",nm,d.dli_sname); }
          else if(*a=='L'||*a=='R') q++; else break; } } }
    p=next; }
  return cies; }
int main(void){
  setvbuf(stdout,NULL,_IONBF,0); int imgs=0,slots=0,badn=0; signal(SIGSEGV,onsig); signal(SIGBUS,onsig); int skipped=0;
  size_t len=0; const uint8_t *b=_dyld_get_shared_cache_range(&len); printf("GG_SCAN cache=%p len=%zu MB (baza nominală 0x7ff800000000)\n",b,len>>20); if(!b) return 1;
  const char *names[]={"__objc_personality_v0","__gxx_personality_v0","__gcc_personality_v0","__swift_personality_v0"};
  for(int i=0;i<4;i++){ void *f=dlsym(RTLD_DEFAULT,names[i]); Dl_info d={0}; if(f) dladdr(f,&d); printf("GG_SCAN %s=%p (%s) off_cache=0x%lx\n",names[i],f,d.dli_fname?:"-",f?(unsigned long)((const uint8_t*)f-b):0); }
  const uint64_t want=0x0020019008070c10ull; int hits=0;
  dlopen("/System/Library/PrivateFrameworks/Symptoms.framework/Versions/A/Frameworks/SymptomEvaluator.framework/Versions/A/SymptomEvaluator",RTLD_LAZY);
  dlopen("/System/Library/PrivateFrameworks/SpotlightDaemon.framework/Versions/A/SpotlightDaemon",RTLD_LAZY);
  for(uint32_t i=0;i<_dyld_image_count();i++){ const struct mach_header_64 *h=(const void*)_dyld_get_image_header(i); intptr_t sl=_dyld_get_image_vmaddr_slide(i);
    const struct load_command *lc=(const void*)(h+1);
    for(uint32_t k=0;k<h->ncmds;k++,lc=(const void*)((const char*)lc+lc->cmdsize)){ if(lc->cmd!=LC_SEGMENT_64) continue; const struct segment_command_64 *sg=(const void*)lc;
      if(!strncmp(sg->segname,"__TEXT",6)||!strcmp(sg->segname,"__LINKEDIT")||!sg->vmsize) continue;
      if(!(sg->initprot&1)) continue; const uint64_t *p=(const void*)(sg->vmaddr+sl); size_t n=sg->vmsize/8;
      volatile size_t q=0; if(sigsetjmp(jb,1)){ skipped++; continue; }
      for(q=0;q<n;q++) if(p[q]==want && hits<40){ char s[64]="?"; where(&p[q],s,sizeof s); printf("GG_SCAN GĂSIT %p %s %s\n",(void*)&p[q],_dyld_get_image_name(i),s); hits++; } } }
  // pointeri de personality din __unwind_info al imaginilor cu cădere: tabela personalities (offseturi spre GOT) și ce conțin
  for(uint32_t i=0;i<_dyld_image_count();i++){ const char *nm=_dyld_get_image_name(i); int show=strstr(nm,"SymptomEvaluator")||strstr(nm,"SpotlightDaemon")||strstr(nm,"libobjc.A");
    unsigned long sz=0; const uint8_t *ui=getsectiondata((const void*)_dyld_get_image_header(i),"__TEXT","__unwind_info",&sz); if(!ui) continue;
    const uint32_t *hd=(const void*)ui; uint32_t pOff=hd[3], pCnt=hd[4]; if(show) printf("GG_SCAN %s unwind_info v%u personalities=%u\n",nm,hd[0],pCnt); imgs++;
    for(uint32_t j=0;j<pCnt && j<8;j++){ uint32_t rel=((const uint32_t*)(ui+pOff))[j]; const uint8_t *mh=(const void*)_dyld_get_image_header(i);
      const uint64_t *slot=(const void*)(mh+rel); char s[64]="?"; where(slot,s,sizeof s); Dl_info d={0}; dladdr((void*)*slot,&d);
      if(!d.dli_sname && (*slot>>47)){ uint64_t cand=0x7ff800000000ull+(*slot&0xFFFFFFFFFull)+((uint64_t)b-0x7ff800000000ull+((uint64_t)b&0)); Dl_info d2={0};
        // b = baza reală a cache-ului; slide = b - baza nominală (prima mapare); varianta 1: fără slide, varianta 2: cu slide
        dladdr((void*)(0x7ff800000000ull+(*slot&0xFFFFFFFFFull)),&d2); printf("GG_SCAN   candidat fără slide 0x%llx → %s\n",0x7ff800000000ull+(*slot&0xFFFFFFFFFull),d2.dli_sname?:"-");
        Dl_info d3={0}; dladdr((void*)cand,&d3); printf("GG_SCAN   candidat cu baza cache 0x%llx → %s\n",(unsigned long long)cand,d3.dli_sname?:"-"); }
      slots++; if(*slot==want) hits++; int bad=!d.dli_sname; if(bad) badn++;
      if(show||bad) printf("GG_SCAN   %s personality[%u] slot=%p off_cache=0x%lx = 0x%016llx → %s\n",show?"":nm,j,(void*)slot,(unsigned long)((const uint8_t*)slot-b),(unsigned long long)*slot,d.dli_sname?:"NERESOLVAT"); } }
  printf("GG_SCAN imagini=%d sloturi=%d NERESOLVATE=%d\n",imgs,slots,badn);
  { int cies=0, ebad=0; for(uint32_t i=0;i<_dyld_image_count();i++){ const char *nm=_dyld_get_image_name(i); cies+=ehscan(nm,(const void*)_dyld_get_image_header(i),0,b,want,&ebad); }
    printf("GG_SCAN eh_frame: CIE cu personality=%d, greșite=%d\n",cies,ebad); }
  printf("GG_SCAN potriviri=%d segmente sărite=%d\n",hits,skipped); return 0; }
