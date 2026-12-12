echo "=== 10: GG-HAO-XPC-USERSESSION r2 ca root, în domeniul sistem (ca bluetoothd): GG-L9-XUS-Root r2, pornit de aici cu parola de la început"
XUS=FAIL
if [ "${LOK:-0}" = 1 ] && [ -f "$LB" ] && grep -q "^GG_L9_LIBHAO_SHA256=$(shasum -a 256 "$LB" | cut -d' ' -f1)" "$D/build/L9-candidat.txt" 2>/dev/null; then
  rm -f "$D/build/L9-xus-root.txt"
  GG_PW_FD=3 bash "$XR" "$TARGET" 3< <(printf '%s\n' "$PW")
  XUS=$(sed -n 's/^GG_L9_XUS_ROOT=//p' "$D/build/L9-xus-root.txt" 2>/dev/null | head -1)
else echo "  FAIL  libhao L9 din această rulare nu e pe iMac: testul ca root nu s-a făcut"; fi
PW=""
echo "GG_L9_XUS=${XUS:-FAIL}"
[ -f "$D/build/L9-candidat.txt" ] && echo "GG_L9_XUS=${XUS:-FAIL}" >> "$D/build/L9-candidat.txt"
