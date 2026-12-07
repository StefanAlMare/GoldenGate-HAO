#ifndef GG_R4_RETRY_H
#define GG_R4_RETRY_H
// Caller serializes access; success never consumes another attempt.
enum gg_retry_action { GG_READY, GG_TRY, GG_EXHAUSTED };
static inline enum gg_retry_action gg_retry_next(int ready,unsigned *attempts){
    if(ready==1)return GG_READY;
    if(*attempts>=2)return GG_EXHAUSTED;
    ++*attempts;return GG_TRY;
}
#endif
