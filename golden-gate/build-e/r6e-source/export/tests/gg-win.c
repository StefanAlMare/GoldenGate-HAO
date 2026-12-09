// gg-win: listează ferestrele de pe ecran ale unui proprietar (nume), fără titluri (nu cere Screen Recording).
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <string.h>
int main(int argc,char**argv){
  const char*want=argc>1?argv[1]:NULL; int n=0;
  CFArrayRef a=CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly,kCGNullWindowID); if(!a){puts("WIN_ERR");return 2;}
  for(CFIndex i=0;i<CFArrayGetCount(a);i++){ CFDictionaryRef d=CFArrayGetValueAtIndex(a,i); char own[256]="";
    CFStringRef o=CFDictionaryGetValue(d,kCGWindowOwnerName); if(o) CFStringGetCString(o,own,sizeof own,kCFStringEncodingUTF8);
    if(want && !strstr(own,want)) continue;
    int pid=0,layer=0; CFNumberGetValue(CFDictionaryGetValue(d,kCGWindowOwnerPID),kCFNumberIntType,&pid);
    CFNumberGetValue(CFDictionaryGetValue(d,kCGWindowLayer),kCFNumberIntType,&layer);
    CGRect r; CGRectMakeWithDictionaryRepresentation(CFDictionaryGetValue(d,kCGWindowBounds),&r);
    printf("WIN owner=%s pid=%d layer=%d w=%.0f h=%.0f\n",own,pid,layer,r.size.width,r.size.height); n++; }
  printf("WIN_N %d\n",n); return 0; }
