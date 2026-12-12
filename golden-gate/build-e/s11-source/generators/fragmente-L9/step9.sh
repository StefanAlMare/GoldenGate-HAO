echo "=== 9: GG-HAO-XPC-USERSESSION r2 (GG-ISS-068) în binar (comportamentul: pasul 10, ca root)"
[ "$(otool -l "$N" | grep -c 'sectname __interpose')" -ge 1 ] && ok "L9 are secțiunea __interpose (interpunerea la nivelul procesului)" || ko "L9 nu are secțiunea __interpose"
mi=""; for s in xpc_connection_create_mach_service xpc_connection_activate xpc_connection_resume xpc_connection_suspend xpc_connection_cancel xpc_connection_set_privileged xpc_connection_set_target_uid xpc_connection_get_name xpc_retain xpc_release bootstrap_look_up; do nm -u "$N" | grep -q -x "_$s" || mi="$mi $s"; done
[ -z "$mi" ] && ok "L9 importă cele 11 funcții libxpc/bootstrap ale lui 28 r2 (din libSystem, fără dependențe noi)" || ko "L9: importuri lipsă:$mi"
nm -u "$N" | grep -q -x '_xpc_connection_set_target_user_session_uid' && ko "L9 importă xpc_connection_set_target_user_session_uid (r1: oprește procesul pe macOS)" || ok "L9 nu folosește xpc_connection_set_target_user_session_uid (funcția care oprea procesele în r1)"
[ "$(strings -a "$N" | grep -c 'GG-HAO-XPC-USERSESSION')" -ge 1 ] && ok "marcajul de jurnal GG-HAO-XPC-USERSESSION e în L9" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește"
nm -gU "$N" | grep -q '_hao_xpc_us_' && ko "funcții hao_xpc_us_* exportate (trebuie ascunse)" || ok "funcțiile hao_xpc_us_* nu sunt exportate"
