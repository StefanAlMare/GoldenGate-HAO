// GG-C2-60 · CORE2 · ISS-040 · proba excepțiilor în procese x86_64 native pe Golden (fără HAO). symptomsd/corespotlightd/managedcorespotlightd
// cad în _Unwind_RaiseException la adresa 0 (nu abort): ipoteza = derularea stivei (unwinder) e stricată pentru procesele native.
// Fiecare test rulează într-un proces copil, ca o cădere să nu le oprească pe celelalte. Nu scrie nimic pe disc.
#import <Foundation/Foundation.h>
#include <mach-o/dyld.h>
#include <unwind.h>
#include <sys/wait.h>
#include <stdexcept>
static _Unwind_Reason_Code cnt(struct _Unwind_Context *, void *a){ (*(int*)a)++; return _URC_NO_REASON; }
__attribute__((noinline)) static void deep(int n){ if(n) deep(n-1); else throw std::runtime_error("gg"); }
static int t(int k){ @autoreleasepool {
  switch(k){
  case 1: { int n=0; _Unwind_Backtrace(cnt,&n); printf("cadre=%d ", n); return n>2?0:1; }
  case 2: try { deep(5); } catch(const std::exception &e){ return strcmp(e.what(),"gg"); } return 1;
  case 3: @try { @throw [NSException exceptionWithName:@"GG" reason:@"r" userInfo:nil]; } @catch(NSException *e){ return ![e.name isEqualToString:@"GG"]; } return 1;
  case 4: @try { [(id)[NSObject new] performSelector:NSSelectorFromString(@"ggNuExista")]; } @catch(NSException *e){ printf("%s ", e.reason.UTF8String); return 0; } return 1;
  case 5: { __block int ok=1; dispatch_sync(dispatch_get_global_queue(0,0),^{ @try { [@[] objectAtIndex:3]; } @catch(NSException *e){ ok=0; } }); return ok; }
  case 6: [(id)[NSObject new] performSelector:NSSelectorFromString(@"ggNecapturat")]; return 0;  // necapturat: trebuie SIGABRT, nu SIGSEGV
  } return 9; } }
int main(int argc,char**argv){
  printf("GG_EXC imagini GG/HAO încărcate:"); for(uint32_t i=0;i<_dyld_image_count();i++){ const char*n=_dyld_get_image_name(i); if(strstr(n,"hao")||strstr(n,"/gg")||strstr(n,"GG")) printf(" %s",n);} printf("\n");
  const char *nm[]={"","_Unwind_Backtrace","C++ throw/catch (5 cadre)","ObjC @throw/@catch","selector nerecunoscut, capturat","excepție capturată în bloc GCD","selector nerecunoscut NEcapturat (așteptat: SIGABRT)"};
  for(int k=1;k<=6;k++){ fflush(stdout); pid_t p=fork(); if(!p){ int r=t(k); fflush(stdout); _exit(r); }
    int st=0; waitpid(p,&st,0);
    if(WIFEXITED(st)) printf("GG_EXC %d %s: %s\n",k,nm[k],WEXITSTATUS(st)==0?"OK":"EȘUAT (rc)");
    else printf("GG_EXC %d %s: CĂDERE semnal %d%s\n",k,nm[k],WTERMSIG(st), (k==6&&WTERMSIG(st)==SIGABRT)?" (corect)":""); }
  return 0; }
