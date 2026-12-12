# mk_l9.py — GG-L9-Construire r2 din GG-L8-Construire r2 (f0522bd9): L9 = L8 + 28 GG-HAO-XPC-USERSESSION r2.
# r2 (12.12): patch 28 r2 (xpc_connection_set_target_uid la activare; r1 folosea o funcție care oprește procesul pe macOS),
#   verificarea SPI înainte de compilare, pasul 9 doar în binar, pasul 10 = GG-L9-XUS-Root r2 pornit cu parola de la început.
import hashlib
src='/mnt/project-files/GG-S11/GG-L8-Construire.command'
s=open(src,encoding='utf-8').read()
assert hashlib.sha256(s.encode()).hexdigest()[:8]=='f0522bd9', 'baza L8 r2'
XR_SHA=hashlib.sha256(open('/mnt/project-files/GG-S11/L9/GG-L9-XUS-Root.command','rb').read()).hexdigest()[:8]
P28_SHA=hashlib.sha256(open('/mnt/project-files/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch','rb').read()).hexdigest()[:8]
assert P28_SHA=='c801dd0d', P28_SHA
s=s.replace('L8','L9').replace('$D/l8','$D/l9').replace('gg-l8-','gg-l9-')
L=s.split('\n'); i_set=L.index('set -u')
hdr='''# GG-L9-Construire r2 (12.12; GG-ISS-068 AirDrop; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT.
# Candidatul libhao L9 = L8 (arborele L6 9c35a9bb + 27 MAINSTACK-KEEP r1 = 42612d45; L8 nu a fost instalat) + 28 GG-HAO-XPC-USERSESSION r2
#   (GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch c801dd0d) = 4195ee07. Reparația: o legătură XPC deschisă de un proces root spre un
#   serviciu pe care domeniul lui nu îl cunoaște (există doar în sesiunea utilizatorului, ex. com.apple.rapport) e îndreptată spre
#   utilizatorul de la consolă cu xpc_connection_set_target_uid (apelul lui NSXPCConnection -_setTargetUserIdentifier:), la activarea
#   conexiunii, după ce apelantul a configurat-o; niciodată peste o țintă sau un „privileged” pus de apelant. Pentru toate procesele HAO
#   și toate căile (C, NSXPC, RPClient, Swift). r1 (5a535bea) folosea xpc_connection_set_target_user_session_uid, care pe macOS oprește
#   procesul (GG-L9-XUS-Root 12.12 04:34): retras, neinstalat.
# Pași: 0 intrări (19 patch-uri fixate + GG-L9-XUS-Root r2), parola sudo a MacBook-ului cerută o dată la început; 1 arborele + 26 + 27 + 28 r2
#   = 4195ee07, SDK-ul leagă funcțiile libxpc ale lui 28 r2, compilarea L9 + hao-r privat; 2 față de L6 instalat (exporturi identice);
#   3 ERRBOX, 4 GENRES și 07, 5 USDZ, 6 STACKWORDS, 7 jurnalul, 8 MAINSTACK (regresii, pe L9); 9 XPC-USERSESSION r2 în binar;
#   10 GG-L9-XUS-Root r2 (ca root, în domeniul sistem, ca bluetoothd), pornit singur cu parola de la început.
# Rezultat: GG-ETAPA2/build/libhao-L9.dylib + GG-ETAPA2/build/L9-candidat.txt (+ build/L9-xus-root.txt). Raport: GG-ETAPA2/rapoarte/L9-Construire-<ora>.txt.
# Linia finală: GG_L9_CONSTRUIRE=PASS|FAIL (regresii PASS și testul ca root PASS).'''
L=[L[0]]+hdr.split('\n')+L[i_set:]
s='\n'.join(L)
# patch 28 r2
a='27=$G/GG-S11/libhao/27-HAO-MAINSTACK-KEEP-r1.patch=b4b33ecd"'
assert s.count(a)==1
s=s.replace(a,'27=$G/GG-S11/libhao/27-HAO-MAINSTACK-KEEP-r1.patch=b4b33ecd 28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d"')
a='echo "  18 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY)"'
assert s.count(a)==1
s=s.replace(a,'echo "  19 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY), 28 r1 (oprește procesul)"\n'
  'XR="$D/GG-L9-XUS-Root.command"; [ "$(shasum -a 256 "$XR" 2>/dev/null | cut -c1-8)" = %s ] || { echo "STOP: GG-ETAPA2/GG-L9-XUS-Root.command r2 lipsește sau nu are sha256 %s"; exit 1; }\n'
  'echo "  testul ca root: GG-L9-XUS-Root r2 %s (pasul 10)"' % (XR_SHA, XR_SHA, XR_SHA))
