#!/bin/bash
# GG-C2X-05-ICONITE R1 · CORE2 · = GG-C2-16 (LS-SLICE r2b pentru P5Q) portat pe C2N-B, plus GG-C2-21 (tipurile de documente în lansator) ca primă fază.
# Diferențe față de GG-C2-16 (10.12): known_hosts C2N-B; rapoarte în C2X/rapoarte; hao-embed leagă stub-ul cu toolchain-ul nativ Penryn
# ~/Developer/GG-C2-TC (GG-C2X-03a, calificat pe Q9300) și SDK-ul lui, în loc de /usr/bin/clang prin xcrun — așa reparația iconițelor nu mai
# depinde de patch-ul xcrun HAO de pe System (GG-C2-PATCH-014, amânat după tranzacția GG-C2U-10); faza „lansator” (GG-C2-21 r2) rulează
# înaintea feliei, ca documentele Xcode să rămână la lansator din prima (pe 09.12 s-a reparat după).
# GG-C2-16-LSSLICE-IMAC · CORE2 · adaptare a GG-HAO-ARM64-LS-SLICE r2b (MBP91) pentru Golden pe P5Q (MacPro7,1 SMBIOS, Q9300).
# Aceeași regulă sistemică: orice aplicație doar-arm64 de pe Data primește felia x86_64 HAO (iconița fără semnul interzis, pornire prin HAO),
# lansatorul Xcode rămâne aplicația implicită. Uneltele se citesc din folderele MBP91 (doar citire); rapoartele merg în GG-CORE2.
# Rulează DUPĂ GG-C2-15 (Xcode + MacPorts copiate). Moduri: --apply | --apply-root | --verify | --rollback | --rollback-root.
# GG-HAO-ARM64-LS-SLICE r2b — 09.12.2026 (GG-ISS-049, completare SISTEMICĂ a r1c). r2 aplicat 02:39 (Xcode-27.2 + proiecția; gg-user: fereastra
# de bun venit corectă). r2b adaugă stratul ROOT: aplicațiile doar-arm64 de pe Data care aparțin sistemului (4 la 02:39: șablonul
# Cocoa-AppleScript Applet, Python.app din CLT, CoreDeviceExtensions, AirScanLegacyDiscovery): pregătite ca utilizator (hao-embed -o),
# scrise ca root prin sudo (parola de administrator a MacBook-ului, o dată), cu rezervă și revenire per fișier (tools/gg_root_install.sh).
# Moduri noi: --apply-root | --rollback-root. Originalul r2: DATA, în afara volumului de sistem. Rulează pe iMac, lucrează pe MacBook.
# Cauza rămasă după r1c (gg-user 09.12 02:23: fereastra de bun venit Xcode, ⇧⌘1, are semnul interzis): r1 a căutat aplicații doar-arm64
# numai în /Applications și în uneltele Xcode și a SĂRIT intenționat Xcode-27.2.app; Xcode rulează din proiecția lansatorului
# (~/Library/Application Support/GoldenGate/Xcode-Locations/v1-*/Xcode.app), al cărei executabil e o copie doar-arm64 ⇒ LaunchServices
# o marchează, iar fereastra de bun venit desenează iconița pachetului care rulează.
# r2 = regula pentru TOT sistemul: inventarul ia toate pachetele de aplicație pe care le vede macOS (baza LaunchServices, Spotlight,
#   locurile standard, procesele care rulează); orice executabil principal doar-arm64 de pe volumul Data primește felia x86_64 HAO
#   (tools/hao-embed, mecanismul r1, codul arm64 copiat octet cu octet). Copiile identice ale aceluiași program (proiecția lansatorului)
#   primesc exact același fișier ca originalul. Ce nu se poate scrie (volumul de sistem sigilat, Cryptex, alt volum, alte platforme) apare
#   cu nume în raport, nimic atins acolo.
# Gardă: odată ce Xcode-27.2 devine executabil, LaunchServices l-ar putea alege în locul lansatorului pentru documentele Xcode; r2 readuce
#   la lansator (ro.goldengate.xcode-single) exact tipurile care ar trece la com.apple.dt.Xcode sau pe care lansatorul le avea înainte.
# Probă automată la final: Xcode pornit prin lansator (open -a), viu după 30 s; dacă lansatorul pornește și Xcode cade ⇒ revenire automată.
# Rezerva r2 e separată de a r1 (~/Developer/GG-LSSLICE/rezerva-r2). Moduri: --apply (inventar, probă, aplicare, verificare) | --verify | --rollback (doar stratul r2).
# Nu atinge Apple/PSP/OCLP/EFI/Cryptex sau volumul de sistem. O singură parolă (ControlMaster comun cu GG-R6E-Diag).
set -u
MOD=""; TINTA=""
for a in "$@"; do case "$a" in --apply|--verify|--rollback|--apply-root|--rollback-root) MOD=${a#--};; *@*) TINTA=$a;; *) echo "argument necunoscut: $a"; exit 2;; esac; done
[ -n "$MOD" ] || { echo "folosire: $0 --apply|--verify|--rollback|--apply-root|--rollback-root [user@gazdă]"; exit 2; }
GG="$HOME/Desktop/Golden"; R2="$GG/GG-XCODE-ICON-R1"; RC2="$GG/GG-CORE2/C2X/rapoarte"; K21="$GG/GG-CORE2/C2X/kit/GG-C2-21-LANSATOR.sh"; HAOSRC="${GG_HAO_SRC:-$HOME/Desktop/Hao/hao-runtime-main}"
STUBSRC="${GG_STUB_SRC:-$GG/GG-SWIFT-CC-R5/GG-RECON-R1/build-out}"
GG_MB_TINTA=${TINTA:-gg-user@192.0.2.10}; GG_MB_SSHID=(-o ConnectionAttempts=3 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
TS=$(date +%Y%m%d-%H%M%S); D="$RC2/LSSLICE-C2-$MOD-$TS"; mkdir -p "$D"; LOG="$D/raport.txt"
exec > >(tee -a "$LOG") 2>&1
echo "== GG-HAO-ARM64-LS-SLICE r2 --$MOD  $TS  țintă $GG_MB_TINTA"
for f in hao-embed hao_fat.py hao_macho.py hao_codesig.py stub_identity_gate.py; do [ -f "$HAOSRC/tools/$f" ] || { echo "STOP: lipsește $HAOSRC/tools/$f"; exit 1; }; done
for f in hao-stub stub.o; do [ -f "$STUBSRC/$f" ] || { echo "STOP: lipsește $STUBSRC/$f"; exit 1; }; done
for f in gg_lsinv.py gg_root_install.sh; do [ -f "$R2/tools/$f" ] || { echo "STOP: lipsește $R2/tools/$f"; exit 1; }; done
P="$D/payload"; mkdir -p "$P/tools" "$P/build/front"
cp -p "$HAOSRC"/tools/*.py "$HAOSRC/tools/hao-embed" "$HAOSRC/tools/hao.entitlements" "$P/tools/" 2>/dev/null
cp -p "$R2/tools/gg_lsinv.py" "$R2/tools/gg_root_install.sh" "$P/tools/"; cp -p "$K21" "$P/GG-C2-21-LANSATOR.sh"
cp -p "$STUBSRC/hao-stub" "$P/build/hao-stub"; cp -p "$STUBSRC/stub.o" "$P/build/front/stub.o"
CP="/tmp/gg-lsslice-%C"; SSH=(ssh -o ConnectTimeout=90 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
echo "-- parola contului din Golden (o dată; login-ul poate dura)"
tar -C "$P" -czf - . | "${SSH[@]}" "rm -rf \$HOME/Developer/GG-LSSLICE/payload2 && mkdir -p \$HOME/Developer/GG-LSSLICE/payload2 && tar -C \$HOME/Developer/GG-LSSLICE/payload2 -xzf -" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
SSHT=(ssh -t -o ConnectTimeout=90 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
RI='$HOME/Developer/GG-LSSLICE/payload2/tools/gg_root_install.sh'
FAZE="$MOD"; case "$MOD" in apply) FAZE="lansator apply";; apply-root) FAZE="prep-root sudo-apply verify-root";; rollback-root) FAZE="sudo-rollback verify-root";; esac
for FZ in $FAZE; do
case "$FZ" in
lansator) echo "-- faza lansator (GG-C2-21 r2): tipurile de documente Xcode în lansator"
  "${SSH[@]}" 'bash $HOME/Developer/GG-LSSLICE/payload2/GG-C2-21-LANSATOR.sh' 2>&1 | grep -v '^dyld'; continue;;
sudo-apply|sudo-rollback) echo "-- parola sudo din Golden, o dată:"
  "${SSHT[@]}" "sudo /bin/bash $RI ${FZ#sudo-}"; echo "   (sudo rc=$?)"; continue;;
esac
"${SSH[@]}" "MOD=$FZ TS=$TS bash -s" > "$D/dovezi-$FZ.tgz" <<'REMOTE'
set -u
exec 3>&1 1>&2
TCB="$HOME/Developer/GG-C2-TC/CommandLineTools"
export PATH="$TCB/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin:/opt/local/bin" SDKROOT="$TCB/SDKs/MacOSX.sdk"
B="$HOME/Developer/GG-LSSLICE"; PL="$B/payload2"; BK2="$B/rezerva-r2"; W="$B/lucru2-$$"; mkdir -p "$W/dovezi"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
X=/Applications/Xcode-27.2.app; A=/Applications/Xcode.app; PY=/opt/local/bin/python3.14; LID=ro.goldengate.xcode-single
L="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
arh(){ lipo -archs "$1" 2>/dev/null || echo "?"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
INV(){ "$PY" -I -B "$PL/tools/gg_lsinv.py" "$@"; }
pachet(){ case "$1" in */Contents/MacOS/*) echo "${1%%/Contents/MacOS/*}";; *) dirname "$1";; esac; }
reinreg(){ local b; for b in "$@"; do touch "$b" 2>/dev/null; "$LS" -f "$b" >/dev/null 2>&1; done; }
echo "== $(date)  build=$(sw_vers -buildVersion)  $(sysctl -n hw.model)  snapshot pornit=$(diskutil info / 2>/dev/null | awk -F': *' '/APFS Snapshot UUID/{print $2; exit}')"
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(sysctl -n hw.model)" = MacPro7,1 ] && sysctl -n machdep.cpu.brand_string | grep -q Q9300 || { ko "altă mașină sau alt build"; MOD=stop; }
[ -x "$PY" ] || { ko "python3.14 MacPorts lipsește ($PY)"; MOD=stop; }
[ -x "$TCB/usr/bin/clang" ] && [ -x "$TCB/usr/bin/ld" ] && [ -d "$SDKROOT" ] || { ko "lipsește toolchain-ul nativ ~/Developer/GG-C2-TC (întâi GG-C2X-03 toolchain)"; MOD=stop; }
mkdir -p "$PL/build"; cp -p /usr/lib/hao/libhao.dylib /usr/lib/hao/libhao_identity.dylib "$PL/build/" 2>/dev/null   # stub-ul se leagă de libhao INSTALAT
STUB="$PL/build/hao-stub"
retur2(){ # readuce stratul r2 din rezervă (sha verificat), handler-ele de dinainte, reînregistrează
  [ -f "$BK2/manifest.tsv" ] || { ko "nu există rezervă r2 ($BK2)"; return 1; }
  local p h n=0 r=0
  while IFS=$'\t' read -r p h; do n=$((n+1)); cp -p "$BK2/f$p" "$p" && [ "$(sha "$p")" = "$h" ] || { r=$((r+1)); ko "readus greșit: $p"; }; done < "$BK2/manifest.tsv"
  [ -s "$BK2/handlere-schimbate.tsv" ] && INV handler-restore "$BK2/handlere-schimbate.tsv"   # doar tipurile schimbate de r2
  while IFS=$'\t' read -r p h; do reinreg "$(pachet "$p")"; done < "$BK2/manifest.tsv"; reinreg "$A"
  mv "$BK2" "$B/rezerva-r2-folosita-$TS" && { [ "$r" = 0 ] && ok "revenire r2: $n fișiere readuse (sha verificat), handler-ele de dinainte readuse" || ko "revenire r2: $r din $n fișiere nu s-au readus corect"; }
  killall Dock Finder 2>/dev/null; }
if [ "$MOD" = apply ]; then
  [ -e "$BK2/manifest.tsv" ] && { ko "există deja o aplicare r2 ($BK2); --verify sau --rollback"; MOD=stop; }
fi
if [ "$MOD" = apply ]; then
  echo "-- 1 inventar: toate pachetele de aplicație pe care le vede macOS"
  INV inventar "$W/inv.tsv"; cp "$W/inv.tsv" "$W/dovezi/inventar-inainte.tsv"
  while IFS=$'\t' read -r c b e h; do case "$c" in
    de_tratat) echo "   de tratat: $b";;
    fara_drept) ko "doar-arm64, fără drept de scriere (cere root, etapa 2): $b";;
    protejat) ko "doar-arm64 pe volumul sigilat/Cryptex (etapa 2): $b";;
    alt_volum) inf "doar-arm64 pe alt volum, neatins: $b";;
    alta_platforma) inf "nu e aplicație Mac ($h), neatinsă: $b";;
    exclus) inf "copie de rezervă/temporară, neatinsă: $b";; esac; done < "$W/inv.tsv"
  grep '^de_tratat' "$W/inv.tsv" | cut -f3,4 > "$W/tinte.tsv"
  NT=$(wc -l < "$W/tinte.tsv" | tr -d ' '); echo "-- programe doar-arm64 de tratat: $NT"
  [ "$NT" -gt 0 ] || { inf "nimic de tratat pe Data"; MOD=nimic; }
fi
if [ "$MOD" = apply ]; then
  echo "-- 2 programe deschise (un program care rulează nu se rescrie)"
  ps -axww -o pid=,args= > "$W/ps.txt"; DESCHISE=""
  while IFS=$'\t' read -r e h; do grep -F -- "$e" "$W/ps.txt" | grep -v -F "$PL" >/dev/null && DESCHISE="$DESCHISE
   $(pachet "$e")"; done < "$W/tinte.tsv"
  grep -E 'GoldenGateStart|Xcode-Locations/.*/MacOS/(hao|Xcode)' "$W/ps.txt" >/dev/null && DESCHISE="$DESCHISE
   Xcode (lansatorul)"
  if [ -n "$DESCHISE" ]; then ko "închide întâi (⌘Q) și rulează din nou comanda; nimic atins:$DESCHISE"; MOD=stop; else ok "niciun program țintă deschis"; fi
fi
if [ "$MOD" = apply ]; then
  echo "-- 3 probă de legare pentru fiecare program (dosar de lucru, nimic instalat); copiile identice primesc fișierul originalului"
  : > "$W/canon.txt"; : > "$W/gemeni.tsv"; : > "$W/refuzate.tsv"; i=0
  # ordinea: întâi pachetele cu sigiliu propriu (_CodeSignature), apoi copiile (proiecția lansatorului nu are sigiliu)
  while IFS=$'\t' read -r e h; do b=$(pachet "$e"); [ -f "$b/Contents/_CodeSignature/CodeResources" ] && s=0 || s=1; printf '%s\t%s\t%s\n' "$s" "$h" "$e"; done < "$W/tinte.tsv" | sort -t$'\t' -k1,1 -k3,3 > "$W/ordine.tsv"
  while IFS=$'\t' read -r s h e; do
    c=$(awk -F'\t' -v h="$h" '$1==h{print $2; exit}' "$W/canon.txt")
    if [ -n "$c" ]; then printf '%s\t%s\n' "$e" "$c" >> "$W/gemeni.tsv"; echo "   copie identică: $e  ←  $c"; continue; fi
    i=$((i+1)); mkdir -p "$W/proba/$i"
    "$PY" -I -B "$PL/tools/hao-embed" --stub "$STUB" -o "$W/proba/$i/" "$e" > "$W/proba/$i.log" 2>&1
    if grep -q -E '^(ok|translated)[[:space:]]' "$W/proba/$i.log"; then printf '%s\t%s\n' "$h" "$e" >> "$W/canon.txt"; echo "   se leagă: $e"
    else why=$(grep -E '^(fail|skip)' "$W/proba/$i.log" | cut -f3 | head -1 | cut -c1-240); [ -n "$why" ] || why=$(tail -1 "$W/proba/$i.log" | cut -c1-240)
      printf '%s\t%s\n' "$e" "$why" >> "$W/refuzate.tsv"; fi
  done < "$W/ordine.tsv"
  while IFS=$'\t' read -r e why; do ko "hao-embed refuză (neatins): $e — $why"; done < "$W/refuzate.tsv"
  NC=$(wc -l < "$W/canon.txt" | tr -d ' '); NG=$(wc -l < "$W/gemeni.tsv" | tr -d ' ')
  [ "$NC" -gt 0 ] && ok "probă: $NC programe se leagă, $NG copii identice le urmează" || { ko "niciun program nu se leagă; nimic atins"; MOD=stop; }
fi
if [ "$MOD" = apply ]; then
  echo "-- 4 rezerva r2 ($BK2) și handler-ele de documente de dinainte"
  mkdir -p "$BK2/f"; : > "$BK2/manifest.tsv"
  { cut -f2 "$W/canon.txt"; cut -f1 "$W/gemeni.tsv"; } | while IFS= read -r p; do d="$BK2/f$(dirname "$p")"; mkdir -p "$d" && cp -p "$p" "$d/" && printf '%s\t%s\n' "$p" "$(sha "$p")" >> "$BK2/manifest.tsv"; done
  cp "$W/inv.tsv" "$BK2/inventar-inainte.tsv"
  INV tipuri "$A" > "$BK2/tipuri.txt" 2>/dev/null; [ -s "$BK2/tipuri.txt" ] || INV tipuri "$X" > "$BK2/tipuri.txt"
  INV handler-get "$BK2/tipuri.txt" > "$BK2/handlere-inainte.tsv" 2>"$W/hget.err" || ko "citirea handler-elor: $(head -2 "$W/hget.err" | tr '\n' ' ')"
  echo "   $(wc -l < "$BK2/manifest.tsv" | tr -d ' ') fișiere salvate; $(wc -l < "$BK2/tipuri.txt" | tr -d ' ') tipuri de documente, $(grep -c -i -F "$LID" "$BK2/handlere-inainte.tsv") la lansator"
  echo "-- 5 felia x86_64 (hao-embed --in-place), apoi copiile identice"
  PR=(); while IFS=$'\t' read -r h e; do PR+=("$e"); done < "$W/canon.txt"
  "$PY" -I -B "$PL/tools/hao-embed" --stub "$STUB" --in-place "${PR[@]}" > "$W/embed.log" 2>&1; rc=$?
  cp "$W/embed.log" "$W/dovezi/"
  RAU=0; for e in "${PR[@]}"; do case " $(arh "$e") " in *x86_64*) ;; *) RAU=$((RAU+1)); ko "fără felie după hao-embed: $e";; esac; done
  [ "$rc" = 0 ] && [ "$RAU" = 0 ] && ok "hao-embed --in-place: ${#PR[@]} programe" || ko "hao-embed rc=$rc: $(grep -E '^fail' "$W/embed.log" | cut -c1-300 | tr '\n' ' ')"
  while IFS=$'\t' read -r g c; do cat "$c" > "$g" && [ "$(sha "$g")" = "$(sha "$c")" ] && ok "copie identică actualizată: $g" || { RAU=$((RAU+1)); ko "copia identică: $g"; }; done < "$W/gemeni.tsv"
  if [ "$rc" != 0 ] || [ "$RAU" != 0 ]; then ko "revin automat (stratul r2)"; retur2; MOD=stop; fi
