// gg_jscavx · CORE2 · ISS-039 · reparația structurală a JIT-ului JavaScriptCore pe Penryn (fără AVX), în cache-ul dyld x86_64 al Cryptex-ului R6E.
// Cauza (WebKit MacroAssemblerX86_64::collectCPUFeatures): pe Darwin, s_avxCheckState = Set necondiționat, deci JIT-ul emite VEX (vmovq)
// și cade cu SIGILL pe Q9300. Reparația pune exact ramura non-Darwin din același fișier: AVX = CPUID.1:ECX[28] (adevărul hardware, nimic
// falsificat). Același număr de octeți, aceleași adrese de stocare; AVX2/BMI1/LZCNT/SSE*/POPCNT neschimbate. Cu AVX Clear, JSC oprește singur
// Wasm SIMD (Options.cpp). Se aplică în JSC macOS și în JSC iOSSupport. Hash-ul paginii din semnătura subcache-ului se actualizează.
// uz: gg_jscavx check|apply|revert DIR_DYLD   (check: 0=original, 10=reparat, altceva=necunoscut)
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <CommonCrypto/CommonDigest.h>
#include <libkern/OSByteOrder.h>
typedef struct { const char *file; uint64_t off; const char *name; size_t n; const uint8_t *old, *neu; } P;
static const P ps[]={
  {"dyld_shared_cache_x86_64.01",0x347f636,"JavaScriptCore macOS",95,(const uint8_t[]){0x31,0xc0,0x89,0xca,0x83,0xe2,0x01,0xff,0xc2,0x89,0x15,0x3b,0x3b,0x24,0x41,0x0f,0xba,0xe1,0x09,0xba,0x00,0x00,0x00,0x00,0x83,0xd2,0x01,0x89,0x15,0x2d,0x3b,0x24,0x41,0x0f,0xba,0xe1,0x13,0xba,0x00,0x00,0x00,0x00,0x83,0xd2,0x01,0x0f,0xba,0xe1,0x14,0xbe,0x00,0x00,0x00,0x00,0x83,0xd6,0x01,0x89,0x15,0x13,0x3b,0x24,0x41,0x0f,0xba,0xe1,0x17,0x83,0xd0,0x01,0x89,0x35,0x0a,0x3b,0x24,0x41,0x89,0x05,0x18,0x3b,0x24,0x41,0x41,0xbf,0x02,0x00,0x00,0x00,0x44,0x89,0x3d,0xfb,0x3a,0x24,0x41},(const uint8_t[]){0x31,0xc0,0x89,0xca,0x83,0xe2,0x01,0xff,0xc2,0x89,0x15,0x3b,0x3b,0x24,0x41,0x31,0xd2,0x0f,0xba,0xe1,0x09,0x83,0xd2,0x01,0x89,0x15,0x30,0x3b,0x24,0x41,0x31,0xd2,0x0f,0xba,0xe1,0x13,0x83,0xd2,0x01,0x89,0x15,0x25,0x3b,0x24,0x41,0x31,0xd2,0x0f,0xba,0xe1,0x14,0x83,0xd2,0x01,0x89,0x15,0x1a,0x3b,0x24,0x41,0x0f,0xba,0xe1,0x17,0x83,0xd0,0x01,0x89,0x05,0x21,0x3b,0x24,0x41,0x31,0xd2,0x0f,0xba,0xe1,0x1c,0x83,0xd2,0x01,0x89,0x15,0x02,0x3b,0x24,0x41,0x41,0xbf,0x02,0x00,0x00,0x00,0x90}},
  {"dyld_shared_cache_x86_64.03",0x20ac6c81,"JavaScriptCore iOSSupport",33,(const uint8_t[]){0x81,0xe1,0x00,0x00,0x80,0x00,0x83,0xf9,0x01,0xb8,0x02,0x00,0x00,0x00,0x83,0xd8,0x00,0x89,0x05,0xc8,0x95,0x11,0x24,0xc7,0x05,0xae,0x95,0x11,0x24,0x02,0x00,0x00,0x00},(const uint8_t[]){0x31,0xc0,0x0f,0xba,0xe1,0x17,0x83,0xd0,0x01,0x89,0x05,0xd0,0x95,0x11,0x24,0x31,0xc0,0x0f,0xba,0xe1,0x1c,0x83,0xd0,0x01,0x89,0x05,0xb1,0x95,0x11,0x24,0x90,0x90,0x90}},
};
static int st(FILE *f,const P *p){ uint8_t b[256]; if(fseeko(f,p->off,SEEK_SET)||fread(b,1,p->n,f)!=p->n) return -1; return !memcmp(b,p->old,p->n)?0:!memcmp(b,p->neu,p->n)?1:-1; }
static int cs(FILE *f,uint64_t off,size_t n,int fix){ uint8_t h[0x200]; fseeko(f,0,SEEK_SET); if(fread(h,1,0x200,f)!=0x200||memcmp(h,"dyld_v1",7)) return -1;
  uint64_t cso,css; memcpy(&cso,h+0x28,8); memcpy(&css,h+0x30,8); uint8_t sb[12]; fseeko(f,cso,SEEK_SET); if(fread(sb,1,12,f)!=12) return -1;
  if(OSReadBigInt32(sb,0)!=0xfade0cc0) return -1; uint32_t cnt=OSReadBigInt32(sb,8), bad=0;
  for(uint32_t i=0;i<cnt;i++){ uint8_t ix[8]; fseeko(f,cso+12+8*i,SEEK_SET); fread(ix,1,8,f); uint32_t o=OSReadBigInt32(ix,4); uint8_t cd[44]; fseeko(f,cso+o,SEEK_SET); fread(cd,1,44,f);
    if(OSReadBigInt32(cd,0)!=0xfade0c02) continue; uint32_t hoff=OSReadBigInt32(cd,16), ncode=OSReadBigInt32(cd,28); uint8_t hs=cd[36], ht=cd[37], ps2=cd[39];
    if(ht!=2||hs!=32) return -2; uint64_t pg=1ull<<ps2;
    for(uint64_t p=off/pg;p<=(off+n-1)/pg;p++){ if(p>=ncode) return -1; static uint8_t page[65536]; fseeko(f,p*pg,SEEK_SET); size_t r=fread(page,1,pg,f); uint8_t d[32]; CC_SHA256(page,(CC_LONG)r,d);
      uint8_t cur[32]; uint64_t so=cso+o+hoff+p*32; fseeko(f,so,SEEK_SET); fread(cur,1,32,f);
      if(memcmp(cur,d,32)){ if(fix){ fseeko(f,so,SEEK_SET); fwrite(d,1,32,f); printf("   hash pagină %llu actualizat\n",p); } else bad++; } } }
  return bad?1:0; }
