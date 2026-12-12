#ifndef GG_ARCHIVE_POLICY_H
#define GG_ARCHIVE_POLICY_H
#include "signature.h"
/* Object and NSError ** are separately classified; no block or aggregate ABI. */
static inline bool gg_archive_objtype(const char *type){
    const char *p=gg_unqual(type);
    if (*p++!='@') return false;
    if (*p=='"') {
        ++p;
        while (*p && *p!='"') { if (*p=='\\' && p[1]) ++p; ++p; }
        if (*p!='"') return false;
        ++p;
    }
    return gg_encoding_end(p);
}
static inline bool gg_archive_errtype(const char *type){
    const char *p=gg_unqual(type);
    return *p=='^' && gg_archive_objtype(p+1);
}
static inline bool gg_archive_resulttype(const char *t,bool load){
    return load ? (gg_hidden(t,'c')||gg_hidden(t,'B')) : gg_archive_objtype(t);
}
static inline bool gg_archive_reject(bool legacy_device,bool getter_admitted,bool has_architecture,bool error_available){
    return legacy_device && getter_admitted && !has_architecture && error_available;
}
#endif