fi
if [ "$MOD" = apply ]; then
  echo "-- 6 LaunchServices: reînregistrare, documentele Xcode rămân la lansator, Dock și Finder reîmprospătate"
  while IFS=$'\t' read -r p h; do reinreg "$(pachet "$p")"; done < "$BK2/manifest.tsv"; reinreg "$A"
  INV handler-fix "$BK2/handlere-inainte.tsv" "$LID" > "$W/hfix.txt" 2>&1 && ok "$(tail -1 "$W/hfix.txt")" || ko "$(tail -1 "$W/hfix.txt") $(grep '^rau' "$W/hfix.txt" | head -3 | tr '\n' ' ')"
  cp "$W/hfix.txt" "$W/dovezi/"
  grep '^pus' "$W/hfix.txt" | cut -f2 | while IFS= read -r t; do awk -F'\t' -v t="$t" '$1==t' "$BK2/handlere-inainte.tsv"; done > "$BK2/handlere-schimbate.tsv"
  killall Dock Finder 2>/dev/null; sleep 4
  echo "aplicat $(date '+%F %T')" > "$BK2/stare"; ok "aplicat; rezerva r2: $BK2"
fi
if [ "$MOD" = rollback ]; then retur2; fi
if [ "$MOD" = prep-root ]; then
  echo "-- R1 aplicațiile doar-arm64 ale sistemului de pe Data (proprietar root): pregătite ca utilizator, nimic scris în ele"
  ST="$B/root-stage"; rm -rf "$ST"; mkdir -p "$ST"; chmod 755 "$ST"; : > "$ST/plan.tsv"
  INV inventar "$W/inv.tsv"; cp "$W/inv.tsv" "$W/dovezi/inventar-root-inainte.tsv"
  grep '^fara_drept' "$W/inv.tsv" | cut -f2,3 > "$W/root.tsv"; echo "   $(wc -l < "$W/root.tsv" | tr -d ' ') aplicații"
  ps -axww -o pid=,args= > "$W/ps.txt"; i=0
  while IFS=$'\t' read -r b e; do i=$((i+1))
    grep -F -- "$e" "$W/ps.txt" >/dev/null && inf "rulează acum: fișierul nou intră prin înlocuire (inode nou), procesul pornit îl folosește pe cel vechi până la repornire: $b"
    mkdir -p "$ST/$i"; chmod 755 "$ST/$i"
    "$PY" -I -B "$PL/tools/hao-embed" --stub "$STUB" -o "$ST/$i/" "$e" > "$W/r$i.log" 2>&1; cp "$W/r$i.log" "$W/dovezi/"
    o="$ST/$i/$(basename "$e")"
    if grep -q -E '^(ok|translated)[[:space:]]' "$W/r$i.log" && [ -f "$o" ] && lipo -archs "$o" 2>/dev/null | grep -q x86_64; then
      printf '%s\t%s\t%s\t%s\n' "$e" "$i/$(basename "$e")" "$(sha "$e")" "$(sha "$o")" >> "$ST/plan.tsv"; ok "pregătit: $b"
    else ko "hao-embed refuză (neatins): $b — $(grep -E '^(fail|skip)' "$W/r$i.log" | cut -f3 | head -1 | cut -c1-200)"; fi
  done < "$W/root.tsv"
  cp "$ST/plan.tsv" "$W/dovezi/plan-root.tsv"; echo "   plan: $(wc -l < "$ST/plan.tsv" | tr -d ' ') fișiere"
