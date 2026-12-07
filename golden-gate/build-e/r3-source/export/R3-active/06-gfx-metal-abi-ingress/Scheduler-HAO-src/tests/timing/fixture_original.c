
#include <stdint.h>
static int state;
int gg_fixture_mark(void){return ++state;}
uint64_t SLXServer(uint64_t a,uint64_t b,uint64_t c,uint64_t d,uint64_t e,uint64_t f,uint64_t g,uint64_t h,
double x0,double x1,double x2,double x3,double x4,double x5,double x6,double x7,double x8,double x9){
 if(state!=1)return 0xdeadULL;
 if(a!=1||b!=2||c!=3||d!=4||e!=5||f!=6||g!=7||h!=8||
 x0!=0.5||x1!=1.5||x2!=2.5||x3!=3.5||x4!=4.5||x5!=5.5||x6!=6.5||x7!=7.5||x8!=8.5||x9!=9.5)return 0xbadULL;
 return 0x1122334455667788ULL;
}
int gg_metal_abi_status(void){return 1;}
int gg_metal_abi_prepare(void){return 1;}
