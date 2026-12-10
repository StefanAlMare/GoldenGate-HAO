#!/bin/bash
# GG-C2-63 · CORE2 · ISS-040 · PATCH-025 (CoreWiFi compat) + PATCH-026 (CoreSpotlight compat) · rulat din TAHOE pe P5Q cu sudo (prin GG-C2-63-COMPAT-IMAC.sh).
# Aprobat de Alex 10.12 09:58Z („Da pentru amandoua”). Instalează straturile pe care rețeta hao-patcher le prevede și Build E le-a omis
# (R4 Recipe-plan: verified_inputs.corewifi_compat=false):
#  - CoreWiFi Tahoe (UUID dad48f73) → CoreWiFiTahoe.dylib (install name schimbat, semnat ad-hoc); corewifi_compat.dylib devine CoreWiFi și îl re-exportă,
#    adăugând doar ce cer clienții 27 (isConnectivityAssistEnabled → NO etc.). airportd/Wi-Fi rămân pe același cod Tahoe. SimpleBCM/OCLP neatinse.
#  - corespotlight_compat.dylib în usr/lib + LC_LOAD_DYLIB în corespotlightd și managedcorespotlightd (re-semnate cu identificatorul și entitlements proprii).
# Tranzacție: totul pregătit în fișiere temporare, apoi rename-uri; snapshot nou prin bless; verificare GG-C2-20 (rootto, snapshot montat read-only, hash-uri).
# Fără bless reușit, Golden pornește din snapshotul vechi (nimic nu se schimbă). Originalele se păstrează în ~/GG-E0/c2-63-orig (Tahoe) pentru --revert.
# --revert: DOAR dacă starea instalată e exact cea a acestei tranzacții, pune înapoi originalele și scoate fișierele adăugate.
set -u -o pipefail; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-OWNER}; H=$(eval echo "~$U"); K=$H/GG-E0/c2-63; O=$H/GG-E0/c2-63-orig; LOG=$H/GG-E0/c2-63-$(date +%Y%m%d-%H%M%S).txt
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }; die(){ log "OPRIT: $*"; log 'GG_C2_63=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | awk '{print $1}'; }
vol(){ diskutil apfs list | awk -v n="$1" '/APFS Volume Disk/{if(match($0,/disk[0-9]+s[0-9]+/)) d=substr($0,RSTART,RLENGTH)} /Name:/{sub(/^.*Name: +/,""); sub(/ \(Case.*$/,""); if($0==n){print d; exit}}'; }
mp_of(){ diskutil info "$1" | awk -F': *' '/Mount Point/{print $2}'; }
MACHO=60b8052bbe50c14a86e8e1c002dbd8687ff690a66ddd0a5aacc6028a436a28fe; CWC=9ba1cc660485d9470f41a61fb613564e5f4b005e815c819018c492501e1270bb; CSC=d95d380dcbcfc9c8c4ef5676433a216fbaf99ac71d3c4d6875b68e4ddff20bfa; TUUID=dad48f731529e94c11291f3f7053e229
CWP=System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A; TNAME=/$CWP/CoreWiFiTahoe.dylib
SUP=System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support; LIB=/usr/lib/corespotlight_compat.dylib
REV=0; [[ ${1:-} == --revert ]] && REV=1
# ---- preflight (nimic scris până aici)
for f in gg_macho:$MACHO corewifi_compat.dylib:$CWC corespotlight_compat.dylib:$CSC; do [[ -f $K/${f%%:*} && $(sha "$K/${f%%:*}") == "${f#*:}" ]] || die "artefactul ${f%%:*} lipsește sau are alt SHA."; done
G=$K/gg_macho; chmod 755 "$G"
SYS=$(vol "GoldenGate-E-R6"); [[ -n $SYS ]] || die 'nu găsesc System Golden.'; C=${SYS%s*}
store=$(diskutil apfs list "$C" | awk '/APFS Physical Store Disk/{print $NF; exit}'); [[ $store == disk0s6 ]] || die "Golden nu e pe disk0s6 ($store)."
boot=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [[ $boot != disk0s6 ]] || die 'Golden e pornit: rulează din Tahoe.'
rootto(){ local p; p=$(mktemp); diskutil apfs listSnapshots -plist "$1" > "$p" 2>/dev/null
  plutil -p "$p" | awk '/"RootTo"/{r=$3} /"SnapshotName"/{n=$3; gsub(/"/,"",n); if(r=="true") print n; r=""}'; rm -f "$p"; }
OLDS=$(rootto "$SYS"); log "snapshot de pornire înainte: ${OLDS:-niciunul} (drum de întoarcere)"
[[ -z $(mp_of "$SYS") ]] || diskutil unmount "$SYS" >/dev/null 2>&1
m=$(mktemp -d /private/var/tmp/gg-c2-63s.XXXXXX); mount_apfs -o nobrowse "/dev/$SYS" "$m" || die 'nu pot monta System Golden cu scriere.'
W=$(mktemp -d /private/var/tmp/gg-c2-63w.XXXXXX)
fin(){ rm -f "$m/$CWP"/.gg-c2-63.* "$m/usr/lib"/.gg-c2-63.* "$m/$SUP"/.gg-c2-63.* 2>/dev/null; umount "$m" 2>/dev/null; rmdir "$m" 2>/dev/null; rm -rf "${W:?}"; }
fail(){ fin; die "$*"; }
CW=$m/$CWP/CoreWiFi; CT=$m/$CWP/CoreWiFiTahoe.dylib; CL=$m$LIB; D1=$m/$SUP/corespotlightd; D2=$m/$SUP/managedcorespotlightd
for f in "$CW" "$D1" "$D2"; do [[ -f $f ]] || fail "lipsește ${f#$m}"; done
# starea instalată
cw=$(sha "$CW"); cwu=$("$G" uuid "$CW" 2>/dev/null); log "CoreWiFi acum ${cw:0:16} uuid ${cwu:-?}; CoreWiFiTahoe: $([[ -f $CT ]] && echo da || echo nu); corespotlight_compat: $([[ -f $CL ]] && echo da || echo nu)"
ref(){ "$G" addload "$1" "$W/probe" "$LIB" >/dev/null 2>&1 && echo 0 || { "$G" addload "$1" "$W/probe" /gg/nu/exista >/dev/null 2>&1 && echo 1 || echo x; }; }
r1=$(ref "$D1"); r2=$(ref "$D2"); log "daemoni cu LC_LOAD_DYLIB compat: corespotlightd=$r1 managedcorespotlightd=$r2"
if [[ $cwu == "$TUUID" && ! -e $CT && ! -e $CL && $r1 == 0 && $r2 == 0 ]]; then ST=orig
elif [[ $cw == "$CWC" && -f $CT && $("$G" uuid "$CT") == "$TUUID" && -f $CL && $(sha "$CL") == "$CSC" && $r1 == 1 && $r2 == 1 ]]; then ST=inst
else fail 'stare necunoscută (nici original, nici instalat de GG-C2-63): nu scriu.'; fi
log "stare: $ST"
if (( REV )); then
  [[ $ST == inst ]] || fail '--revert: nu e instalat GG-C2-63, nu am ce întoarce.'
  for n in CoreWiFi corespotlightd managedcorespotlightd; do [[ -f $O/$n && $(sha "$O/$n") == $(awk -v n=$n '$2==n{print $1}' "$O/SHA") ]] || fail "originalul $n lipsește din $O."; done
  for p in "$CW:CoreWiFi" "$D1:corespotlightd" "$D2:managedcorespotlightd"; do t=${p%%:*}; n=${p#*:}; st=$(stat -f '%u:%g %Lp' "$t")
    cp "$O/$n" "$(dirname "$t")/.gg-c2-63.$n" && chown "${st% *}" "$(dirname "$t")/.gg-c2-63.$n" && chmod "${st#* }" "$(dirname "$t")/.gg-c2-63.$n" || fail "pregătire $n"
    chflags noschg,nouchg,norestricted "$t" 2>/dev/null; mv -f "$(dirname "$t")/.gg-c2-63.$n" "$t" || fail "rename $n"; done
  rm -f "$CT" "$CL"; sync; WANT_CW=$(awk '$2=="CoreWiFi"{print $1}' "$O/SHA")
else
  [[ $ST == inst ]] && { fin; log 'deja instalat de GG-C2-63; nimic de scris.'; log 'GG_C2_63=PASS (deja instalat)'; exit 0; }
  {
  # ---- pregătire (doar temporare)
  mkdir -p "$O" && chown "$U" "$O"; for p in "$CW:CoreWiFi" "$D1:corespotlightd" "$D2:managedcorespotlightd"; do cp "${p%%:*}" "$O/${p#*:}" || fail 'copie originale'; done
  ( cd "$O" && shasum -a 256 CoreWiFi corespotlightd managedcorespotlightd > SHA ) || fail 'SHA originale'; log "originale păstrate în $O"
  fl=$(stat -f '%Sf' "$CW"); log "flags CoreWiFi: $fl"
  "$G" setid "$CW" "$W/CoreWiFiTahoe.dylib" "$TNAME" | tee -a "$LOG" && codesign -f -s - "$W/CoreWiFiTahoe.dylib" >>"$LOG" 2>&1 || fail 'CoreWiFiTahoe: install name / semnătură.'
  [[ $("$G" uuid "$W/CoreWiFiTahoe.dylib") == "$TUUID" ]] || fail 'CoreWiFiTahoe: UUID schimbat.'
  for n in corespotlightd managedcorespotlightd; do b=$m/$SUP/$n; id=$(codesign -dv "$b" 2>&1 | sed -n 's/^Identifier=//p'); [[ -n $id ]] || fail "identificator $n"
    "$G" addload "$b" "$W/$n" "$LIB" | tee -a "$LOG" || fail "LC_LOAD_DYLIB $n"
    codesign -f -s - -i "$id" --preserve-metadata=entitlements,flags,runtime "$W/$n" >>"$LOG" 2>&1 || fail "semnătură $n"; codesign -v "$W/$n" || fail "verificare semnătură $n"; log "$n pregătit ($id)"; done
  stg(){ cp "$1" "$2" && chown root:wheel "$2" && chmod 755 "$2" || fail "pregătire $2"; }
  stg "$W/CoreWiFiTahoe.dylib" "$m/$CWP/.gg-c2-63.T"; stg "$K/corewifi_compat.dylib" "$m/$CWP/.gg-c2-63.C"; stg "$K/corespotlight_compat.dylib" "$m/usr/lib/.gg-c2-63.L"
  stg "$W/corespotlightd" "$m/$SUP/.gg-c2-63.1"; stg "$W/managedcorespotlightd" "$m/$SUP/.gg-c2-63.2"
  # ---- commit: fiecare stare intermediară e funcțională; fără bless nu se schimbă nimic la pornire
  mv -f "$m/$CWP/.gg-c2-63.T" "$CT" || fail 'rename CoreWiFiTahoe'
  chflags noschg,nouchg,norestricted "$CW" 2>/dev/null; mv -f "$m/$CWP/.gg-c2-63.C" "$CW" || fail 'rename CoreWiFi'
  mv -f "$m/usr/lib/.gg-c2-63.L" "$CL" || fail 'rename corespotlight_compat'
  for p in 1:$D1 2:$D2; do chflags noschg,nouchg,norestricted "${p#*:}" 2>/dev/null; mv -f "$m/$SUP/.gg-c2-63.${p%%:*}" "${p#*:}" || fail "rename ${p#*:}"; done
  for f in "$CT" "$CW" "$CL" "$D1" "$D2"; do chflags restricted "$f" 2>/dev/null; done; sync; }
  WANT_CW=$CWC
fi
# ---- citire înapoi
[[ $(sha "$CW") == "$WANT_CW" ]] || fail 'citirea înapoi CoreWiFi diferă.'
H1=$(sha "$D1"); H2=$(sha "$D2"); HT=$([[ -f $CT ]] && sha "$CT" || echo -); HL=$([[ -f $CL ]] && sha "$CL" || echo -)
log "citit înapoi: CoreWiFi ${WANT_CW:0:16} · CoreWiFiTahoe ${HT:0:16} · compat ${HL:0:16} · corespotlightd ${H1:0:16} · managed ${H2:0:16} ✓"
bless --folder "$m/System/Library/CoreServices" --bootefi --create-snapshot >> "$LOG" 2>&1; brc=$?; log "bless rc=$brc"
fin; (( brc == 0 )) || die 'bless a eșuat: snapshotul nu e creat; Golden pornește ca înainte.'
diskutil mount readOnly -mountOptions nobrowse "$SYS" >/dev/null 2>&1; NEWS=$(rootto "$SYS"); diskutil unmount "$SYS" >/dev/null 2>&1
log "snapshot de pornire nou: ${NEWS:-niciunul}"; [[ -n $NEWS && $NEWS != "$OLDS" ]] || die 'snapshotul de pornire nu s-a schimbat.'
s=$(mktemp -d /private/var/tmp/gg-c2-63r.XXXXXX); mount_apfs -o rdonly,nobrowse -s "$NEWS" "/dev/$SYS" "$s" || die 'nu pot monta snapshotul nou read-only.'
ok=1; [[ $(sha "$s/$CWP/CoreWiFi") == "$WANT_CW" ]] || ok=0; [[ $(sha "$s/$SUP/corespotlightd") == "$H1" && $(sha "$s/$SUP/managedcorespotlightd") == "$H2" ]] || ok=0
if (( REV )); then [[ ! -e $s/$CWP/CoreWiFiTahoe.dylib && ! -e $s$LIB ]] || ok=0; else [[ $(sha "$s/$CWP/CoreWiFiTahoe.dylib") == "$HT" && $(sha "$s$LIB") == "$CSC" ]] || ok=0; fi
umount "$s"; rmdir "$s"; (( ok )) || die 'conținutul snapshotului nou diferă.'; log "în snapshotul nou $NEWS: toate cele 5 fișiere ✓"
(( REV )) && log 'GG_C2_63=REVERT' || log 'GG_C2_63=PASS (repornește în Golden)'
