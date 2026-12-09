#ifndef GG_ABI_CONVERT_H
#define GG_ABI_CONVERT_H
#include "profile.h"
#include <stdbool.h>
#include <string.h>
static inline uint64_t gg_get64(const void *p){uint64_t x;memcpy(&x,p,8);return x;}
static inline void gg_put64(void *p,uint64_t x){memcpy(p,&x,8);}
// Exact historical field relocation for the measured profile. All unrelated
// callers retain the native object. No invented selectors or OS spoof.
static inline bool gg_render_convert(void *dst,size_t nd,const void *src,size_t ns){
 if(!dst||!src||nd!=GG_OLD_SIZE||ns!=GG_NEW_SIZE||dst==src)return false;
 const unsigned char *s=src;unsigned char *d=dst;
 memcpy(d,s,GG_PREFIX);
 memcpy(d+GG_PREFIX,s+GG_RESUME,GG_OLD_SIZE-GG_PREFIX);
 uint64_t flags=gg_get64(s+GG_NEW_FLAGS);
 uint64_t legacy=((flags>>4)<<2)|((flags&12)?2u:0u)|((flags&3)?1u:0u);
 gg_put64(d+GG_OLD_FLAGS,legacy);return true;
}
static inline uint64_t gg_bits(uint64_t a,unsigned bit,unsigned width){return (a>>bit)&((UINT64_C(1)<<width)-1);}
#define GG_GET(x,n) gg_bits(x, GG_C_##n##_BIT,GG_C_##n##_WIDTH)
// Color mapping reproduces the observed historical packed descriptor only for
// admitted values. An enabled logic operation / extended write mask is refused,
// not silently dropped or replaced with a fake object.
static inline bool gg_color_convert(void *dst,size_t nd,const void *src,size_t ns,bool blend){
 if(!dst||!src||nd!=8||ns!=GG_COLOR_SIZE||dst==src)return false;
 uint64_t a=gg_get64(src), mask=GG_GET(a,WRITEMASK);
 if(GG_GET(a,LOGICOPENABLED)||mask>15)return false;
 uint64_t v=(blend?1u:0u)|
 (GG_GET(a,RGBBLENDOPERATION)<<1)|(GG_GET(a,ALPHABLENDOPERATION)<<4)|
 (GG_GET(a,SOURCERGBBLENDFACTOR)<<7)|(GG_GET(a,SOURCEALPHABLENDFACTOR)<<12)|
 (GG_GET(a,DESTINATIONRGBBLENDFACTOR)<<17)|(GG_GET(a,DESTINATIONALPHABLENDFACTOR)<<22)|
 (mask<<27)|(GG_GET(a,PIXELFORMAT)<<36);
 gg_put64(dst,v);return true;
}
#endif
