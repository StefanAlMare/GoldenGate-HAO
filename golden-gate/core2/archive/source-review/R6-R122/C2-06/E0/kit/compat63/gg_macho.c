// gg_macho addload IN OUT DYLIB | setid IN OUT NAME | uuid IN · CORE2 GG-C2-63 · port C al hao-patcher golden-gate-corespotlight-compat/src/add_load_dylib.py (aceeași logică):
// copiază un Mach-O (thin sau universal) și adaugă un LC_LOAD_DYLIB pentru DYLIB în slice-ul x86_64, în padding-ul zero de după comenzi.
// Refuză dacă padding-ul e prea mic sau nenul, sau dacă DYLIB e deja referit. Semnătura se refacă de apelant.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <libkern/OSByteOrder.h>
static uint8_t *d; static size_t n;
static uint32_t le(size_t o){ return OSReadLittleInt32(d,o); } static uint32_t be(size_t o){ return OSReadBigInt32(d,o); }
static int die(const char *m){ fprintf(stderr,"gg_addload: %s\n",m); return 1; }
static int load(const char *fn){ FILE *f=fopen(fn,"rb"); if(!f) return 0; fseek(f,0,SEEK_END); n=ftell(f); rewind(f); d=malloc(n); int ok=fread(d,1,n,f)==n; fclose(f); return ok; }
static int x64(size_t *b){ if(be(0)==0xcafebabe){ for(uint32_t i=0;i<be(4);i++){ size_t o=be(8+20*i+8); if(le(o)==0xfeedfacf&&le(o+4)==0x1000007){ *b=o; return 1; } } return 0; }
  if(le(0)==0xfeedfacf&&le(4)==0x1000007){ *b=0; return 1; } return 0; }
static int setid(char **v){ size_t b; if(!load(v[2])||!x64(&b)) return die("IN nu e Mach-O x86_64"); if(be(0)==0xcafebabe) return die("setid doar pe thin");
  uint32_t nc=le(b+16), sc=le(b+20); size_t at=b+32, idat=0; uint64_t first=0; int hf=0;
  for(uint32_t i=0;i<nc;i++){ uint32_t cmd=le(at), cs=le(at+4); if(cmd==0xd) idat=at;
    if(cmd==0x19){ uint32_t nsec=le(at+64); for(uint32_t k=0;k<nsec;k++){ uint32_t off=le(at+72+80*k+48); if(off&&(!hf||off<first)){ first=off; hf=1; } } } at+=cs; }
  if(!idat) return die("fără LC_ID_DYLIB"); size_t end=b+32+sc, ocs=le(idat+4), pl=strlen(v[4])+1, ncs=(24+pl+7)&~(size_t)7;
  if(ncs<ocs) ncs=ocs; size_t grow=ncs-ocs; if(!hf||32+sc+grow>first) return die("padding prea mic");
  for(size_t i=0;i<grow;i++) if(d[end+i]) return die("padding nenul");
  memmove(d+idat+ncs,d+idat+ocs,end-(idat+ocs)); memset(d+idat+24,0,ncs-24); memcpy(d+idat+24,v[4],pl); OSWriteLittleInt32(d,idat+4,(uint32_t)ncs);
  OSWriteLittleInt32(d,b+20,(uint32_t)(sc+grow)); printf("LC_ID_DYLIB → %s (cmdsize %zu→%zu, comenzile următoare mutate cu %zu)\n",v[4],ocs,ncs,grow);
  FILE *f=fopen(v[3],"wb"); if(!f||fwrite(d,1,n,f)!=n) return die("scriere OUT"); fclose(f); return 0; }
static int uuid(char **v){ size_t b; if(!load(v[2])||!x64(&b)) return die("IN nu e Mach-O x86_64"); size_t at=b+32;
  for(uint32_t i=0;i<le(b+16);i++){ if(le(at)==0x1b){ for(int k=0;k<16;k++) printf("%02x",d[at+8+k]); printf("\n"); return 0; } at+=le(at+4); } return die("fără LC_UUID"); }
int main(int c,char **v){ if(c==3&&!strcmp(v[1],"uuid")) return uuid(v); if(c==5&&!strcmp(v[1],"setid")) return setid(v);
  if(c!=5||strcmp(v[1],"addload")) return die("uz: addload IN OUT DYLIB | setid IN OUT NAME | uuid IN"); v++;
  if(!load(v[1])) return die("nu pot citi IN"); FILE *f;
  size_t st[16]; int ns=0;
  if(be(0)==0xcafebabe){ ns=be(4); if(ns>16) return die("prea multe slice-uri"); for(int i=0;i<ns;i++) st[i]=be(8+20*i+8); }
  else if(le(0)==0xfeedfacf){ st[0]=0; ns=1; } else return die("nu e Mach-O");
  const char *p=v[3]; size_t pl=strlen(p)+1, sz=(24+pl+7)&~(size_t)7; int done=0;
  for(int s=0;s<ns;s++){ size_t b=st[s]; if(le(b)!=0xfeedfacf||le(b+4)!=0x1000007) continue;
    uint32_t nc=le(b+16), sc=le(b+20); size_t at=b+32; uint64_t first=0; int hf=0;
    for(uint32_t i=0;i<nc;i++){ uint32_t cmd=le(at), cs=le(at+4);
      if(cmd==0x19){ uint32_t nsec=le(at+64); for(uint32_t k=0;k<nsec;k++){ uint32_t off=le(at+72+80*k+48); if(off&&(!hf||off<first)){ first=off; hf=1; } } }
      if(cmd==0xc||cmd==0x80000018||cmd==0x8000001f||cmd==0x80000023||cmd==0xd){ if(!strcmp((char*)d+at+le(at+8),p)) return die("DYLIB e deja referit"); }
      at+=cs; }
    size_t end=b+32+sc; if(at!=end) return die("parcurgere comenzi nepotrivită");
    if(!hf||32+sc+sz>first) return die("padding prea mic");
    for(size_t i=0;i<sz;i++) if(d[end+i]) return die("padding nenul");
    OSWriteLittleInt32(d,end,0xc); OSWriteLittleInt32(d,end+4,(uint32_t)sz); OSWriteLittleInt32(d,end+8,24); OSWriteLittleInt32(d,end+12,2);
    OSWriteLittleInt32(d,end+16,0x10000); OSWriteLittleInt32(d,end+20,0x10000); memcpy(d+end+24,p,pl);
    OSWriteLittleInt32(d,b+16,nc+1); OSWriteLittleInt32(d,b+20,(uint32_t)(sc+sz)); done++;
    printf("slice x86_64 la 0x%zx: + LC_LOAD_DYLIB %s (cmdsize %zu); padding rămas %llu\n",b,p,sz,(unsigned long long)(first-32-sc-sz)); }
  if(done!=1) return die("aștept exact un slice x86_64");
  f=fopen(v[2],"wb"); if(!f||fwrite(d,1,n,f)!=n) return die("scriere OUT"); fclose(f); return 0; }
