#ifndef GG_R4R1_SIGNATURE_H
#define GG_R4R1_SIGNATURE_H
#include <stdbool.h>
#include <stddef.h>
#include <string.h>
/* Qualifiers defined by Objective-C's runtime encoding. They do not change a
 * pointer return or the two hidden register arguments on x86_64. */
static inline const char *gg_unqual(const char *p) {
    if (!p) return "";
    while (*p && strchr("rnNoORV", *p)) ++p;
    return p;
}
static inline bool gg_encoding_end(const char *p) {
    if (!p) return false;
    /* Runtime copies normally omit offsets. Accept only optional decimal
     * frame-size/offset suffixes, never a second encoded type. */
    while (*p >= '0' && *p <= '9') ++p;
    return *p == '\0';
}
/* Parse a complete struct pointee, allowing anonymous/opaque/typedef tags
 * and nested records. Names and qualifiers are not calling-convention facts.
 * Do not accept an aggregate by value, ObjC object, block, or function pointer. */
static inline bool gg_data_pointer(const char *type) {
    const char *p=gg_unqual(type);
    if (*p=='*') return gg_encoding_end(p+1); /* char * */
    if (*p!='^') return false;
    p=gg_unqual(p+1);
    if (*p=='v'||*p=='c'||*p=='C') return gg_encoding_end(p+1);
    if (*p!='{') return false;
    char closer[64]; size_t depth=0; bool quoted=false,escaped=false;
    for (;*p;++p) {
        char c=*p;
        if (quoted) {
            if (escaped) escaped=false;
            else if (c=='\\') escaped=true;
            else if (c=='"') quoted=false;
            continue;
        }
        if(c=='"'){quoted=true;continue;}
        if(c=='{'||c=='('||c=='['){
            if(depth==sizeof closer)return false;
            closer[depth++]=c=='{'?'}':c=='('?')':']';
        } else if(c=='}'||c==')'||c==']'){
            if(!depth||closer[--depth]!=c)return false;
            if(!depth)return gg_encoding_end(p+1);
        }
    }
    return false;
}
static inline bool gg_hidden(const char *type, char expected) {
    const char *p=gg_unqual(type);
    return *p==expected && gg_encoding_end(p+1);
}
static inline bool gg_signature_ok(unsigned n,const char *r,const char *a,const char *b){
    return n==2 && gg_data_pointer(r) && gg_hidden(a,'@') && gg_hidden(b,':');
}
#endif
