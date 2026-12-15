/* GG-CFID cprobe r2 (15.12.2026): program C arm64 care NU leagă CoreFoundation, rulat sub lansatoarele HAO de test.
 * Fără argument: tipărește GG_C_OK (drumul fără CoreFoundation al identității r5k).
 * Cu „cf”: deschide CoreFoundation abia acum (dlopen, ca un program care îl încarcă târziu) și compară pachetul principal
 * (CFBundleGetMainBundle → CFBundleCopyExecutableURL) cu drumul programului (_NSGetExecutablePath, ce vede oaspetele).
 * Spune și dacă CoreFoundation era deja încărcat de HAO înainte (atunci scrierea a venit la pornire, nu la dlopen). Nu scrie nimic pe disc. */
#include <dlfcn.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
typedef const void *(*get_main_fn)(void);
typedef const void *(*copy_url_fn)(const void *);
typedef unsigned char (*fs_rep_fn)(const void *, unsigned char, unsigned char *, long);
typedef void (*release_fn)(const void *);
typedef const char *(*path_fn)(void);
int main(int argc, char **argv)
{
    if (argc < 2 || strcmp(argv[1], "cf")) { puts("GG_C_OK"); return 0; }
    static const char cf[] = "/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation";
    char g[PATH_MAX] = "", b[PATH_MAX] = "";
    uint32_t n = sizeof g;
    if (_NSGetExecutablePath(g, &n) != 0) strcpy(g, "eroare");
    void *pre = dlopen(cf, RTLD_LAZY | RTLD_NOLOAD);
    printf("CPROBE cf_inainte=%s\n", pre ? "da" : "nu");
    void *h = dlopen(cf, RTLD_LAZY | RTLD_LOCAL);
    if (!h) { printf("CPROBE eroare=dlopen %s\nCPROBE SFARSIT\n", dlerror()); return 3; }
    get_main_fn get_main = (get_main_fn)dlsym(h, "CFBundleGetMainBundle");
    copy_url_fn copy_url = (copy_url_fn)dlsym(h, "CFBundleCopyExecutableURL");
    fs_rep_fn fs_rep = (fs_rep_fn)dlsym(h, "CFURLGetFileSystemRepresentation");
    release_fn rel = (release_fn)dlsym(h, "CFRelease");
    path_fn proc_path = (path_fn)dlsym(h, "_CFProcessPath");
    if (!get_main || !copy_url || !fs_rep || !rel) { puts("CPROBE eroare=simboluri\nCPROBE SFARSIT"); return 3; }
    const void *u = copy_url(get_main());
    if (u) { if (!fs_rep(u, 1, (unsigned char *)b, sizeof b)) strcpy(b, "eroare"); rel(u); } else strcpy(b, "nil");
    printf("CPROBE G_NSGetExecutablePath=%s\n", g);
    printf("CPROBE N_CFBundleCopyExecutableURL=%s\n", b);
    printf("CPROBE N__CFProcessPath=%s\n", proc_path && proc_path() ? proc_path() : "nil");
    printf("CPROBE VERDICT=%s\n", strcmp(b, g) ? "DIFERIT" : "LA_FEL");
    puts("CPROBE SFARSIT");
    return 0;
}
