#include "retry.h"
#include <assert.h>
#include <stdio.h>
int main(void){
 unsigned n=0;
 assert(gg_retry_next(0,&n)==GG_TRY&&n==1);
 assert(gg_retry_next(0,&n)==GG_TRY&&n==2);
 assert(gg_retry_next(0,&n)==GG_EXHAUSTED&&n==2);
 assert(gg_retry_next(1,&n)==GG_READY&&n==2);
 n=0;assert(gg_retry_next(1,&n)==GG_READY&&n==0);
 n=1;assert(gg_retry_next(1,&n)==GG_READY&&n==1);
 puts("GG R4 retry gate 6/6 PASS");return 0;
}
