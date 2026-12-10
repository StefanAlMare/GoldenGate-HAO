#ifndef GG_R4_DIAG_H
#define GG_R4_DIAG_H
#include <stdint.h>
#include <stdio.h>
#include <stdarg.h>
#include <os/log.h>
#include <pthread.h>
#include <stdlib.h>
// Standard v5 crash-info format, see Crashpad's crashreporterclient.proctype.
// This is annotation only, not a crash handler. No signal interception or file writes.
static char gg_diag_buffer[3072];
static pthread_mutex_t gg_diag_lock=PTHREAD_MUTEX_INITIALIZER;
static struct { uint64_t version; const char *message; uint64_t signature,backtrace;
    const char *message2; uint64_t thread,dialog_mode,abort_cause; }
    gg_crash_info __attribute__((used,section("__DATA,__crash_info"))) = {5,gg_diag_buffer,0,0,0,0,0,0};
static size_t gg_diag_used;
static unsigned gg_diag_count;
// GG-METAL-ABI-DIAG-QUIET r1 (S3, GG-ISS-058): the lines go to stderr only when GG_DIAG_STDERR=1 (qualification
// probes set it); __crash_info and os_log are unchanged. Any process that loads Metal kept printing them before.
static int gg_diag_stderr(void){const char *e=getenv("GG_DIAG_STDERR");return e&&e[0]=='1'&&!e[1];}
static void gg_diag(const char *fmt,...) {
    char line[384]; va_list ap;va_start(ap,fmt);vsnprintf(line,sizeof line,fmt,ap);va_end(ap);
    pthread_mutex_lock(&gg_diag_lock);
    if(gg_diag_count<48){
        gg_diag_count++;
        if(gg_diag_used<sizeof gg_diag_buffer-1){
            size_t avail=sizeof gg_diag_buffer-gg_diag_used;
            int n=snprintf(gg_diag_buffer+gg_diag_used,avail,"%s\n",line);
            if(n>0)gg_diag_used+=(size_t)n<avail?(size_t)n:avail-1;
        }
        os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT,"%{public}s",line);
        if(gg_diag_stderr())fprintf(stderr,"%s\n",line);
    }
    pthread_mutex_unlock(&gg_diag_lock);
}
#endif