fi
if [ "$MOD" = verify-root ]; then
  echo "-- R3 LaunchServices, Dock/Finder și verificarea întregului sistem (utilizator + root)"
  M="$B/rezerva-r2-root/manifest.tsv"
  [ -f "$M" ] && while IFS=$'\t' read -r p h; do reinreg "$(pachet "$p")"; case " $(arh "$p") " in *x86_64*) ok "felie x86_64: $(pachet "$p")";; *) ko "fără felie: $p";; esac; done < "$M"
  killall Dock Finder 2>/dev/null; sleep 3
  INV inventar "$W/inv-dupa.tsv"; cp "$W/inv-dupa.tsv" "$W/dovezi/inventar-root-dupa.tsv"
  n=$(grep -c -E '^(de_tratat|fara_drept|protejat)' "$W/inv-dupa.tsv")
  [ "$n" = 0 ] && ok "nicio aplicație Mac doar-arm64 pe acest sistem (utilizator, root, volum sigilat)" || ko "$n aplicații încă doar-arm64: $(grep -E '^(de_tratat|fara_drept|protejat)' "$W/inv-dupa.tsv" | cut -f2 | tr '\n' ';')"
  n=$(grep -c '^alt_volum' "$W/inv-dupa.tsv"); [ "$n" = 0 ] || inf "$n aplicații doar-arm64 pe ALT volum (alt sistem), neatinse: $(grep '^alt_volum' "$W/inv-dupa.tsv" | cut -f2 | tr '\n' ';')"