int main(int c,char **v){ if(c!=3) { fprintf(stderr,"uz: gg_jscavx check|apply|revert DIR_DYLD\n"); return 2; }
  int mode=!strcmp(v[1],"apply")?1:!strcmp(v[1],"revert")?2:!strcmp(v[1],"check")?0:-1; if(mode<0) return 2;
  int s[8], all0=1, all1=1, np=sizeof ps/sizeof *ps; FILE *f[8];
  for(int i=0;i<np;i++){ char p[1024]; snprintf(p,sizeof p,"%s/%s",v[2],ps[i].file); f[i]=fopen(p,mode?"r+b":"rb"); if(!f[i]){ printf("lipsește %s\n",p); return 3; }
    s[i]=st(f[i],&ps[i]); printf("%s (%s @0x%llx): %s\n",ps[i].name,ps[i].file,ps[i].off,s[i]==0?"original":s[i]==1?"reparat":"NECUNOSCUT"); all0&=s[i]==0; all1&=s[i]==1; }
  if(!all0&&!all1){ printf("stare amestecată/necunoscută: nu scriu\n"); return 4; }
  if(mode==0){ for(int i=0;i<np;i++) if(cs(f[i],ps[i].off,ps[i].n,0)){ printf("semnătura %s nu corespunde paginii\n",ps[i].file); return 5; } printf("semnături OK\n"); return all1?10:0; }
  if((mode==1&&all1)||(mode==2&&all0)){ printf("deja în starea cerută\n"); return 0; }
  for(int i=0;i<np;i++){ if(cs(f[i],ps[i].off,ps[i].n,0)){ printf("semnătura %s nu corespunde înainte de scriere: nu scriu\n",ps[i].file); return 5; } }
  for(int i=0;i<np;i++){ fseeko(f[i],ps[i].off,SEEK_SET); if(fwrite(mode==1?ps[i].neu:ps[i].old,1,ps[i].n,f[i])!=ps[i].n) return 6; fflush(f[i]); if(cs(f[i],ps[i].off,ps[i].n,1)<0) return 7; fflush(f[i]);
    if(st(f[i],&ps[i])!=(mode==1)||cs(f[i],ps[i].off,ps[i].n,0)) { printf("citire înapoi %s eșuată\n",ps[i].name); return 8; } printf("%s: %s ✓\n",ps[i].name,mode==1?"reparat":"original"); fclose(f[i]); }
  return 0; }
