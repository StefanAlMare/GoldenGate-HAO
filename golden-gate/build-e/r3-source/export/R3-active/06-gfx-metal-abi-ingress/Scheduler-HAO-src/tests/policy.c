#include "../source/scheduler.h"
#include <assert.h>
#include <dlfcn.h>
#include <spawn.h>
#include <crt_externs.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>

static void *done(void *a){return a;}

int main(int argc, char **argv) {
    assert(argc==2);
    void *h=dlopen("/System/Library/Frameworks/Metal.framework/Versions/A/Metal",RTLD_NOW|RTLD_LOCAL);
    assert(h); int (*native)(void)=dlsym(h,"MTLShouldEnableNewCompilerScheduler"); assert(native);
    const char *name="MTL_COMPILER_SCHEDULER_VERSION";
    if(!strcmp(argv[1],"child")){
        assert(getenv(name)==NULL); assert(native()==1);
    } else if(!strcmp(argv[1],"cold")) {
        assert(!getenv(name)); assert(gg_select_scheduler(native)==GG_SCHEDULER_CLASSIC);
        assert(!getenv(name)); assert(native()==0);
        pid_t pid; char *av[]={argv[0],"child",NULL}; int status;
        assert(!posix_spawn(&pid,argv[0],NULL,NULL,av,*_NSGetEnviron())); assert(waitpid(pid,&status,0)==pid);
        assert(WIFEXITED(status)&&WEXITSTATUS(status)==0);
    } else if(!strcmp(argv[1],"late")) {
        assert(!getenv(name)); assert(native()==1); assert(gg_select_scheduler(native)==GG_SCHEDULER_ALREADY_NEW);
        assert(!getenv(name)); assert(native()==1);
    } else if(!strcmp(argv[1],"threaded")) {
        pthread_t thread; assert(!pthread_create(&thread,NULL,done,NULL));assert(!pthread_join(thread,NULL));
        assert(gg_select_scheduler(native)==GG_SCHEDULER_MULTITHREADED);assert(getenv(name)==NULL);
    } else if(!strcmp(argv[1],"missing")) {
        assert(gg_select_scheduler(NULL)==GG_SCHEDULER_UNAVAILABLE); assert(!getenv(name));
    } else {
        const char *value=getenv(name); assert(value&& !strcmp(value,argv[1]));
        assert(gg_select_scheduler(native)==GG_SCHEDULER_PRESET); assert(getenv(name)==value);
    }
    printf("PASS %s\n",argv[1]);
}
