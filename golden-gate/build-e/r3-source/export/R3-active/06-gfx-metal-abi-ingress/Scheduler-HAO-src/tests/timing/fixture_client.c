
#include <stdint.h>
#include <stdio.h>
extern int gg_fixture_carrier(void);
extern uint64_t SLXServer(uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,
double,double,double,double,double,double,double,double,double,double);
int main(void){
 if(gg_fixture_carrier()!=71)return 2;
 uint64_t r=SLXServer(1,2,3,4,5,6,7,8,0.5,1.5,2.5,3.5,4.5,5.5,6.5,7.5,8.5,9.5);
 printf("GG FIXTURE RESULT %llx\n",(unsigned long long)r);
 return r==0x1122334455667788ULL?0:77;
}
