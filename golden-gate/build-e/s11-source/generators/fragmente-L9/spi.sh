cat > "$M/spi.c" <<'XSPI'
#include <xpc/xpc.h>
#include <sys/types.h>
extern void xpc_connection_set_target_uid(xpc_connection_t, uid_t);
extern void xpc_connection_set_privileged(xpc_connection_t);
int main(int argc, char **argv) {
    if (argc > 9) {
        xpc_connection_t c = xpc_connection_create_mach_service(argv[1], NULL, 0);
        xpc_connection_set_target_uid(c, 501); xpc_connection_set_privileged(c);
        xpc_connection_suspend(c); xpc_connection_resume(c); xpc_connection_activate(c); xpc_connection_cancel(c);
        return xpc_connection_get_name(c) != NULL;
    }
    return 0;
}
XSPI
$CC -arch x86_64 -mmacosx-version-min=27.0 "$M/spi.c" -o "$M/spi" < /dev/null > "$M/spi.log" 2>&1 && nm -u "$M/spi" | grep -q -x '_xpc_connection_set_target_uid' && nm -u "$M/spi" | grep -q -x '_xpc_connection_set_privileged' \
  && ok "SDK-ul leagă funcțiile libxpc ale lui 28 r2 (xpc_connection_set_target_uid, xpc_connection_set_privileged), verificat înainte de compilare" || { head -5 "$M/spi.log"; stop "SDK-ul nu leagă funcțiile libxpc ale lui 28 r2 (nimic compilat)"; }
rm -f "$M/spi" "$M/spi.c" "$M/spi.log"
