#include <stdio.h>
#include <math.h>
#include <string.h>
int main(void){ double s=0; for(int i=1;i<=1000000;i++) s+=1.0/((double)i*i); char b[64]; snprintf(b,sizeof b,"%.6f",sqrt(s*6)); printf("OK_GG c pi=%s\n",b); return strcmp(b,"3.141592")==0?0:1; }