a='echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (= L6 9c35a9bb) + 27 MAINSTACK-KEEP r1"'
assert s.count(a)==1
s=s.replace(a,'echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (= L6 9c35a9bb) + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2"')
a='''[ "$(dig | cut -c1-8)" = 42612d45 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 82878103 ] && ok "+ 27 MAINSTACK-KEEP r1 = 42612d45, runtime.c 82878103 (verificat în container)" || stop "digestul după 27 diferă de 42612d45"'''
assert s.count(a)==1
spi=open('/mnt/project-files/GG-S11/L9/spi.sh',encoding='utf-8').read().rstrip('\n')
s=s.replace(a,a+'''
patch -p1 --fuzz=0 --dry-run < "$M/in/28.patch" > "$M/p-28.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/28.patch" >> "$M/p-28.log" 2>&1 || { cat "$M/p-28.log"; stop "28 nu se aplică fără fuzz"; }
[ -z "$(find . \\( -name '*.rej' -o -name '*.orig' \\) ! -path './build/*')" ] || stop "patch 28 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 4195ee07 ] && [ "$(shasum -a 256 src/xpc_session.c | cut -c1-8)" = a239f9c0 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = 052a2e58 ] && [ "$(shasum -a 256 Makefile | cut -c1-8)" = e1e872c8 ] && ok "+ 28 XPC-USERSESSION r2 = 4195ee07, xpc_session.c a239f9c0, bridge.c 052a2e58, Makefile e1e872c8 (verificat în container)" || stop "digestul după 28 diferă de 4195ee07"
'''+spi)
a="nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc)\\.c:[0-9]+:[0-9]+: warning' \"$M/make-L9.log\")"
assert s.count(a)==1, 'nj'
s=s.replace(a,"nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session)\\.c:[0-9]+:[0-9]+: warning' \"$M/make-L9.log\")")
a='ok "bridge.c, runtime.c, swiftcc.c fără avertismente (fișierele schimbate de 26 și 27)" || ko "avertismente în fișierele schimbate: $(grep -m2 -E \'(^|/)(bridge|runtime|swiftcc)'
assert s.count(a)==1, 'nj2'
s=s.replace(a,'ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c fără avertismente (fișierele schimbate de 26, 27 și 28)" || ko "avertismente în fișierele schimbate: $(grep -m2 -E \'(^|/)(bridge|runtime|swiftcc|xpc_session)')
a='echo "GG_L9_TREE=L6 9c35a9bb (L1 c3c11435 + 26 r1 59b5d58f) + 27 MAINSTACK-KEEP r1 b4b33ecd = 42612d45"'
assert s.count(a)==1
s=s.replace(a,'echo "GG_L9_TREE=L6 9c35a9bb (L1 c3c11435 + 26 r1 59b5d58f) + 27 MAINSTACK-KEEP r1 b4b33ecd (= L8 42612d45) + 28 XPC-USERSESSION r2 c801dd0d = 4195ee07"')
# step 9 (binary), before keep/fin
a='cp "$M/L9-candidat.txt" "$M/L9-candidat.keep" 2>/dev/null\nfin\nREMOTE'
assert s.count(a)==1
step9=open('/mnt/project-files/GG-S11/L9/step9.sh',encoding='utf-8').read().rstrip('\n')
s=s.replace(a,step9+'\n'+a)
# 10a: sudo password asked once at the start (before anything runs on the MacBook)
a='"${SSH[@]}" \'rm -rf "${HOME:?}/Developer/GG-L9"; mkdir -p "${HOME:?}/Developer/GG-L9/in/fx"\' && \\'
assert s.count(a)==1, '10a'
step10a=open('/mnt/project-files/GG-S11/L9/step10a.sh',encoding='utf-8').read().rstrip('\n')
s=s.replace(a,step10a+'\n'+a)
# 10: GG-L9-XUS-Root r2 after the libhao came back to the iMac (in this run) and GG-L9 was removed from the MacBook
a='''  echo "libhao L9 pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) (+ build/L9-candidat.txt)"'''
assert s.count(a)==1, 'lok'
s=s.replace(a,'  LOK=1\n'+a)
a='LB="$D/build/libhao-L9.dylib"\nif "${SCP[@]}"'
assert s.count(a)==1, 'lok0'
s=s.replace(a,'LB="$D/build/libhao-L9.dylib"; LOK=0\nif "${SCP[@]}"')
a='else echo "INFO libhao L9 nu a venit pe iMac; rămâne pe MacBook în ~/Developer/GG-L9"; fi'
assert s.count(a)==1, '10'
s=s.replace(a,'''elif "${SSH[@]}" '[ -f "$HOME/Developer/GG-L9/libhao-L9.dylib" ]'; then echo "INFO libhao L9 nu a venit pe iMac (copierea a eșuat); rămâne pe MacBook în ~/Developer/GG-L9"
else echo "INFO compilarea nu a produs libhao L9 (vezi pașii de mai sus)"; "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L9"; [ -e "$HOME/Developer/GG-L9" ] && echo "ATENȚIE: a rămas GG-L9" || echo "ZERO LEFTOVERS pe MacBook"'; fi''')
step10=open('/mnt/project-files/GG-S11/L9/step10.sh',encoding='utf-8').read().rstrip('\n')
a='''echo "ZERO LEFTOVERS pe MacBook"'; fi'''
assert s.count(a)==1, '10b'
s=s.replace(a,a+'\n'+step10)
a='''V=$(grep -m1 -o 'GG_L9_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2)
echo; echo "Raport: $OUT"; echo "GG_L9_CONSTRUIRE=${V:-FAIL}"'''
assert s.count(a)==1
s=s.replace(a,'''V=$(grep -m1 -o 'GG_L9_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2); X=$(grep -m1 -o 'GG_L9_XUS=[A-Z]*' "$OUT" | cut -d= -f2)
F=FAIL; [ "${V:-}" = PASS ] && [ "${X:-}" = PASS ] && F=PASS
echo; echo "Raport: $OUT"; echo "Regresii: ${V:-FAIL}; XPC-USERSESSION r2 ca root: ${X:-FAIL}"; echo "GG_L9_CONSTRUIRE=$F"''')
bad=[l for l in s.split('\n') if 'L8' in l and 'nu a fost instalat' not in l and '(= L8 42612d45)' not in l]
assert not bad, bad[:3]
assert 'XPC-USERSESSION-r1' not in s
open('/mnt/project-files/GG-S11/L9/GG-L9-Construire.command','w',encoding='utf-8').write(s)
print('ok', hashlib.sha256(s.encode()).hexdigest()[:8], 'XR', XR_SHA)