fi
if [ "$MOD" = verify ] || [ "$MOD" = apply ]; then
  echo "-- 7 verificare automată"
  for m in "$B/rezerva/manifest.tsv" "$BK2/manifest.tsv"; do [ -f "$m" ] || continue; n=0; r=0
    while IFS=$'\t' read -r p h; do n=$((n+1)); case " $(arh "$p") " in *x86_64*) ;; *) r=$((r+1)); ko "fără felie x86_64: $p";; esac; done < "$m"
    [ "$r" = 0 ] && ok "$(basename "$(dirname "$m")"): $n programe au felia x86_64"; done
  INV inventar "$W/inv-dupa.tsv"; cp "$W/inv-dupa.tsv" "$W/dovezi/inventar-dupa.tsv"
  n=$(grep -c '^de_tratat' "$W/inv-dupa.tsv"); [ "$n" = 0 ] && ok "nicio aplicație Mac doar-arm64 rămasă pe Data (LaunchServices nu mai are ce marca)" || ko "$n aplicații încă doar-arm64: $(grep '^de_tratat' "$W/inv-dupa.tsv" | cut -f2 | tr '\n' ' ')"
  for c in fara_drept protejat; do grep "^$c" "$W/inv-dupa.tsv" | cut -f2 | while IFS= read -r b; do echo "FAIL  rămâne marcat ($c): $b"; done; done
  FAIL=$((FAIL+$(grep -c -E '^(fara_drept|protejat)' "$W/inv-dupa.tsv")))
  n=$(grep -c -E '^(alt_volum|alta_platforma|exclus)' "$W/inv-dupa.tsv"); [ "$n" = 0 ] || inf "$n pachete neatinse prin regulă (alt volum, iOS/simulator, copii de rezervă); lista în dovezi/inventar-dupa.tsv"
  for v in "$L"/v1-*/Xcode.app; do [ -d "$v" ] || continue
    [ "$(sha "$v/Contents/MacOS/Xcode")" = "$(sha "$X/Contents/MacOS/Xcode")" ] && ok "proiecția lansatorului = Xcode-27.2 octet cu octet ($(arh "$v/Contents/MacOS/Xcode"))" || ko "proiecția diferă de Xcode-27.2: $v"; done
  [ -f "$BK2/tipuri.txt" ] && { INV handler-get "$BK2/tipuri.txt" > "$W/handlere-dupa.tsv" 2>/dev/null; cp "$W/handlere-dupa.tsv" "$W/dovezi/"
    n=$(grep -c -i -F $'\tcom.apple.dt.xcode' "$W/handlere-dupa.tsv"); [ "$n" = 0 ] && ok "niciun tip de document Xcode nu trece la Xcode-27.2 direct ($(grep -c -i -F "$LID" "$W/handlere-dupa.tsv") la lansator)" || ko "$n tipuri deschise direct de Xcode-27.2: $(grep -i -F $'\tcom.apple.dt.xcode' "$W/handlere-dupa.tsv" | cut -f1 | tr '\n' ' ')"; }
  mkdir -p "$W/d/Proba.xcodeproj" "$W/d/Proba.xcworkspace"; : > "$W/d/Proba.xcodeproj/project.pbxproj"; echo 'print(1)' > "$W/d/main.swift"
  for f in "$W"/d/*; do h=$(osascript -l JavaScript -e "ObjC.import('AppKit'); var u=\$.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL(\$.NSURL.fileURLWithPath('$f')); u.isNil()?'-':ObjC.unwrap(u.path)" 2>/dev/null)
    [ "$h" = "$A" ] && ok "$(basename "$f") se deschide cu lansatorul" || ko "$(basename "$f") se deschide cu: $h (trebuie $A)"; done
fi
if [ "$MOD" = apply ]; then
  echo "-- 8 probă de lansare: Xcode prin lansator (rămâne deschis; uită-te la fereastra de bun venit)"
  S0=$(stat -f %m "$L/Sessions/current_single.json" 2>/dev/null || echo 0); T0=$(date '+%Y-%m-%d %H:%M:%S')
  open -a "$A" > "$W/open.txt" 2>&1; rco=$?; XP=""
  for s in $(seq 1 45); do XP=$(ps -axww -o pid=,args= | grep -F "$L/" | grep -F "/MacOS/Xcode" | grep -v grep | awk '{print $1}' | head -1); [ -n "$XP" ] && break; sleep 2; done
  if [ -n "$XP" ]; then sleep 30
    if kill -0 "$XP" 2>/dev/null; then ok "Xcode pornit prin lansator (PID $XP), viu după 30 s"
    else ko "Xcode a pornit și s-a închis în 30 s ⇒ revin automat"; retur2; fi
  else S1=$(stat -f %m "$L/Sessions/current_single.json" 2>/dev/null || echo 0)
    if [ "$S1" != "$S0" ]; then ko "lansatorul a pornit o sesiune, dar Xcode nu a apărut în 90 s ⇒ revin automat"; retur2
    else inf "open din SSH nu a ajuns la lansator (rc=$rco: $(head -1 "$W/open.txt")); proba se face la prima deschidere manuală"; fi
  fi
  find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -type f -newermt "$T0" 2>/dev/null | grep -E '/(Xcode|hao|GoldenGateStart)[-_.]' > "$W/caderi.txt"
  while IFS= read -r f; do ko "raport de cădere nou: $f"; done < "$W/caderi.txt"
fi
echo "REZULTAT PASS=$PASS FAIL=$FAIL INFO=$INFO"
[ "$FAIL" = 0 ] && echo "GG_LSSLICE2_${MOD}=PASS" || echo "GG_LSSLICE2_${MOD}=FAIL"
tar -C "$W" -czf - dovezi >&3; rm -rf "$W"
REMOTE
( cd "$D" && tar -xzf "dovezi-$FZ.tgz" 2>/dev/null )
done
sleep 1
grep -q '^REZULTAT' "$LOG" || echo "GG_LSSLICE2_${MOD}=FAIL (sesiunea SSH s-a întrerupt înainte de rezultat)"
echo "raport: $LOG"
