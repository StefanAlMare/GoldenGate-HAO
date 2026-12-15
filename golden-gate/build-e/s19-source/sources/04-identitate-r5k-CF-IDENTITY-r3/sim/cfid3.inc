static atomic_bool cf_done;
static void cf_identity(void)
{
    const char *g = guest();
    if (!g || g[0] != '/' || atomic_load(&cf_done)) return;
    void *c = dlopen("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation", RTLD_LAZY | RTLD_LOCAL | RTLD_NOLOAD);
    if (!c) return;
    if (atomic_exchange(&cf_done, true)) { dlclose(c); return; }
    const char **(*process_path)(void) = (const char **(*)(void))dlsym(c, "_CFGetProcessPath");
    const char **(*progname)(void) = (const char **(*)(void))dlsym(c, "_CFGetProgname");
    const char **pp = process_path ? process_path() : NULL, **pn = progname ? progname() : NULL;
    char *s = pp && pn ? strdup(g) : NULL;   /* process lifetime, as CoreFoundation's own copy */
    if (s) {
        *pp = s;
        *pn = strrchr(s, '/') + 1;
    }
    dlclose(c);
}
__attribute__((visibility("hidden"))) void hao_identity_cf_late(void)
{
    if (!atomic_load_explicit(&cf_done, memory_order_relaxed)) cf_identity();
}

