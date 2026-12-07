#include "../../source/cache_namespace.c"
#include <stdio.h>
extern int gg_fixture_mark(void);
void gg_test_namespace(void){
    printf("observed at cache ingress main=%d threaded=%d\n",pthread_main_np(),pthread_is_threaded_np());
    load_objc();
    bool both=discover_gpus();
    msg_id=objc.send;
    id actual=make_id(objc.lookup("MTLTargetDeviceArchitecture"),0x10de,0x0fd5);
    printf("observed after real IOKit enumeration + Metal/ObjC architecture object (%d, %d), main=%d threaded=%d\n",both,actual!=NULL,pthread_main_np(),pthread_is_threaded_np());
    int (*native)(void)=dlsym(RTLD_DEFAULT,"MTLShouldEnableNewCompilerScheduler");
    printf("availability %d, preference result %d\n",native!=NULL,gg_select_scheduler(native));
    gg_fixture_mark();
}
