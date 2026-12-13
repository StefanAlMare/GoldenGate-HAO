#!/bin/bash
# GG-SNAPSHOT-S14 r1 — tranzacția de sistem a S14 (garda AVC r2 înlocuiește r1 [ISS-034]; cache-urile HAO în usr/lib/hao/aot [ISS-076/073];
# avconferenced, libhao L10, K1n, r5i rămân), pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8–S13:
#   1. referința = snapshotul S13 0B3BFE8B (RootTo; GG-S13-Instalare 13.12 04:37; sistemul pornit acum pe MacBook), fixat aici; lanțul păstrat:
#      0B3BFE8B, 3DA267B4 (S12), 41290CA7 (S11), 84C69357 (S10), C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768,
#      F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: A  usr/lib/hao/libGGAVCGuard.dylib  r1 3ca93b44 -> r2 83589c26 (UUID 00A9B8D4; versiunea 1.0.0, cea cerută de LC_LOAD_DYLIB din
#                 avconferenced; sursa 512c2e68: grupul blobului prin conversia Apple +streamGroupIDFromStreamGroup:; comutator GGAVCGroupGuardOff)
#              O  usr/lib/hao/aot = cele 958 cache-uri HAO (3683 MB) ale libhao L10 (generația 0b960629), copiate de pe Data (/private/var/db/hao,
#                 doar citit) printr-o copie temporară pe iMac, fiecare verificat cu manifestul 791127ab. Directorul de sistem e citibil și de
#                 procesele cu sandbox (FaceTime, Telefon, Mail etc. nu pot citi Data: ISS-073). Exact setul manifestului: ce nu e în el se scoate.
#      avconferenced 0761d373 (din S13), libhao L10 752866dd, K1n a9e66d03, identitatea r5i 68cacc08, OBJC-GAP r1, symptomsd, libGGGap, Spotlight,
#      ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate. Data: doar citit (definițiile și sursa cache-urilor).
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data (doar citit), OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, libhao, K1, identitatea, avconferenced, macOS în afara
#   căii A și a dosarului usr/lib/hao/aot. Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN
#   · --verify · --rollback --approve RTOKEN (A ca în 0B3BFE8B = r1, usr/lib/hao/aot gol ca în 0B3BFE8B; snapshot nou). Niciun snapshot nu se șterge.
# Rapoarte Snap-S14--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S14/rapoarte/. Apelat de GG-ETAPA2/GG-S14-Instalare.command.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
umask 022
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
ARGS=("$@")
MODE=${1:-}; shift || true
APPROVE=""; MODS=""
while [[ $# -gt 0 ]]; do case "$1" in --approve) APPROVE=${2:-}; shift 2;; *) echo "argument necunoscut: $1"; exit 2;; esac; done
case "$MODE" in --selftest|--preflight|--apply|--verify|--rollback) ;; *) sed -n '2,18p' "$SELF" | sed 's/^# \{0,1\}//'; exit 2;; esac

# =====================================================================================================================
# PARTEA 1 — rulează în contul obișnuit: cere parola o dată, pornește lucrătorul ca root în fundal și afișează progresul.
# =====================================================================================================================
if [[ ${GG_WORKER:-} != 1 ]]; then
  [[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
  GD="$HOME/Desktop/Golden/GG-SNAPSHOT-S14"; RD="$GD/rapoarte"; mkdir -p "$RD"
  STAMP=$(date '+%Y%m%d-%H%M%S'); REPORT="$RD/Snap-S14${MODE}-$STAMP.txt"; : > "$REPORT"
  ts(){ date +%T; }
  echo "[$(ts)] GG-SNAPSHOT-S14 $MODE (garda AVC r2 înlocuiește r1 în libGGAVCGuard; cele 958 cache-uri HAO în usr/lib/hao/aot; avconferenced 0761d373, libhao L10, K1n, identitate r5i neschimbate; referința 0B3BFE8B = S13; OBJC-GAP, symptomsd, ingress, definiții, Cryptex neatinse; Data doar citit)"
  echo "[$(ts)] raport: $REPORT"
  case "$MODE" in
    --selftest)  echo "[$(ts)] etape: 0 payload (hash, Mach-O, codesign, exporturi, manifestul AOT, autotestul sincronizării AOT) · fără disc, nimic scris pe disc";;
    --preflight) echo "[$(ts)] etape: 0 payload · A disc · B referința (0B3BFE8B) + volum viu + Data (doar citire; cele 958 cache-uri față de manifest) + inventare · TOKEN (nimic scris pe disc)";;
    --apply)     echo "[$(ts)] etape: 0 payload · A disc · B referință + precondiții · C copia temporară a cache-urilor pe iMac, sistem (libGGAVCGuard r1 -> r2, cele 958 cache-uri în usr/lib/hao/aot) · D updatePreboot + bless · E verificare + dovadă";;
    --rollback)  echo "[$(ts)] etape: A disc · B referință · C libGGAVCGuard ca în 0B3BFE8B (r1), usr/lib/hao/aot ca în 0B3BFE8B (gol) · D updatePreboot + bless · E verificare";;
    --verify)    echo "[$(ts)] etape: A disc · B referință · E verificare (doar citire)";;
  esac
  sudo -v -p 'Parola de administrator (iMac), o singură dată: ' || { echo "[$(ts)] STOP: parola nu a fost acceptată"; exit 1; }
  ERRF=$(mktemp /tmp/gg-snap-s8.XXXXXX)
  sudo -n /usr/bin/env GG_WORKER=1 GG_HOME="$HOME" GG_USER="$(id -un)" GG_REPORT="$REPORT" /bin/bash "$SELF" "${ARGS[@]}" >"$ERRF" 2>&1 &
  SP=$!
  echo "[$(ts)] pornit (pid $SP); aștept prima linie (maximum 30 s)"
  ok=0; for i in $(seq 1 30); do sleep 1; grep -q '^VIATA_SNAP_S14' "$REPORT" 2>/dev/null && { ok=1; break; }; ps -p $SP >/dev/null 2>&1 || break; done
  if [[ $ok == 0 ]]; then
    echo "[$(ts)] STOP: testul de viață a eșuat (fără prima linie în 30 s). Nimic nu a fost scris pe disc."
    head -c 1500 "$ERRF" | sed 's/^/    /'; sudo -n /bin/kill -KILL $SP 2>/dev/null; rm -f "${ERRF:?}"; exit 1
  fi
  echo "[$(ts)] test de viață trecut"
  desc(){ ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r="$1" '{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && q!=1 && n<60){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}' \
          | awk '$5 !~ /(bash|sh|sleep|perl|ps|awk|sed|grep|tr|cut|wc|cat|tee|sudo|env|date|stat|xargs|sort|comm|diff)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'; }
  onint(){ echo; echo "[$(ts)] Ctrl-C: lucrătorul se oprește și compensează singur dacă scrierea a început; aștept finalul"; sudo -n /bin/kill -INT $SP 2>/dev/null; }
  trap onint INT
  n=0; t0=$(date +%s); last=$t0; lp=$t0; pas="(început)"
  while :; do
    c=$(wc -l < "$REPORT" | tr -d ' ')
    if [[ $c -gt $n ]]; then sed -n "$((n+1)),${c}p" "$REPORT"; pas=$(sed -n "${c}p" "$REPORT" | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); n=$c; last=$(date +%s); lp=$last; fi
    ps -p $SP >/dev/null 2>&1 || break
    now=$(date +%s)
    if (( now-last >= 30 && now-lp >= 30 )); then lp=$now
      echo "[$(ts)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: $(desc $SP | cut -c1-160) | load: $(sysctl -n vm.loadavg | tr -d '{}')"
    fi
    sleep 2
  done
  wait $SP 2>/dev/null; rc=$?
  c=$(wc -l < "$REPORT" | tr -d ' '); [[ $c -gt $n ]] && sed -n "$((n+1)),${c}p" "$REPORT"
  if ! grep -q '^\[[0-9:]*\] GG_SNAP_S14_SFARSIT' "$REPORT"; then
    echo "[$(ts)] STOP: procesul s-a oprit fără linia de final (rc=$rc). Ieșirea brută:"; tail -c 2000 "$ERRF" | sed 's/^/    /'
    echo "[$(ts)] NU porni MacBook-ul până nu trimiți raportul."
  fi
  rm -f "${ERRF:?}"
  echo; echo "Raport: $REPORT"; echo "Spune-mi „Gata”."
  exit $rc
fi

# =====================================================================================================================
# PARTEA 2 — lucrătorul (root). Scrie doar în raport; fiecare linie are ora în față.
# =====================================================================================================================
report=${GG_REPORT:?}
UH=${GG_HOME:-/var/root}; UN=${GG_USER:-root}
GD="$UH/Desktop/Golden/GG-SNAPSHOT-S14"; OUT="$GD/rapoarte"; mkdir -p "$OUT"
printf 'VIATA_SNAP_S14 %s pid %s\n' "$(/bin/date '+%F %T')" "$$" >> "$report"
log() { local l; while IFS= read -r l; do printf '[%s] %s\n' "$(/bin/date +%T)" "$l" >> "$report"; done <<< "$*"; }
logf() { local l; while IFS= read -r l; do printf '[%s] %s\n' "$(/bin/date +%T)" "$l" >> "$report"; done; }   # din pipe

VOL_NAME=GoldenGate-E-R6
REF_UUID=0B3BFE8B-BA2A-483B-9D04-17C16886CD20     # snapshotul S13 (instalat 13.12 04:37; sistemul pornit acum pe MacBook), RootTo acum
REF_SHORT=${REF_UUID:0:8}
KEEP_SNAPS="0B3BFE8B:S13 3DA267B4:S12 41290CA7:S11 84C69357:S10 C717523B:S9 77A5E856:S8 B5383CCA:S7 45D942CC:S6 852213D1:S5 79F146C4:S4 46BA8228:K1g CC484768:S3 F237AE10:S2 46C43500:R6C-R6E 473967BD:R5B 224990E0:R5-rollback-faza2 AC9DC9AB:R5-faza1 0EAC206B:R4 3E52E2F0:R3 90FEAB55:R1 BE08ECE5:inainte-de-R1"
CUR_LIBHAO=752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7; CUR_LIB_UUID=0B960629-8BE2-3460-8C17-19E2DEC3E8D9   # L10, instalat în S12
CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L10-752866dd.dylib"   # copia L10 de pe iMac (fixată de GG-S12-Instalare; doar informativ în S14)
# --- L: libhao L10 752866dd RĂMÂNE (din S12, doar verificat)
L_REL=usr/lib/hao/libhao.dylib; L_OLD=$CUR_LIBHAO
L_NEW=""
L_SRC=""
L_UUID_NEW=""
L_ID='@rpath/libhao.dylib'; L_ADD=""; L_REM=""; L_NAME=libhao-L10
# --- K: K1n a9e66d03 RĂMÂNE (din S10, doar verificat)
K_REL=usr/lib/hao/libGGKeplerFramebuffer.dylib; K_OLD=a9e66d03e495d7615e69c308544c03ff3bc62c03607486d414b8dec5befa4865
K_NEW=""
K_SRC=""
K_BASE=""
K_UUID_NEW=ACA15A8C-DD27-379D-86C7-189263697B8E
K_ID=/usr/lib/hao/libGGKeplerFramebuffer.dylib; K_ADD=""; K_NAME=K1n; K_BASE_NAME=K1n
# --- I: identitatea r5i 68cacc08 RĂMÂNE (doar verificată)
I_REL=usr/lib/hao/libhao_identity.dylib; I_OLD=68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32
I_NEW=""
I_SRC=""
I_ID='@rpath/libhao_identity.dylib'; I_NEXP=22; I_NAME=identitate-r5i
# --- M: rootul adaptorului: ABSENT și rămâne absent (adaptorul e doar în cache-ul Cryptex)
M_REL=usr/lib/hao/libGGMetalABI.dylib; M_OLD=""   # sha() al unui fișier lipsă = ""
M_NEW=""
M_SRC=""
M_ID=/usr/lib/hao/libGGMetalABI.dylib; M_NAME=root-adaptor-absent
# --- X: OBJC-GAP r1, S: symptomsd 6acdb231, Y: legătura libGGGap (toate din S4); C, D: Spotlight = starea R5B — neschimbate, doar verificate
SUPP=System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support
X_REL=usr/lib/hao/libGGX86ObjCGap.dylib; X_OLD=e047a436ef162c13d9b6a9f1b4e2b08f460b179e4ebf6d7e5e21ed97ed2599fd; X_NEW=""; X_SRC=""; X_ID=/usr/lib/hao/libGGX86ObjCGap.dylib; X_NAME=objc-gap-r1
C_REL=$SUPP/corespotlightd; C_OLD=3857afa5c024e2d1d72e4bd9820bda15d49bf290980e9f8c8aeeefbe28433da4; C_NEW=""; C_SRC=""; C_ID=-; C_NAME=corespotlightd+gap
D_REL=$SUPP/managedcorespotlightd; D_OLD=f9915e296d8590f768b919eb6fdad42d2b6e705649bf560d68d41072efb3a2f8; D_NEW=""; D_SRC=""; D_ID=-; D_NAME=managedcorespotlightd+gap
S_REL=usr/libexec/symptomsd; S_OLD=6acdb231595c2061adb3878fd0490faa4681deea1d303dfa90f03c37441f76d0; S_NEW=""; S_SRC=""; S_ID=-; S_NAME=symptomsd+gap
Y_REL=usr/lib/hao/libGGGap.dylib; Y_OLD=$X_OLD; Y_NEW=""; Y_LINK=libGGX86ObjCGap.dylib; Y_NAME=libGGGap-legatura   # sha() urmează legătura: = OBJC-GAP r1
# --- A: garda AVC r1 3ca93b44 (din S13) -> r2 (GG-HAO-AVC-GROUPGUARD, sursa gg_avc_groupguard.c 512c2e68, versiunea 1.0.0); calificată de GG-S14-Pregatire
A_REL=usr/lib/hao/libGGAVCGuard.dylib; A_OLD=3ca93b44964e77159f37b73b4cf1b6b67ada6dada4c922ba0e53b9a75f9e2fc9   # r1, UUID E5BD6321-38D0-3E8C-A9FA-3AAFD0DEAF11
A_NEW=83589c2603617a0f19304c3b629fb83f7db7749d0908dffae23e1be24934d171   # FIXAT: GG_GAVC_BUILD (S14-Pregatire-20261213-182053.txt)
A_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libGGAVCGuard-83589c26.dylib"   # copie fixată (o face GG-S14-Instalare din ieșirea pregătirii)
A_UUID_NEW=00A9B8D4-A5E2-304A-A3A0-99AA68280700; A_ID=/usr/lib/hao/libGGAVCGuard.dylib; A_NAME=garda-avc-r2
A_EXP="_gg_avc_guard_omit_group _gg_avc_guard_state"
# --- V: avconferenced 0761d373 (Apple 3c6e0c08 + LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib, din S13) RĂMÂNE: doar verificat
V_REL=usr/libexec/avconferenced; V_OLD=0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36
V_NEW=""
V_SRC=""
V_ID=-; V_NAME=avconferenced+garda-avc
K_FT=6; I_FT=6; M_FT=6; X_FT=6; C_FT=2; D_FT=2; L_FT=6; S_FT=2; A_FT=6; V_FT=2      # tipul Mach-O al feliei x86_64: 6 dylib, 2 executabil
C_LIBADD=""; D_LIBADD=""
K_LIBADD=""; I_LIBADD=""; M_LIBADD=""; X_LIBADD=""; L_LIBADD=""; S_LIBADD=""; A_LIBADD=""; V_LIBADD=""
ALLX="K I M X C D L S Y A V"
MODS=""; [[ -n $K_NEW ]] && MODS="K"; [[ -n $I_NEW ]] && MODS="${MODS:+$MODS }I"   # S14: nu (K1n, r5i rămân)
[[ -n $L_NEW ]] && MODS="${MODS:+$MODS }L"                                        # S14: nu (libhao L10 rămâne)
[[ -n $A_NEW ]] && MODS="${MODS:+$MODS }A"                                        # S14: garda AVC r2 (doar A; V rămâne, verificat)
[[ -n $V_NEW ]] && MODS="${MODS:+$MODS }V"                                        # S14: nu (avconferenced 0761d373 rămâne)
[[ -n $X_NEW && -n $S_NEW ]] && MODS="${MODS:+$MODS }X S"                          # S8: nu
mv_() { local v="${1}_$2"; printf '%s' "${!v}"; }     # mv_ K REL
SYSF=""; for x in $MODS; do SYSF="${SYSF:+$SYSF }$(mv_ $x REL)"; done; [[ " $MODS " == *" S "* ]] && SYSF="$SYSF $Y_REL"   # Y: legătură, fără payload
news() { local x o=""; for x in $MODS; do o="$o$(mv_ $x NEW):"; done; printf '%s' "$o"; }
CUR_IDENT=$I_OLD
# --- O: copia de sistem a cache-urilor HAO (AOT v10) ale libhao L10 în usr/lib/hao/aot (GG-ISS-076/073; decizia proprietar 13.12 18:05)
#     HAO caută întâi în usr/lib/hao/aot (HAO_AOT_SYS_RO_DIR, aot_policy.c), apoi în /private/var/db/hao; sandbox-ul aplicațiilor permite /usr/lib.
O_DIR=usr/lib/hao/aot
O_MAN_SHA=791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12   # FIXAT: GG_AOT_MANIFEST (S14-Pregatire-20261213-182053.txt)
O_MAN="$UH/Desktop/Golden/GG-ETAPA2/build/GG-S14-AOT-manifest-791127ab.txt"   # copie fixată (o face GG-S14-Instalare din GG-S14-AOT-manifest-20261213-182053.txt)
O_N=958; O_BYTES=3862394407; O_GEN=0b9606298be234608c1719e2dec3e8d9   # generația = LC_UUID libhao L10 (fără cratime), ca în auto-aot.done
O_REF_N=0                      # usr/lib/hao/aot în referința S13: gol
O_SRC_REL=private/var/db/hao   # sursa: volumul Data al discului E (doar citit)
# --- neschimbate, verificate: ingress R4 și definițiile R4 de pe Data
G_REL=usr/lib/hao/libGGMetalABIIngress.dylib; G_SHA=c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701
DREL="Library/Application Support/hao/definitions"
DEFS_CUR_V=4; DEFS_CUR_SHA=577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36
DEFS_PREV_V=3; DEFS_PREV_SHA=9560842e132c516cab270c17540f289b64e0e36984241c1db9dda0942468b9a7
# --- if/: cele 9 unități SNAPSHOT-R1 rămân neschimbate
REL_IF=usr/lib/hao/if
IF_OLD_SHA='62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a  0ce597f8a4db3f90a7248147a168bd48
6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2  3825ddec72013b968fe9ab77c58742cf
5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875  49108603ba403392aba48e7815296603
c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81  54f671eeb22d3f02930c2cc027116e14
1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a  710e7a8a45ae3a1ead5fbaac223c3dee
50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d  a56d71461c963bb99fe47fa8b6a66c69
1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be  e6ffda98360b399e801cfb42cba208d6
de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76  swift.thunks
c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572  e87ba82e89d6375fa93b64bde904a68d'
NOLD=9

CK="$OUT/checkpoint"; mkdir -p "$CK"; PAYD="$OUT/checkpoint/payload"
TMPD=$(/usr/bin/mktemp -d /private/tmp/gg-snap8.XXXXXX)
SH_OLD="$TMPD/if-old.sha256"
LIVEDEV=""; RODEVS=()
TX=none; COMP_DONE=0; PB_BY_US=0; PBDEV=""; PBMP=""; PBG=""; PBGNAME=""; efisha=""; efi=""; DEV=""; mpt=""; vuuid=""; REF=""; STAGE=none; sm=""; REFSNAP=""; REFNAME=""
DDEV=""; DMP=""; DMP_PRIV=0; DMP_MODE=""; DOWN=0; cont=""; RCPT_REL=""; DATA_TOUCHED=0; SYS_TOUCHED=0
fin_line() { log "GG_SNAP_S14_SFARSIT $1"; }
fin() { /usr/sbin/chown -R "$UN" "$OUT" 2>/dev/null; [[ -f $GD/GG-S14-tranzactie.json ]] && /usr/sbin/chown "$UN" "$GD/GG-S14-tranzactie.json" 2>/dev/null; }
cleanup() {
  [[ -f $TMPD/mounts ]] && while read -r m; do [[ -n $m && -d $m ]] && /sbin/umount "$m" >/dev/null 2>&1; done < "$TMPD/mounts"
  [[ -n $LIVEDEV ]] && /usr/sbin/diskutil unmount "$LIVEDEV" >/dev/null 2>&1
  for d in "${RODEVS[@]:-}"; do [[ -n $d ]] && /usr/sbin/diskutil unmount "$d" >/dev/null 2>&1; done
  [[ ${PB_BY_US:-0} == 1 && -n ${PBDEV:-} ]] && /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1
  /bin/rm -rf "${TMPD:?}"
}

# ---- pași cu limită reală (pulsul îl afișează partea 1; aici doar oprirea la depășire). NU pentru funcții care setează variabile. ----
killtree() { local p=$1 kids k; kids=$(/bin/ps -axo pid=,ppid= | /usr/bin/awk -v r="$p" '$2==r{print $1}'); for k in $kids; do killtree "$k"; done; /bin/kill -TERM "$p" 2>/dev/null; }
step() {  # LIMITĂ_S DESCRIERE comandă... — rulează în fundal; peste limită oprește tot arborele și întoarce 124
  local lim=$1 d=$2 s k rc now; shift 2
  s=$(/bin/date +%s); log "  ▸ $d (limită $((lim/60)) min $((lim%60)) s)"
  "$@" & k=$!
  while /bin/kill -0 $k 2>/dev/null; do /bin/sleep 1; now=$(/bin/date +%s)
    if (( now-s >= lim )); then killtree $k; /bin/sleep 2; /bin/kill -KILL $k 2>/dev/null; wait $k 2>/dev/null; log "  ✗ $d: limita depășită ($lim s), oprit"; return 124; fi
  done
  wait $k; rc=$?
  log "  ◂ $d: $([[ $rc == 0 ]] && echo gata || echo "rc=$rc") în $(( $(/bin/date +%s)-s )) s"; return $rc
}

bdisk() { printf '%s' "$1" | /usr/bin/sed -E 's/^(disk[0-9]+).*/\1/'; }
sha() { /usr/bin/shasum -a 256 "$1" 2>/dev/null | /usr/bin/awk '{print $1}'; }
snaps() { /usr/sbin/diskutil apfs listSnapshots "$1" 2>/dev/null | /usr/bin/awk '/^\+-- /{u=$2} /Name:/{n=$NF} /XID:/{x=$0; sub(/.*XID: */,"",x); sub(/[^0-9].*/,"",x); print u "|" n "|" x}'; }
mnt_snap() {  # DEV NUME -> mountpoint (doar citire)
  local m; m=$(/usr/bin/mktemp -d /private/tmp/gg-snapm.XXXXXX) || return 1
  /sbin/mount_apfs -o rdonly,nobrowse -s "$2" "/dev/$1" "$m" >/dev/null 2>&1 || { /bin/rmdir "${m:?}"; return 1; }
  echo "$m" >> "$TMPD/mounts"; echo "$m"
}
meta_tree() {  # MOUNT FIȘIER_IEȘIRE: cale, tip, mărime, mtime, mod, uid:gid (fără conținut)
  ( cd "$1" && /usr/bin/find . -xdev \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g' 2>/dev/null | /usr/bin/sort ) > "$2"
  [[ -s $2 ]]
}
attr_sig() {  # CALE -> mod, proprietar:grup, flags, ACL, xattr (fără mărime/mtime)
  local p=$1 n
  /usr/bin/stat -f 'mod=%Sp uid:gid=%u:%g flags=%Sf' "$p" 2>/dev/null | /usr/bin/sed -E 's/compressed,?//; s/restricted,?//; s/,$//; s/flags=$/flags=-/'
  /bin/ls -ldeO "$p" 2>/dev/null | /usr/bin/grep -E '^ [0-9]+: ' | /usr/bin/sed 's/^/acl /'
  /usr/bin/xattr "$p" 2>/dev/null | /usr/bin/sort | while read -r n; do
    printf 'xattr %s %s\n' "$n" "$(/usr/bin/xattr -px "$n" "$p" 2>/dev/null | /usr/bin/tr -d ' \n' | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-16)"
  done
}
copy_attrs() {  # SURSĂ DESTINAȚIE: proprietar, mod, xattr, flags (flags la urmă)
  local s=$1 d=$2 n v f
  /usr/sbin/chown "$(/usr/bin/stat -f '%u:%g' "$s")" "$d" || return 1
  /bin/chmod "$(/usr/bin/stat -f '%Lp' "$s")" "$d" || return 1
  /usr/bin/xattr -c "$d" 2>/dev/null
  /usr/bin/xattr "$s" 2>/dev/null | while read -r n; do
    v=$(/usr/bin/xattr -px "$n" "$s" | /usr/bin/tr -d ' \n'); /usr/bin/xattr -wx "$n" "$v" "$d" || exit 1
  done || return 1
  # compressed nu se pune niciodată cu chflags (ar marca drept comprimat un fișier necomprimat); restricted se pune separat (rflag)
  f=$(/usr/bin/stat -f '%Sf' "$s" | /usr/bin/sed -E 's/(^|,)(compressed|restricted)//g; s/^,//')
  [[ -z $f || $f == - ]] || /usr/bin/chflags "$f" "$d" || return 1
  return 0
}
rflag() {  # SURSĂ ȚINTĂ: pune restricted pe țintă dacă sursa îl are (cum face rețeta 12); informativ dacă SIP-ul iMac-ului refuză
  /usr/bin/stat -f '%Sf' "$1" 2>/dev/null | /usr/bin/grep -q restricted || return 0
  if /usr/bin/chflags restricted "$2" 2>/dev/null; then log "    restricted pus la loc: ${2#"$mpt"/}"
  else log "    restricted nu se poate pune de pe iMac: ${2#"$mpt"/} (informativ; sistemul pornește din snapshot doar-citire)"; fi
  return 0
}
hao_sigs() {  # MONTARE -> semnăturile de atribute ale /usr/lib/hao și ale fiecărei intrări
  local m=$1 p
  echo '[usr/lib/hao]'; attr_sig "$m/usr/lib/hao"
  /usr/bin/find "$m/usr/lib/hao" -mindepth 1 2>/dev/null | /usr/bin/sort | while IFS= read -r p; do echo "[${p#"$m"/}]"; attr_sig "$p"; done
}
tree_inv() {  # DIR PREFIX -> .meta, .sha (<512 MB), .big (≥512 MB: mărime|mtime|cale)
  ( cd "$1" && /usr/bin/find . \( -type f -o -type l -o -type d \) -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%N|%HT|%z|%Sp|%u:%g|%Sf' 2>/dev/null | /usr/bin/sort ) > "$2.meta"
  ( cd "$1" && /usr/bin/find . -type f -size -512M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 ) > "$2.sha"
  ( cd "$1" && /usr/bin/find . -type f -size +511M -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%z|%m|%N' 2>/dev/null | /usr/bin/sort ) > "$2.big"
}
tree_cmp() {
  local r=0
  /usr/bin/diff "$1.meta" "$2.meta" > "$TMPD/tc.meta" || r=1
  /usr/bin/diff "$1.sha" "$2.sha" > "$TMPD/tc.sha" || r=1
  /usr/bin/diff "$1.big" "$2.big" >> "$TMPD/tc.sha" || r=1
  return $r
}
mech_attr() {  # autotest: copy_attrs + attr_sig (mod, xattr, flags) pe fișiere sintetice
  local w s d rc=0; w=$(/usr/bin/mktemp -d /private/tmp/gg-snapmech.XXXXXX) || return 1; s="$w/s"; d="$w/t"
  printf 'x' > "$s"; /bin/chmod 755 "$s"; /usr/bin/xattr -w com.gg.test uno "$s"; /usr/bin/chflags hidden "$s"; printf 'y' > "$d"
  copy_attrs "$s" "$d" || rc=1
  [[ "$(attr_sig "$s")" == "$(attr_sig "$d")" ]] || rc=1
  /usr/bin/chflags nohidden "$s" "$d" 2>/dev/null; /bin/rm -rf "${w:?}"; return $rc
}
pb_mp() { PBMP=$(/usr/sbin/diskutil info "$PBDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); }
pb_mount() {
  pb_mp; if [[ -z $PBMP || ! -d $PBMP ]]; then /usr/sbin/diskutil mount readOnly "$PBDEV" >/dev/null 2>&1 && PB_BY_US=1; pb_mp; fi
  [[ -n $PBMP && -d $PBMP ]] && { [[ -z $PBGNAME ]] || PBG="$PBMP/$PBGNAME"; }
}
pb_release() { if [[ $PB_BY_US == 1 ]]; then /usr/sbin/diskutil unmount "$PBDEV" >/dev/null 2>&1; PB_BY_US=0; PBMP=""; fi; return 0; }
pb_group() {
  local d b cands=() near pick=() c
  for d in "$PBMP"/*/; do b=$(/usr/bin/basename "$d"); [[ $b =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$ ]] && cands+=("$b"); done
  near=$(/usr/sbin/diskutil apfs listVolumeGroups 2>/dev/null | /usr/bin/grep -i -B12 -A12 "$vuuid")
  for c in "${cands[@]:-}"; do [[ -n $c ]] || continue
    if [[ $(printf "%s" "$c" | /usr/bin/tr a-f A-F) == "$(printf "%s" "$vuuid" | /usr/bin/tr a-f A-F)" ]] || printf '%s\n' "$near" | /usr/bin/grep -qi "$c"; then pick+=("$c"); fi
  done
  if [[ ${#pick[@]} == 0 && ${#cands[@]} == 1 ]]; then pick=("${cands[0]}"); fi
  [[ ${#pick[@]} == 1 ]] || { log "  grupul Preboot nu e determinabil (potriviri: ${pick[*]:-0})"; return 1; }
  PBGNAME=${pick[0]}; PBG="$PBMP/$PBGNAME"; [[ -d $PBG ]]
}
oc_list() {
  /usr/bin/grep -iE '(oclp|opencore|dortania|patcher|(^|[/_. -])psp([/_. -]|$))' "$1" | /usr/bin/grep -F '|Regular File|' | /usr/bin/awk -F'|' '$3+0<209715200{print $1}' | /usr/bin/grep -v '^\./usr/lib/hao' | /usr/bin/sort | /usr/bin/head -20000
}
oc_hash() {  # MONTARE LISTA IEȘIRE
  ( cd "$1" && /usr/bin/tr '\n' '\0' < "$2" | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/grep -v '^e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  -$' | /usr/bin/sort -k2 ) > "$3"
}
jrn() { printf '%s %s\n' "$(/bin/date '+%T')" "$*" >> "$CK/journal.txt"; printf '%s\n' "$1" > "$CK/stare.txt"; }
rootto() {
  /usr/sbin/diskutil apfs listSnapshots -plist "$1" > "$TMPD/ls.plist" 2>&1
  /usr/bin/plutil -p "$TMPD/ls.plist" 2>/dev/null | /usr/bin/awk '/"RootTo"/{r=$3} /"SnapshotUUID"/{u=$3; gsub(/"/,"",u); print u "|" (r==""?"false":r); r=""}'
}
up() { printf '%s' "$1" | /usr/bin/tr a-f A-F; }
nfiles() { /bin/ls -A "$1" 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' '; }
refif_ok() {  # MOUNT -> 0 dacă if/ are exact cele 9 fișiere SNAPSHOT-R1 cu hash-urile lor
  local d="$1/$REL_IF"
  [[ -d $d ]] || return 1
  ( cd "$d" && /usr/bin/shasum -a 256 -c "$SH_OLD" >/dev/null 2>&1 ) || return 1
  [[ $(nfiles "$d") == "$NOLD" ]]
}
old_of() { local x; for x in $ALLX; do [[ $1 == "$(mv_ $x REL)" ]] && { mv_ $x OLD; echo; }; done; }
new_of() { local x; for x in $ALLX; do [[ $1 == "$(mv_ $x REL)" ]] && { mv_ $x NEW; echo; }; done; }
pay_of() { echo "$PAYD/$(/usr/bin/basename "$1")"; }
attr_src() { if [[ -n $(old_of "$1") ]]; then echo "$sm/$1"; else echo "$sm/$L_REL"; fi; }   # fișier nou: atribute ca libhao.dylib

# ---- Mach-O (perl, fără otool): arhitectură, LC_UUID, bibliotecile încărcate ----
/bin/cat > "$TMPD/macho.pl" <<'PL'
use strict; my $f=shift; open my $h,'<:raw',$f or die "open\n"; local $/; my $d=<$h>; close $h; my $off=0;
if (unpack('N',substr($d,0,4))==0xcafebabe){ my $n=unpack('N',substr($d,4,4)); my $ok;
  for my $i (0..$n-1){ my ($ct,$cs,$o)=unpack('N3',substr($d,8+20*$i,12)); if($ct==0x01000007){$off=$o;$ok=1;last} } die "fără felie x86_64\n" unless $ok; }
elsif (unpack('N',substr($d,0,4))==0xcafebabf){ my $n=unpack('N',substr($d,4,4)); my $ok;   # fat64: fat_arch_64 = 32 B
  for my $i (0..$n-1){ my ($ct,$cs,$hi,$lo)=unpack('N4',substr($d,8+32*$i,16)); if($ct==0x01000007){$off=$hi*4294967296+$lo;$ok=1;last} } die "fără felie x86_64\n" unless $ok; }
die "nu e Mach-O 64\n" unless unpack('V',substr($d,$off,4))==0xfeedfacf;
my ($ct,$cst,$ft,$nc)=unpack('V4',substr($d,$off+4,16)); my $p=$off+32; my ($uuid,$id,@l)=('-','-');
for (1..$nc){ my ($cmd,$cs)=unpack('V2',substr($d,$p,8)); last unless $cs;
  if($cmd==0x1b){ $uuid=uc unpack('H*',substr($d,$p+8,16)); $uuid=~s/^(.{8})(.{4})(.{4})(.{4})(.{12})$/$1-$2-$3-$4-$5/; }
  elsif($cmd==0xc||$cmd==0xd||$cmd==0x80000018||$cmd==0x8000001f||$cmd==0x80000023||$cmd==0x20){ my $no=unpack('V',substr($d,$p+8,4)); my $s=substr($d,$p+$no,$cs-$no); $s=~s/\0.*//s; if($cmd==0xd){$id=$s}else{push @l,$s} }
  $p+=$cs; }
printf "cpu=%s filetype=%d uuid=%s id=%s\n", ($ct==0x01000007?'x86_64':sprintf('0x%x',$ct)), $ft, $uuid, $id; print "lib $_\n" for sort @l;
PL
macho() { /usr/bin/perl "$TMPD/macho.pl" "$1" 2>&1; }

# ---- Data: montat cu proprietarii respectați (altfel montare privată), demontat cât timp se scrie volumul de sistem ----
data_dev() { DDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Data\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1); }
data_mp() { /usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'; }
own_ok() { [[ $(/usr/bin/stat -f '%u:%g' "$1/private/var/db" 2>/dev/null) == 0:0 ]]; }
is_ro() { /sbin/mount | /usr/bin/grep -F " on $1 (" | /usr/bin/grep -q 'read-only'; }
data_release() { if [[ $DMP_PRIV == 1 && -n $DMP ]]; then /sbin/umount "$DMP" >/dev/null 2>&1 && /bin/rmdir "$DMP" 2>/dev/null; fi; DMP_PRIV=0; DMP=""; DMP_MODE=""; return 0; }
data_attach() {  # ro|rw -> DMP
  local want=$1 m
  data_dev; [[ -n $DDEV ]] || { log '  volumul Data al discului E nu e găsit'; return 1; }
  if [[ $DMP_PRIV == 1 && -n $DMP ]]; then
    [[ $want == ro || $DMP_MODE == rw ]] && return 0
    data_release
  fi
  m=$(data_mp)
  if [[ -n $m && -d $m ]]; then
    if own_ok "$m"; then
      if [[ $want == rw ]] && is_ro "$m"; then /sbin/mount -uw "$m" >/dev/null 2>&1 || { log "  nu pot remonta Data cu scriere ($m)"; return 1; }; fi
      DMP=$m; DMP_PRIV=0; DMP_MODE=$want; return 0
    fi
    log "  Data e montat în $m fără proprietari respectați: îl demontez și îl montez privat"
    /usr/sbin/diskutil unmount "$DDEV" >/dev/null 2>&1 || { log '  nu pot demonta Data (folosit? închide Finder/Terminal din el)'; return 1; }
    DOWN=1
  fi
  m=$(/usr/bin/mktemp -d /private/tmp/gg-data.XXXXXX) || return 1
  if [[ $want == ro ]]; then /sbin/mount_apfs -o rdonly,nobrowse "/dev/$DDEV" "$m" >/dev/null 2>&1; else /sbin/mount_apfs -o nobrowse "/dev/$DDEV" "$m" >/dev/null 2>&1; fi \
    || { /bin/rmdir "$m"; log "  nu pot monta Data /dev/$DDEV (dacă e criptat: deblochează-l în Utilitar Disc, apoi reia)"; return 1; }
  DMP=$m; DMP_PRIV=1; DMP_MODE=$want
  own_ok "$DMP" || { log '  Data montat, dar proprietarii nu sunt respectați (private/var/db nu e 0:0)'; data_release; return 1; }
  return 0
}
data_down() {  # demontează Data și verifică faptul că nicio cale firmlink nu mai duce în alt volum
  local m d0 f p
  data_dev; [[ -n $DDEV ]] || { log '  volumul Data nu e găsit în container (nimic de demontat)'; return 0; }
  data_release
  m=$(data_mp)
  if [[ -n $m ]]; then /usr/sbin/diskutil unmount "$DDEV" >/dev/null 2>&1 || { log "  nu pot demonta Data /dev/$DDEV (folosit? închide Finder/Terminal din el)"; return 1; }; DOWN=1; fi
  log "  Data /dev/$DDEV demontat cât timp se lucrează pe volumul de sistem ✓"
  d0=$(/usr/bin/stat -f %d "$mpt")
  for f in $( { /usr/bin/awk -F'\t' '{print $1}' "$mpt/usr/share/firmlinks" 2>/dev/null; echo /private/var; echo /private/var/db; } | /usr/bin/sort -u); do
    p="$mpt$f"; [[ -e $p ]] || continue
    [[ $(/usr/bin/stat -f %d "$p") == "$d0" ]] || { log "  $f duce încă în alt volum ✗"; return 1; }
  done
  log '  firmlink-uri: toate rămân în volumul de sistem ✓'
}
data_up() {
  [[ $DOWN == 1 && -n $DDEV ]] || return 0
  /usr/sbin/diskutil mount "$DDEV" >/dev/null 2>&1 && { DOWN=0; log "  Data /dev/$DDEV remontat (cum era) ✓"; return 0; }
  log "  nu pot remonta Data /dev/$DDEV ✗"; return 1
}

# ---- Data: faza 1 doar citește definițiile (26B131-4 rămâne activă); AOT neatins (cheia AOT = LC_UUID-ul libhao + identitatea
#      codului oaspete, hao-runtime e0422273 include/hao/aot.h v10; libhao_identity.dylib nu intră în cheie).
defs_vmax() { /bin/ls "$1" 2>/dev/null | /usr/bin/grep -E '^26B131-[0-9]+\.haodefs$' | /usr/bin/sed -E 's/^26B131-([0-9]+)\.haodefs$/\1/' | /usr/bin/sort -n | /usr/bin/tail -1; }
# ---- exporturi (nm din Command Line Tools; dacă lipsește: NOT_VERIFIED, nu PASS) ----
exps() { /usr/bin/nm -gU "$1" 2>/dev/null | /usr/bin/awk 'NF>=3{print $NF}' | /usr/bin/sort -u; }
exp_k_check() {  # K1h = exporturile K1g + exact cele 3 din K_ADD
  local add rem want
  rem=$(/usr/bin/comm -23 "$1" "$2" | /usr/bin/grep -c .)
  add=$(/usr/bin/comm -13 "$1" "$2" | /usr/bin/tr '\n' ' ' | /usr/bin/sed 's/ *$//')
  want=$(printf '%s\n' $K_ADD | /usr/bin/sort | /usr/bin/tr '\n' ' ' | /usr/bin/sed 's/ *$//')
  [[ $rem == 0 ]] || { log "  $K_NAME: lipsesc $rem exporturi ale $K_BASE_NAME ✗"; return 1; }
  [[ $add == "$want" ]] || { log "  $K_NAME: exporturi noi [$add], așteptate exact [$want] ✗"; return 1; }
  log "  $K_NAME: cele $(/usr/bin/grep -c . "$1") exporturi ale $K_BASE_NAME păstrate + $(printf '%s\n' $K_ADD | /usr/bin/grep -c .) noi ($add) ✓"
}
exp_l_check() {  # libhao nou = exporturile libhao de acum (CUR_LIBHAO) − exact L_REM + exact L_ADD
  local add rem
  rem=$(/usr/bin/comm -23 "$1" "$2" | /usr/bin/tr '\n' ' ' | /usr/bin/sed 's/ *$//')
  add=$(/usr/bin/comm -13 "$1" "$2" | /usr/bin/tr '\n' ' ' | /usr/bin/sed 's/ *$//')
  [[ $rem == "$L_REM" ]] || { log "  $L_NAME: exporturi scoase [$rem], așteptat exact [$L_REM] ✗"; return 1; }
  [[ $add == "$L_ADD" ]] || { log "  $L_NAME: exporturi noi [$add], așteptat exact [$L_ADD] ✗"; return 1; }
  log "  $L_NAME: exporturile libhao ${CUR_LIBHAO:0:8} păstrate ($(/usr/bin/comm -12 "$1" "$2" | /usr/bin/grep -c .)), scoase: [$rem], noi: [$add] (L10: exporturi identice cu L9) ✓"
}
efi_check() {  # EFI = domeniul proprietarului (decizia proprietar 08.12 15:10): doar informativ, nu blochează și nu intră în TOKEN
  local e2
  if [[ -z ${efisha:-} ]]; then log '  EFI (informativ): necitit la început; tranzacția nu scrie în EFI'; return 0; fi
  e2=$(/usr/bin/shasum -a 256 "/dev/r$efi" 2>/dev/null | /usr/bin/awk '{print $1}')
  log "  EFI (informativ, al proprietarului): ${efisha:0:8} înainte, ${e2:-necitit} acum; tranzacția nu scrie în EFI"; return 0
}

# ---- sistem: 2 fișiere în /usr/lib/hao ----
put_new() {  # REL: temporar în usr/lib/hao, conținut din payload, atribute ca în referință, verificat, mv
  local rel=$1 src want tgt="$mpt/$1" t
  src=$(pay_of "$rel"); want=$(new_of "$rel")
  t=$(/usr/bin/mktemp "$mpt/usr/lib/hao/.gg-xc-XXXXXX") || return 1
  SYS_TOUCHED=1
  /bin/cat "$src" > "$t" && copy_attrs "$(attr_src "$rel")" "$t" || { /bin/rm -f "${t:?}"; log "  nu pot scrie temporarul pentru $rel"; return 1; }
  [[ $(sha "$t") == "$want" && "$(attr_sig "$t")" == "$(attr_sig "$(attr_src "$rel")")" ]] || { /bin/rm -f "${t:?}"; log "  temporarul pentru $rel nu e corect"; return 1; }
  [[ -e $tgt ]] && /usr/bin/chflags norestricted "$tgt" 2>/dev/null
  /bin/mv -f "$t" "$tgt" || { /bin/rm -f "${t:?}"; log "  nu pot înlocui $rel (mv refuzat)"; return 1; }
  /bin/sync; [[ $(sha "$tgt") == "$want" ]] && log "  scris: $rel = ${want:0:12}" && rflag "$(attr_src "$rel")" "$tgt"
}
swap_from_ref() {  # MOUNT REL REFMOUNT : înlocuire atomică din referință (conținut + atribute)
  local m=$1 rel=$2 ref=$3/$2 t target="$1/$2"
  [[ -f $ref && -f $target ]] || { log "  lipsește $rel"; return 1; }
  [[ $(sha "$target") == "$(sha "$ref")" && "$(attr_sig "$target")" == "$(attr_sig "$ref")" ]] && { log "  deja ca în referință: $rel"; return 0; }
  t=$(/usr/bin/mktemp "$(/usr/bin/dirname "$target")/.gg-xc-XXXXXX") || return 1
  /bin/cat "$ref" > "$t" && copy_attrs "$ref" "$t" || { /bin/rm -f "${t:?}"; return 1; }
  [[ $(sha "$t") == "$(sha "$ref")" && "$(attr_sig "$t")" == "$(attr_sig "$ref")" ]] || { /bin/rm -f "${t:?}"; return 1; }
  /usr/bin/chflags norestricted "$target" 2>/dev/null
  /bin/mv -f "$t" "$target" || { /bin/rm -f "${t:?}"; return 1; }
  /bin/sync
  [[ $(sha "$target") == "$(sha "$ref")" ]] || return 1
  log "  restaurat din referință: $rel"; rflag "$ref" "$target"; return 0
}
remove_new() {  # MOUNT REL: fișierul nou (absent în referință) scos
  local target="$1/$2"
  [[ -e $target || -L $target ]] || { log "  deja absent, ca în referință: $2"; return 0; }
  /usr/bin/chflags -h 0 "$target" 2>/dev/null; /bin/rm -f "$target"; /bin/sync
  [[ ! -e $target ]] && { log "  scos (absent în referință): $2"; return 0; }; return 1
}
put_link() {  # Y: legătura simbolică nouă (relativă, în același dosar), proprietar root:wheel
  local tgt="$mpt/$Y_REL"
  [[ -e $tgt || -L $tgt ]] && { log "  $Y_REL există deja (în referință lipsea)"; return 1; }
  SYS_TOUCHED=1
  /bin/ln -s "$Y_LINK" "$tgt" && /usr/sbin/chown -h 0:0 "$tgt" || { log "  nu pot crea $Y_REL"; return 1; }
  /bin/sync
  [[ -L $tgt && $(/usr/bin/readlink "$tgt") == "$Y_LINK" && $(sha "$tgt") == "$Y_NEW" ]] || { log "  $Y_REL: țintă sau conținut greșit"; return 1; }
  log "  scris: $Y_REL -> $Y_LINK (legătură simbolică; aceeași imagine ${Y_NEW:0:12})"
}
# ---- O: cache-urile HAO în usr/lib/hao/aot = exact setul manifestului (fără resturi); sursa: Data (doar citit), printr-o copie temporară pe iMac ----
alog() { [[ ${AOT_Q:-0} == 1 ]] || log "$@"; }
alogf() { if [[ ${AOT_Q:-0} == 1 ]]; then /bin/cat > /dev/null; else logf; fi; }
aot_man_parse() {  # MANIFEST IEȘIRE: „sha mărime nume” pe linie, validat (generația din antet, număr, nume unice, suma mărimilor)
  /usr/bin/grep -qx "# generatie libhao $O_GEN; fisiere $O_N; octeti $O_BYTES" "$1" || { log "  antetul manifestului nu e: generația libhao $O_GEN, $O_N fișiere, $O_BYTES octeți"; return 1; }
  [[ $(/usr/bin/grep -v '^#' "$1" | /usr/bin/grep -c -v -E '^[0-9a-f]{64}  [0-9]+  [0-9a-f]{32}\.aot$') == 0 ]] || { log '  manifestul are linii nevalide'; return 1; }
  /usr/bin/grep -v '^#' "$1" | /usr/bin/awk '{print $1, $2, $3}' > "$2"
  [[ $(/usr/bin/grep -c . "$2") == "$O_N" ]] || { log "  manifestul nu are $O_N cache-uri"; return 1; }
  [[ $(/usr/bin/awk '{print $3}' "$2" | /usr/bin/sort -u | /usr/bin/grep -c .) == "$O_N" ]] || { log '  manifestul are nume duplicate'; return 1; }
  [[ $(/usr/bin/awk '{s+=$2} END{printf "%.0f", s}' "$2") == "$O_BYTES" ]] || { log "  suma mărimilor din manifest nu e $O_BYTES"; return 1; }
}
aot_list() {  # DOSAR -> „sha  nume” pentru fiecare intrare (și cele ascunse), sortat după nume
  ( cd "$1" 2>/dev/null && /bin/ls -A | /usr/bin/tr '\n' '\0' | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null ) | /usr/bin/grep -v '  -$' | /usr/bin/sort -k2
}
aot_check() {  # DOSAR MANIFEST_PARSAT -> 0 dacă DOSAR are exact cache-urile manifestului (sha256), fișiere obișnuite root:wheel 644, fără flags, ACL, xattr
  local d=$1 w n
  w=$(/usr/bin/mktemp -d "$TMPD/ac.XXXXXX") || return 1
  /usr/bin/awk '{print $1 "  " $3}' "$2" | /usr/bin/sort -k2 > "$w/want"
  aot_list "$d" > "$w/have"
  if ! /usr/bin/cmp -s "$w/want" "$w/have"; then
    /usr/bin/diff "$w/want" "$w/have" | /usr/bin/grep '^[<>]' | /usr/bin/head -5 | /usr/bin/sed 's/^/    /' | alogf
    alog "  $d: setul de cache-uri diferă de manifest ($(/usr/bin/grep -c . "$w/have") prezente, $(/usr/bin/grep -c . "$w/want") în manifest)"; return 1
  fi
  n=$(/usr/bin/grep -c . "$w/want"); [[ $n == 0 ]] && return 0
  ( cd "$d" && /bin/ls -A | /usr/bin/tr '\n' '\0' | /usr/bin/xargs -0 /usr/bin/stat -f '%HT|%u:%g|%Lp|%Sf' 2>/dev/null ) | /usr/bin/sed -E 's/\|$/|-/' | /usr/bin/sort | /usr/bin/uniq -c | /usr/bin/sed -E 's/^ +//' > "$w/st"
  [[ $(/usr/bin/grep -c . "$w/st") == 1 ]] && /usr/bin/grep -qx "$n Regular File|0:0|644|-" "$w/st" \
    || { /usr/bin/sed 's/^/    /' "$w/st" | alogf; alog "  $d: atribute neașteptate (așteptat fișiere obișnuite root:wheel 644, fără flags)"; return 1; }
  /bin/ls -le@ "$d" | /usr/bin/grep -E $'^ [0-9]+: |^\t' > "$w/ax"
  [[ ! -s $w/ax ]] || { /usr/bin/head -3 "$w/ax" | /usr/bin/sed 's/^/    /' | alogf; alog "  $d: ACL sau xattr pe cache-uri"; return 1; }
}
aot_src_check() {  # SURSĂ MANIFEST_PARSAT [COPIE]: fiecare cache din manifest e în SURSĂ cu mărimea și sha-ul lui; cu COPIE îl copiază acolo și verifică copia
  local s=$1 c=${3:-} h z n f bad=0
  [[ -z $c ]] || /bin/mkdir -p "$c" || return 1
  while read -r h z n; do
    f="$s/$n"
    if [[ ! -f $f || -L $f || $(/usr/bin/stat -f %z "$f" 2>/dev/null) != "$z" ]]; then bad=$((bad + 1)); [[ $bad -le 5 ]] && alog "    lipsește sau are altă mărime: $n"; continue; fi
    if [[ -n $c ]]; then /bin/cat "$f" > "$c/$n" || { bad=$((bad + 1)); continue; }; f="$c/$n"; fi
    [[ $(sha "$f") == "$h" ]] || { bad=$((bad + 1)); [[ $bad -le 5 ]] && alog "    sha diferit de manifest: $n"; }
  done < "$2"
  [[ $bad == 0 ]] || { alog "  $bad cache-uri din manifest lipsesc sau diferă în $s"; return 1; }
}
aot_put() {  # ȚINTĂ SURSĂ MANIFEST_PARSAT: ȚINTA devine exact setul manifestului: ce nu e în manifest se scoate (fără resturi), ce lipsește sau diferă se scrie
  local d=$1 s=$2 m=$3 f h z n t nw=0 nr=0 nk=0
  [[ -d $d ]] || { log "  lipsește $d"; return 1; }
  /usr/bin/awk '{print $3}' "$m" | /usr/bin/sort > "$TMPD/aot-want.names"
  /bin/ls -A "$d" | /usr/bin/sort > "$TMPD/aot-have.names"
  while IFS= read -r f; do [[ -n $f ]] || continue
    /usr/bin/chflags -h 0 "$d/$f" 2>/dev/null; /bin/rm -f "$d/$f"
    [[ ! -e $d/$f && ! -L $d/$f ]] || { log "  nu pot scoate $f din $d"; return 1; }
    nr=$((nr + 1)); alog "  scos (nu e în manifest): $f"
  done < <(/usr/bin/comm -23 "$TMPD/aot-have.names" "$TMPD/aot-want.names")
  while read -r h z n; do
    if [[ -f $d/$n && ! -L $d/$n && $(sha "$d/$n") == "$h" ]]; then nk=$((nk + 1)); continue; fi
    t=$(/usr/bin/mktemp "$d/.gg-aot-XXXXXX") || { log "  nu pot crea un temporar în $d"; return 1; }
    { /bin/cat "$s/$n" > "$t" && /usr/sbin/chown 0:0 "$t" && /bin/chmod 644 "$t"; } || { /bin/rm -f "$t"; log "  nu pot scrie temporarul pentru $n"; return 1; }
    /usr/bin/xattr -c "$t" 2>/dev/null
    [[ $(sha "$t") == "$h" ]] || { /bin/rm -f "$t"; log "  temporarul pentru $n nu are sha-ul din manifest"; return 1; }
    [[ -e $d/$n || -L $d/$n ]] && /usr/bin/chflags -h 0 "$d/$n" 2>/dev/null
    /bin/mv -f "$t" "$d/$n" || { /bin/rm -f "$t"; log "  nu pot pune $n (mv refuzat)"; return 1; }
    nw=$((nw + 1))
  done < "$m"
  /bin/sync
  alog "  $O_DIR: $nw cache-uri scrise, $nk deja corecte, $nr scoase (nu erau în manifest)"
}
aot_restore() {  # ȚINTĂ REFERINȚĂ: ȚINTA ca dosarul din referință (ce e în plus se scoate, inclusiv temporarele; ce lipsește sau diferă se pune din referință)
  local d=$1 r=$2 f t rc=0 nr=0 np=0
  [[ -d $d ]] || { log "  lipsește $d"; return 1; }
  /bin/ls -A "$r" 2>/dev/null | /usr/bin/sort > "$TMPD/aot-ref.names"
  /bin/ls -A "$d" | /usr/bin/sort > "$TMPD/aot-cur.names"
  while IFS= read -r f; do [[ -n $f ]] || continue
    /usr/bin/chflags -h 0 "$d/$f" 2>/dev/null; /bin/rm -f "$d/$f"
    if [[ -e $d/$f || -L $d/$f ]]; then log "  nu pot scoate $f din $d"; rc=1; else nr=$((nr + 1)); fi
  done < <(/usr/bin/comm -23 "$TMPD/aot-cur.names" "$TMPD/aot-ref.names")
  while IFS= read -r f; do [[ -n $f ]] || continue
    [[ -f $d/$f && ! -L $d/$f && $(sha "$d/$f") == "$(sha "$r/$f")" && "$(attr_sig "$d/$f")" == "$(attr_sig "$r/$f")" ]] && continue
    t=$(/usr/bin/mktemp "$d/.gg-aot-XXXXXX") || { rc=1; continue; }
    if /bin/cat "$r/$f" > "$t" && copy_attrs "$r/$f" "$t" && [[ $(sha "$t") == "$(sha "$r/$f")" ]] && /bin/mv -f "$t" "$d/$f"; then np=$((np + 1)); else /bin/rm -f "$t"; log "  nu pot pune la loc $f"; rc=1; fi
  done < "$TMPD/aot-ref.names"
  /bin/sync
  alog "  $O_DIR ca în referință: $nr scoase, $np puse la loc din referință ($(nfiles "$r") în referință)"
  return $rc
}
mech_aot() {  # autotest pe dosare sintetice: aot_put (scoate ce nu e în manifest și temporarele, scrie restul), aot_check (respinge un cache schimbat), aot_restore
  local AOT_Q=1 w rc=0 a=00000000000000000000000000000001.aot b=00000000000000000000000000000002.aot c=0000000000000000000000000000000f.aot
  w=$(/usr/bin/mktemp -d /private/tmp/gg-snapaot.XXXXXX) || return 1
  /bin/mkdir -p "$w/src" "$w/viu" "$w/ref" && /bin/chmod 755 "$w/viu" "$w/ref" || rc=1
  printf 'A' > "$w/src/$a"; printf 'BB' > "$w/src/$b"; printf 'vechi' > "$w/ref/$c"; /usr/sbin/chown 0:0 "$w/ref/$c"; /bin/chmod 644 "$w/ref/$c"
  /bin/cat "$w/ref/$c" > "$w/viu/$c"; copy_attrs "$w/ref/$c" "$w/viu/$c" || rc=1
  printf 'x' > "$w/viu/.gg-aot-rest"
  { printf '%s 1 %s\n' "$(sha "$w/src/$a")" "$a"; printf '%s 2 %s\n' "$(sha "$w/src/$b")" "$b"; } > "$w/man"
  aot_put "$w/viu" "$w/src" "$w/man" || rc=1
  aot_check "$w/viu" "$w/man" || rc=1
  [[ ! -e $w/viu/$c && ! -e $w/viu/.gg-aot-rest && $(nfiles "$w/viu") == 2 ]] || rc=1
  printf 'X' > "$w/viu/$a"; aot_check "$w/viu" "$w/man" && rc=1
  /bin/chmod 664 "$w/viu/$b"; aot_put "$w/viu" "$w/src" "$w/man" || rc=1; aot_check "$w/viu" "$w/man" && rc=1
  /bin/chmod 644 "$w/viu/$b"; aot_check "$w/viu" "$w/man" || rc=1
  aot_restore "$w/viu" "$w/ref" || rc=1
  [[ "$(aot_list "$w/viu")" == "$(aot_list "$w/ref")" && $(nfiles "$w/viu") == 1 ]] || rc=1
  /bin/rm -rf "${w:?}"; return $rc
}
restore_all() {  # MOUNT REFMOUNT: fișierele tranzacției ca în referință
  local ok=1 r
  for r in $SYSF; do if [[ -n $(old_of "$r") ]]; then swap_from_ref "$1" "$r" "$2" || ok=0; else remove_new "$1" "$r" || ok=0; fi; done
  [[ -n $O_MAN_SHA ]] && { aot_restore "$1/$O_DIR" "$2/$O_DIR" || ok=0; }
  /bin/rm -f "${1:?}"/usr/lib/hao/.gg-xc-* 2>/dev/null
  [[ $ok == 1 ]]
}
diff_vs_ref() {  # MOUNT PREFIX -> PREFIX.hao (în setul așteptat), PREFIX.other, PREFIX.bless
  meta_tree "$1" "$2.meta" || return 1
  /usr/bin/comm -3 "$CK/meta-ref.txt" "$2.meta" | /usr/bin/sed -E $'s/^\t/> /; t\ns/^/< /' | /usr/bin/grep -v -- '|Directory|' | /usr/bin/grep -v -E '\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)' > "$2.all"
  /usr/bin/sed 's|^|.|' "$CK/expected-paths.txt" | /usr/bin/sort -u > "$2.allow"
  /usr/bin/grep -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.bless"
  /usr/bin/grep -v -E '\./System/Library/CoreServices/(boot\.efi|.*\.im4m|.*\.efires|PlatformSupport\.plist|bootbase)' "$2.all" > "$2.rest"
  : > "$2.hao"; : > "$2.other"
  while IFS= read -r line; do
    p=$(printf '%s' "$line" | /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/')
    if /usr/bin/grep -qxF -- "$p" "$2.allow"; then printf '%s\n' "$line" >> "$2.hao"; else printf '%s\n' "$line" >> "$2.other"; fi
  done < "$2.rest"
  return 0
}
equiv_ref() {  # MOUNT REFMOUNT PREFIX -> 0 dacă volumul are același conținut ca referința (în setul tranzacției poate diferi doar mtime)
  diff_vs_ref "$1" "$3" || return 1; : > "$3.mt"; : > "$3.bad"
  /usr/bin/cat "$3.other" >> "$3.bad"
  /usr/bin/sed -E 's/^[<>] ([^|]*)\|.*/\1/' "$3.hao" | /usr/bin/sort -u > "$3.paths"
  /usr/bin/awk -F'|' 'NR==FNR{w[$0]=1; next} ($1 in w){print $1 "\t" $2"|"$3"|"$5"|"$6}' "$3.paths" "$CK/meta-ref.txt" > "$3.refmeta"
  while IFS= read -r q; do
    r=${q#./}
    a=$(/usr/bin/awk -F'\t' -v q="$q" '$1==q{print $2; exit}' "$3.refmeta")
    b=$( (cd "$1" && /usr/bin/stat -f '%HT|%z|%Mp%Lp|%u:%g' "$q") 2>/dev/null)
    if [[ -n $a && $a == "$b" && $(sha "$1/$r") == "$(sha "$2/$r")" && "$(attr_sig "$1/$r")" == "$(attr_sig "$2/$r")" ]]; then echo "$q" >> "$3.mt"; else echo "$q (ref=${a:-absent} acum=${b:-absent})" >> "$3.bad"; fi
  done < "$3.paths"
  [[ ! -s $3.bad ]]
}
run_updatepreboot() { /usr/sbin/diskutil apfs updatePreboot "$DEV" > "$OUT/updatePreboot-$stamp.log" 2>&1; }
run_bless() { /usr/sbin/bless --folder "$mpt/System/Library/CoreServices" --bootefi --create-snapshot > "$OUT/bless-$stamp.log" 2>&1; }

compensate() {  # MOTIV — doar pentru eșec ÎNAINTE de bless: volumul viu revine la starea de dinainte (faza 1 nu scrie pe Data)
  [[ ${COMP_DONE:-0} == 1 ]] && return 0; COMP_DONE=1
  log ''; log "=== COMPENSARE (oprire înainte de crearea snapshotului): $1 ==="
  local ok=1
  if [[ $SYS_TOUCHED == 1 ]]; then
    /sbin/mount -uw "$mpt" >/dev/null 2>&1
    [[ -n $sm && -d $sm ]] || sm=$(mnt_snap "$DEV" "$REFNAME") || { log '  nu pot monta snapshotul de referință ✗'; ok=0; }
    [[ -n $sm ]] && { restore_all "$mpt" "$sm" || ok=0; }
  fi
  data_release; data_up || ok=0
  if [[ $STAGE == preboot ]]; then pb_release; step 1200 'updatePreboot din nou (stare de referință)' run_updatepreboot || ok=0; fi
  if [[ -n $sm && $SYS_TOUCHED == 1 ]]; then
    if step 1200 'compar volumul viu cu referința' equiv_ref "$mpt" "$sm" "$TMPD/comp"; then log "  volum viu: echivalent cu $REFSNAP ✓"
    else log '  volum viu: DIFERĂ de referință ✗'; /usr/bin/head -12 "$TMPD/comp.bad" 2>/dev/null | logf; ok=0; fi
  fi
  rootto "$DEV" > "$TMPD/rt.c"
  /usr/bin/cmp -s "$CK/rootto-inainte.txt" "$TMPD/rt.c" && log "  snapshoturi și RootTo: exact ca înainte ($REFSNAP selectat) ✓" || { log '  snapshoturi/RootTo diferă ✗'; ok=0; }
  efi_check || ok=0
  [[ $ok == 1 ]] && log "GG_SNAP_S14_STARE_FINALA=REFERINTA_RESTAURATA (volum viu = $REFSNAP, Data neatins, niciun snapshot nou). MacBook-ul pornește ca înainte." || log 'GG_SNAP_S14_STARE_FINALA=INTERMEDIARA — NU porni MacBook-ul; trimite raportul.'
  TX=closed; jrn "COMPENSAT ok=$ok"
}
on_exit() {
  local rc=$?
  if [[ ${TX:-none} == open && ${COMP_DONE:-0} == 0 ]]; then compensate 'ieșire neașteptată'; fi
  data_release; data_up >/dev/null 2>&1; fin; fin_line "rc=$rc"; cleanup
}
trap on_exit EXIT
trap 'log "SEMNAL de oprire primit"; exit 130' INT TERM HUP
die() { log "OPRIT: $*"
  if [[ ${TX:-none} == open ]]; then compensate "$*"
  elif [[ ${TX:-none} == rollback ]]; then log 'Rollback întrerupt înainte de bless: snapshotul selectat rămâne cel de dinainte; vezi mai sus starea Data. Trimite raportul.'
  elif [[ ${TX:-none} == snapshot ]]; then log 'Snapshotul nou a fost deja creat: nu se șterge nimic automat. Trimite raportul; rollback-ul e pregătit.'
  else log 'Nimic nu a fost scris pe disc.'; fi
  exit 3; }

stamp=$(/bin/date '+%Y%m%d-%H%M%S')
log "=== GG-SNAPSHOT-S14 (S14, peste S13) $MODE  module: $MODS  libhao: $([[ -n $L_NEW ]] && echo "$L_NAME ${L_NEW:0:8}" || echo "neschimbat ${CUR_LIBHAO:0:8}")  $(/bin/date '+%F %T %z') ==="
printf '%s\n' "$IF_OLD_SHA" > "$SH_OLD"

# ---------------------------------------------------------------- [0] payload
log ''; log '--- [0] payload-ul candidatului ---'
[[ -n $MODS || $MODE == --verify || $MODE == --rollback ]] || die 'niciun modul fixat: nimic de aplicat.'
[[ -n $REF_UUID ]] || die "referința nu e fixată."
log "module în S14: ${MODS:-niciunul}$([[ -n $O_MAN_SHA ]] && echo " + O ($O_N cache-uri în $O_DIR)"); referința = snapshotul S13 $REF_SHORT; legătura Y ($Y_REL -> $Y_LINK) rămâne; rootul adaptorului trebuie să lipsească"
if [[ $MODE == --selftest || $MODE == --preflight || $MODE == --apply ]]; then
  if [[ $MODE != --apply ]]; then
    /bin/rm -rf "$PAYD"; /bin/mkdir -p "$PAYD"
    for x in $MODS; do /bin/cp "$(mv_ $x SRC)" "$PAYD/$(/usr/bin/basename "$(mv_ $x REL)")" || die "nu pot copia $(mv_ $x NAME) de pe iMac ($(mv_ $x SRC))."; done
  fi
  for f in $SYSF; do [[ $f == "$Y_REL" ]] && continue; [[ $(sha "$(pay_of "$f")") == "$(new_of "$f")" ]] || die "$(/usr/bin/basename "$f") din payload nu are hash-ul fixat."; done
  for x in $MODS; do log "$(mv_ $x NAME) $(mv_ $x NEW | /usr/bin/cut -c1-12) ✓"; done
  for x in $MODS; do f=$(mv_ $x REL); b=$(/usr/bin/basename "$f")
    macho "$(pay_of "$f")" > "$TMPD/mo-$b.txt"
    /usr/bin/grep -q "^cpu=x86_64 filetype=$(mv_ $x FT) " "$TMPD/mo-$b.txt" || die "$b: felia x86_64 nu e de tipul așteptat (filetype $(mv_ $x FT))."
    /usr/bin/codesign --verify --strict "$(pay_of "$f")" >/dev/null 2>&1 && log "  $b: Mach-O x86_64 (filetype $(mv_ $x FT)), codesign --verify --strict ✓" || die "$b: codesign --verify --strict a eșuat."
  done
  for x in $MODS; do /usr/bin/grep -qF " id=$(mv_ $x ID)" "$TMPD/mo-$(/usr/bin/basename "$(mv_ $x REL)").txt" || die "$(mv_ $x NAME): numele de instalare nu e $(mv_ $x ID)."
    log "  nume de instalare: $x $(mv_ $x ID) ✓"; done
  if [[ " $MODS " == *" A "* ]]; then ua=$(/usr/bin/sed -n '1s/.* uuid=\([^ ]*\) .*/\1/p' "$TMPD/mo-libGGAVCGuard.dylib.txt")
    [[ $ua == "$A_UUID_NEW" ]] && log "  $A_NAME: LC_UUID $ua = cel calificat ✓" || die "$A_NAME: LC_UUID ${ua:-lipsă} ≠ cel calificat ($A_UUID_NEW)."; fi
  log 'autotest mecanisme (atribute pe fișiere sintetice)...'; mech_attr || die 'autotestul atributelor a eșuat.'; log 'autotest: ✓'
fi
if [[ -n $O_MAN_SHA ]]; then
  if [[ -f $O_MAN && $(sha "$O_MAN") == "$O_MAN_SHA" ]] && aot_man_parse "$O_MAN" "$TMPD/aot-man.txt"; then
    log "AOT: manifestul ${O_MAN_SHA:0:12} ($(/usr/bin/basename "$O_MAN")): $O_N cache-uri, $((O_BYTES / 1048576)) MB, generația libhao $O_GEN ✓"
  elif [[ $MODE == --rollback ]]; then log "AOT: manifestul lipsește sau diferă (informativ: la revenire $O_DIR se aduce ca în referință, fără manifest)"
  else die "manifestul AOT $O_MAN lipsește, diferă de ${O_MAN_SHA:0:8} sau nu e valid."; fi
  [[ $(printf '%s' "$CUR_LIB_UUID" | /usr/bin/tr -d '-' | /usr/bin/tr 'A-F' 'a-f') == "$O_GEN" ]] || die "generația manifestului ($O_GEN) nu e LC_UUID-ul libhao $CUR_LIB_UUID."
  if [[ $MODE == --selftest || $MODE == --preflight || $MODE == --apply ]]; then
    log 'autotest sincronizare AOT (scoate ce nu e în manifest, respinge un cache schimbat, revine exact la referință) pe dosare sintetice...'
    mech_aot || die 'autotestul sincronizării AOT a eșuat.'; log 'autotest AOT: ✓'
  fi
fi
log "iMac SIP: $(/usr/bin/csrutil status 2>&1 | /usr/bin/head -1)"
if [[ $MODE == --selftest ]]; then
  log ''; log '--- exporturi (nm) ---'
  ST=PASS
  for x in $MODS; do exps "$(pay_of "$(mv_ $x REL)")" > "$TMPD/ex-${x}1"; [[ -s $TMPD/ex-${x}1 ]] && continue
    if [[ $x == X ]] && /usr/bin/nm -gU "$(pay_of "$X_REL")" >/dev/null 2>&1; then log "  $(mv_ $x NAME): 0 exporturi, ca r0 ✓"; continue; fi
    log "  NOT_VERIFIED: exporturile $(mv_ $x NAME) (nm indisponibil)"; ST=PASS_CU_NOT_VERIFIED; done
  if [[ " $MODS " == *" K "* && -s $TMPD/ex-K1 ]]; then
    if [[ -f $K_BASE && $(sha "$K_BASE") == "$K_OLD" ]]; then exps "$K_BASE" > "$TMPD/ex-K0"; exp_k_check "$TMPD/ex-K0" "$TMPD/ex-K1" || die "exporturile $K_NAME nu sunt cele așteptate."
    else log "  NOT_VERIFIED: $K_BASE_NAME ${K_OLD:0:8} lipsește din GG-ISS070-GARDA/build (comparația exactă se face în --preflight)"; ST=PASS_CU_NOT_VERIFIED; fi
  fi
  if [[ " $MODS " == *" I "* && -s $TMPD/ex-I1 ]]; then ni=$(/usr/bin/grep -c . "$TMPD/ex-I1")
    [[ $ni == "$I_NEXP" ]] && log "  identitate r5i: $ni exporturi (comparația exactă cu r5h se face în --preflight) ✓" || die "identitatea r5i are $ni exporturi, nu $I_NEXP."; fi
  if [[ " $MODS " == *" A "* && -s $TMPD/ex-A1 ]]; then
    [[ "$(/usr/bin/tr '\n' ' ' < "$TMPD/ex-A1" | /usr/bin/sed 's/ *$//')" == "$A_EXP" ]] && log "  $A_NAME: exporturi exact [$A_EXP] ✓" || die "$A_NAME: exporturi [$(/usr/bin/tr '\n' ' ' < "$TMPD/ex-A1")], așteptat exact [$A_EXP]."; fi
  if [[ " $MODS " == *" L "* && -s $TMPD/ex-L1 && -f $CUR_LIB_COPY && $(sha "$CUR_LIB_COPY") == "$CUR_LIBHAO" ]]; then
    exps "$CUR_LIB_COPY" > "$TMPD/ex-L0"; exp_l_check "$TMPD/ex-L0" "$TMPD/ex-L1" || die "exporturile $L_NAME nu sunt cele așteptate."; fi
  log ''; log "GG_SNAP_S14_SELFTEST=$ST (payload-ul S14 pe iMac: $MODS; discul E nu a fost atins)"
  exit 0
fi

# ---------------------------------------------------------------- [A] discul
log ''; log "--- [A] discul E: volumul cu snapshotul $REF_SHORT (S13) ---"
all_vols() { /usr/sbin/diskutil list 2>/dev/null | /usr/bin/awk '{print $NF}' | /usr/bin/grep -E '^disk[0-9]+s[0-9]+$' | /usr/bin/sort -u; }
findv() { found=(); for d in $(all_vols); do /usr/sbin/diskutil apfs listSnapshots "$d" 2>/dev/null | /usr/bin/grep -q "$REF_UUID" && found+=("$d"); done; }
findv
if [[ ${#found[@]} == 0 ]]; then
  for d in $(all_vols); do vn=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Volume Name/{print $2; exit}'); [[ $vn == "$VOL_NAME" ]] || continue
    mp0=$(/usr/sbin/diskutil info "$d" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); [[ -z $mp0 ]] && /usr/sbin/diskutil mount readOnly "$d" >/dev/null 2>&1 && RODEVS+=("$d"); done
  findv
fi
[[ ${#found[@]} == 1 ]] || die "găsit ${#found[@]} volume cu $REF_SHORT (așteptat 1). Discul E e atașat la iMac?"
DEV=${found[0]}; info=$(/usr/sbin/diskutil info "$DEV" 2>&1)
vname=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume Name/{print $2}'); vuuid=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/Volume UUID/{print $2; exit}')
cont=$(printf '%s\n' "$info" | /usr/bin/awk -F': *' '/APFS Container:/{print $2; exit}')
log "țintă: /dev/$DEV '$vname' UUID=$vuuid container=$cont"
[[ $vname == "$VOL_NAME" ]] || die "numele volumului ('$vname') ≠ $VOL_NAME."
rootdev=$(/usr/sbin/diskutil info / 2>/dev/null | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
[[ -n $rootdev && $(bdisk "$rootdev") != "$(bdisk "$DEV")" ]] || die 'ținta este pe discul iMac-ului.'
rootto "$DEV" > "$TMPD/rt.now"
log "snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.now" | /usr/bin/tr -d ' '); RootTo=true: $(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1 | /usr/bin/tr '\n' ' ')"
mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}')
if [[ -z $mpt || ! -d $mpt ]]; then /usr/sbin/diskutil mount "$DEV" >/dev/null 2>&1; mpt=$(/usr/sbin/diskutil info "$DEV" 2>/dev/null | /usr/bin/awk -F': *' '/Mount Point/{print $2}'); fi
[[ -n $mpt && -d $mpt ]] || die "nu pot monta /dev/$DEV."; LIVEDEV=$DEV
log "volum viu: $mpt"
ps0=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -i 'Physical Store' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
whole=$(bdisk "$ps0"); efi="${whole}s1"
efisha=""; log "EFI: necitit și neatins (al proprietarului; decizia proprietar 08.12)"
PBDEV=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -E '\(Preboot\)' | /usr/bin/grep -o 'disk[0-9]*s[0-9]*' | /usr/bin/head -1)
[[ -n $PBDEV ]] || die 'nu găsesc Preboot.'; pb_mount || die 'nu pot monta Preboot doar-citire.'; pb_group || die 'grupul Preboot nedeterminat.'
log "Preboot: /dev/$PBDEV grup $PBGNAME"
# --- System și Data în același APFS Volume Group (handover GG-E-R4-GO-PHYSICAL-R1 §4); identitatea se citește dinamic
data_dev; [[ -n $DDEV ]] || die 'volumul Data al discului E nu e găsit.'
nd=$(/usr/sbin/diskutil apfs list "${cont:-$(bdisk "$DEV")}" 2>/dev/null | /usr/bin/grep -c -E 'disk[0-9]+s[0-9]+ \(Data\)')
dname=$(/usr/sbin/diskutil info "$DDEV" 2>/dev/null | /usr/bin/awk -F': *' '/Volume Name/{print $2; exit}')
/usr/sbin/diskutil apfs listVolumeGroups -plist "${cont:-$(bdisk "$DEV")}" > "$TMPD/vg.plist" 2>/dev/null
vgs=$(/usr/bin/perl -0ne 'my $g=""; while(/<key>([^<]+)<\/key>\s*<string>([^<]*)<\/string>/g){ my ($k,$v)=($1,$2); if ($k=~/Group/i && $v=~/^[0-9A-F]{8}-[0-9A-F]{4}-/i) { $g=uc $v } elsif ($k eq "DeviceIdentifier" && $g ne "") { print "$v $g\n" } }' "$TMPD/vg.plist" 2>/dev/null)
gS=$(printf '%s\n' "$vgs" | /usr/bin/awk -v d="$DEV" '$1==d{print $2; exit}'); gD=$(printf '%s\n' "$vgs" | /usr/bin/awk -v d="$DDEV" '$1==d{print $2; exit}'); vgm=plist
if [[ -z $gS || -z $gD ]]; then
  /usr/sbin/diskutil apfs listVolumeGroups "${cont:-$(bdisk "$DEV")}" > "$TMPD/vg.txt" 2>/dev/null
  vgs=$(/usr/bin/awk '/^\+-- [0-9A-Fa-f]+-[0-9A-Fa-f]+-/{g=toupper($2); next} g!="" { l=$0; while (match(l,/disk[0-9]+s[0-9]+/)) { print substr(l,RSTART,RLENGTH), g; l=substr(l,RSTART+RLENGTH) } }' "$TMPD/vg.txt")
  gS=$(printf '%s\n' "$vgs" | /usr/bin/awk -v d="$DEV" '$1==d{print $2; exit}'); gD=$(printf '%s\n' "$vgs" | /usr/bin/awk -v d="$DDEV" '$1==d{print $2; exit}'); vgm=text
fi
log "Data: /dev/$DDEV '$dname'; volume cu rolul Data în container: $nd; Volume Group: sistem ${gS:-?}, Data ${gD:-?} (citit din listVolumeGroups, $vgm)"
if [[ -n $gS && -n $gD ]]; then
  [[ $gS == "$gD" ]] && log "  System și Data în același APFS Volume Group ($gS) ✓" || die "System /dev/$DEV și Data /dev/$DDEV sunt în Volume Group-uri diferite ($gS ≠ $gD): țintă greșită."
else
  [[ $nd == 1 && $dname == "$VOL_NAME - Data" ]] || die "Volume Group-ul nu se poate citi, iar Data nu e unic în container sau nu se numește '$VOL_NAME - Data': țintă ambiguă."
  log "  Volume Group: NOT_VERIFIED direct (diskutil nu l-a raportat); un singur volum Data în container, cu numele '$VOL_NAME - Data' ✓"
fi


# ---------------------------------------------------------------- [B] referința, volumul viu, Data (doar citire)
log ''; log '--- [B] referința (snapshotul de pornire), volumul viu și Data (doar citire) ---'
if [[ $MODE == --verify || $MODE == --rollback ]]; then
  [[ -f $OUT/ultima-tranzactie.txt ]] && REF=$(/bin/cat "$OUT/ultima-tranzactie.txt") || die 'nu există o tranzacție înregistrată.'
  [[ -f $REF/ref.env ]] || die "lipsește $REF/ref.env"
  rv() { /usr/bin/awk -F= -v k="$1" '$1==k{print substr($0, length(k)+2)}' "$REF/ref.env"; }
  REFSNAP=$(rv REFSNAP); REFNAME=$(rv REFNAME); TOKEN=$(rv TOKEN); RTOKEN=$(rv RTOKEN)
  CK=$REF; log "tranzacția înregistrată: $REF (referință $REFSNAP)"
else
  [[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.now") == 1 ]] || die 'RootTo nu este exclusiv un snapshot.'
  REFSNAP=$(/usr/bin/grep '|true$' "$TMPD/rt.now" | /usr/bin/cut -d'|' -f1)
  [[ $REFSNAP == "$REF_UUID" ]] || die "snapshotul selectat pentru pornire este $REFSNAP, nu $REF_SHORT = S13 (starea s-a schimbat; nu aplic)."
  REFNAME=$(snaps "$DEV" | /usr/bin/grep "^$REFSNAP|" | /usr/bin/cut -d'|' -f2)
  [[ $MODE == --apply ]] && CK="$OUT/tranzactie-$stamp"; /bin/mkdir -p "$CK"; REF=$CK
fi
log "referința de rollback: $REFSNAP ($REFNAME)"
# rootul adaptorului trebuie să lipsească de pe volumul viu (și din referință, verificat mai jos): adaptorul e doar în cache
[[ ! -e $mpt/$M_REL ]] || die "rootul adaptorului ($M_REL) e pe volumul viu: S14 se aplică doar cu adaptorul numai în cache-ul Cryptex."
sm=$(mnt_snap "$DEV" "$REFNAME") || die 'nu pot monta snapshotul de referință doar-citire.'
RH=$(sha "$sm/$L_REL"); RG=$(sha "$sm/$G_REL")
log "referință: libhao ${RH:0:12}, ingress ${RG:0:12}, Kepler $(sha "$sm/$K_REL" | /usr/bin/cut -c1-12), objc-gap $(sha "$sm/$X_REL" | /usr/bin/cut -c1-12), symptomsd $(sha "$sm/$S_REL" | /usr/bin/cut -c1-12), identitate $(sha "$sm/$I_REL" | /usr/bin/cut -c1-12), adaptor $(sha "$sm/$M_REL" | /usr/bin/cut -c1-12), if/ $(nfiles "$sm/$REL_IF") fișiere"
[[ $RH == "$CUR_LIBHAO" ]] || die "referința nu conține libhao ${CUR_LIBHAO:0:8}."
for x in $ALLX; do [[ $(sha "$sm/$(mv_ $x REL)") == "$(mv_ $x OLD)" ]] || die "referința nu conține $(mv_ $x REL) = $(mv_ $x OLD | /usr/bin/cut -c1-8) (starea S13; gol = absent)."; done
[[ -L $sm/$Y_REL && $(/usr/bin/readlink "$sm/$Y_REL") == "$Y_LINK" ]] || die "referința nu are legătura $Y_REL -> $Y_LINK (starea S13)."
[[ $RG == "$G_SHA" ]] || die 'referința nu conține ingress R4 c79544cf.'
refif_ok "$sm" || die 'if/ din referință nu este cel din SNAPSHOT-R1 (9 fișiere cu hash-urile fixate).'

# absențe cerute de studiu (metadate precompilate inactive, fără AOT mapat/cache-uri în sistem)
bad=$( { [[ -e $sm/System/Library/dyld/hao-cache-provider ]] && echo 'System/Library/dyld/hao-cache-provider'
        /usr/bin/find "$sm/usr/lib/hao" "$sm/System/Library/dyld" \( -name '*.region' -o -name '*.swmd' -o -name '*.aot9' -o -name '*.aot9.sha256' -o -name 'hao-cache-provider' \) 2>/dev/null | /usr/bin/sed "s|^$sm/||"
        /usr/bin/find "$sm/usr/lib/hao/aot" -type f -name '*.aot' 2>/dev/null | /usr/bin/sed "s|^$sm/||"
        [[ -n $PBG ]] && /usr/bin/find "$PBG" -name 'hao-cache-provider' 2>/dev/null; } | /usr/bin/head -5)
[[ -z $bad ]] && log 'absențe în referință: hao-cache-provider, *.region, *.swmd, *.aot9 și cache-uri în usr/lib/hao/aot — niciunul ✓ (starea S13)' || { printf '%s\n' "$bad" | /usr/bin/sed 's/^/    /' | logf; die 'găsit sidecar / regiune / AOT în referință: nu e starea S13.'; }
[[ -d $sm/$O_DIR && $(/usr/bin/stat -f '%u:%g %Lp' "$sm/$O_DIR") == '0:0 755' && $(nfiles "$sm/$O_DIR") == "$O_REF_N" && -z $(/bin/ls -lde "$sm/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] \
  && log "$O_DIR în referință: root:wheel 755, fără ACL, $O_REF_N fișiere ✓" || die "$O_DIR din referință nu e root:wheel 755 fără ACL cu $O_REF_N fișiere."

if [[ $MODE == --preflight || $MODE == --apply ]]; then
  LH=$(sha "$mpt/$L_REL"); LI=$(sha "$mpt/$I_REL")
  log "volum viu: libhao ${LH:0:12}, identitate ${LI:0:12}, if/ $(nfiles "$mpt/$REL_IF") fișiere"
  for x in $ALLX; do [[ $(sha "$mpt/$(mv_ $x REL)") == "$(mv_ $x OLD)" ]] || die "volumul viu: $(mv_ $x REL) nu e $(mv_ $x OLD | /usr/bin/cut -c1-8) (o aplicare e deja făcută?)."; done
  [[ $LH == "$CUR_LIBHAO" && $(sha "$mpt/$G_REL") == "$G_SHA" ]] || die 'volumul viu nu are fișierele referinței (o aplicare e deja făcută?).'
  refif_ok "$mpt" || die 'if/ din volumul viu nu are exact cele 9 fișiere.'
  [[ -L $mpt/$Y_REL && $(/usr/bin/readlink "$mpt/$Y_REL") == "$Y_LINK" ]] && log "  $Y_REL -> $Y_LINK în referință și pe volumul viu (din S4, neatinsă) ✓" || die "$Y_REL nu e legătura din S4 pe volumul viu."
  log "  lansator usr/libexec/hao (neatins): $(sha "$sm/usr/libexec/hao" | /usr/bin/cut -c1-12)"
  if [[ -n $O_MAN_SHA ]]; then
    [[ -d $mpt/$O_DIR && $(/usr/bin/stat -f '%u:%g %Lp' "$mpt/$O_DIR") == '0:0 755' && "$(aot_list "$mpt/$O_DIR")" == "$(aot_list "$sm/$O_DIR")" && -z $(/bin/ls -lde "$mpt/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] \
      && log "  $O_DIR pe volumul viu: root:wheel 755, fără ACL, ca în referință ($O_REF_N fișiere) ✓" || die "$O_DIR pe volumul viu nu e ca în referință."
    EF=$(/bin/df -k "$mpt" | /usr/bin/awk 'NR==2{print $4}'); EN=$(( O_BYTES / 1024 + 4194304 ))
    [[ -n $EF && $EF -ge $EN ]] && log "  spațiu liber pe discul E: $((EF / 1048576)) GB ≥ $((EN / 1048576)) GB (cache-urile + 4 GB) ✓" || die "spațiu liber pe discul E ${EF:-?} KB < $EN KB."
    TF=$(/bin/df -k /private/tmp | /usr/bin/awk 'NR==2{print $4}'); TN=$(( O_BYTES / 1024 + 2097152 ))
    [[ -n $TF && $TF -ge $TN ]] && log "  spațiu liber pe iMac pentru copia temporară: $((TF / 1048576)) GB ≥ $((TN / 1048576)) GB ✓" || die "spațiu liber pe iMac ${TF:-?} KB < $TN KB (copia temporară a cache-urilor)."
  fi
  # --- Data: doar citire (faza 1 nu scrie pe Data)
  data_attach ro || die 'nu pot monta Data (vezi mai sus).'
  log "Data: /dev/$DDEV în $DMP ($([[ $DMP_PRIV == 1 ]] && echo 'montare privată' || echo 'montat de sistem'), proprietari respectați ✓)"
  dd="$DMP/$DREL"; v=$(defs_vmax "$dd")
  log "definiții pe Data: $(/bin/ls "$dd" 2>/dev/null | /usr/bin/tr '\n' ' ')(activă: 26B131-${v:-?})"
  [[ $v == "$DEFS_CUR_V" && $(sha "$dd/26B131-$DEFS_CUR_V.haodefs") == "$DEFS_CUR_SHA" && $(sha "$dd/26B131-$DEFS_PREV_V.haodefs") == "$DEFS_PREV_SHA" ]] \
    || die "definițiile nu sunt cele din R4 (activă 26B131-$DEFS_CUR_V ${DEFS_CUR_SHA:0:8}, păstrată 26B131-$DEFS_PREV_V ${DEFS_PREV_SHA:0:8})."
  log "  26B131-$DEFS_CUR_V = ${DEFS_CUR_SHA:0:12} activă, 26B131-$DEFS_PREV_V păstrată ✓ (faza 1 nu le atinge)"
  log "  AOT pe Data (neatins): $(/usr/bin/find "$DMP/private/var/db/hao" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ') cache-uri în private/var/db/hao"
  if [[ -n $O_MAN_SHA ]]; then
    AD="$DMP/$O_SRC_REL"
    /usr/bin/grep -q "^libhao $O_GEN" "$AD/auto-aot.done" 2>/dev/null && log "  AOT pe Data: auto-aot.done = generația libhao $O_GEN ✓" || die "auto-aot.done de pe Data nu e al generației libhao $O_GEN."
    if [[ $MODE == --preflight ]]; then
      step 1800 "cele $O_N cache-uri de pe Data față de manifest (sha256, doar citire)" aot_src_check "$AD" "$TMPD/aot-man.txt" || die "cache-urile de pe Data nu corespund manifestului ${O_MAN_SHA:0:8}: refă GG-S14-Pregatire."
    else
      step 1800 "copiez cele $O_N cache-uri de pe Data într-un dosar temporar pe iMac (fiecare verificat cu sha256)" aot_src_check "$AD" "$TMPD/aot-man.txt" "$TMPD/aot" || die "copia temporară a cache-urilor nu corespunde manifestului ${O_MAN_SHA:0:8}."
    fi
    log "  AOT: cele $O_N cache-uri de pe Data = manifestul ${O_MAN_SHA:0:8} ✓ (pe Data în afara manifestului: $(( $(/usr/bin/find "$AD" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l) - O_N )); Data rămâne neatins)"
  fi
  # handover Installer §13: inventarul activ R4 MĂSURAT din snapshotul de referință și de pe Data (nu din manifestul istoric R1); doar citire
  if [[ $MODE == --preflight ]]; then
    { echo "# inventar activ masurat: snapshot $REFSNAP ($REFNAME), volum $vuuid, $(/bin/date -u '+%FT%TZ')"
      echo '## sistem: sha256  cale'; ( cd "$sm" && /usr/bin/find ./usr/libexec/hao ./usr/lib/hao -type f -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null | /usr/bin/sort -k2 )
      echo '## sistem: marime  cale'; ( cd "$sm" && /usr/bin/find ./usr/libexec/hao ./usr/lib/hao -type f -print0 2>/dev/null | /usr/bin/xargs -0 /usr/bin/stat -f '%z  %N' 2>/dev/null | /usr/bin/sort -k2 )
      echo '## Data: definitii (sha256  fisier)'; ( cd "$dd" && /usr/bin/shasum -a 256 ./*.haodefs 2>/dev/null )
      echo '## Data: chitante GG in /private/var/db'; /bin/ls -d "$DMP"/private/var/db/gg-* 2>/dev/null | /usr/bin/sed "s|^$DMP||"
      echo "## Data: AOT $(/usr/bin/find "$DMP/private/var/db/hao" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ') cache-uri in /private/var/db/hao"
    } > "$CK/inventar-activ.txt" 2>/dev/null
    /bin/cp "$CK/inventar-activ.txt" "$GD/GG-S14-inventar-activ-masurat.txt" 2>/dev/null
    log "  inventarul activ măsurat: $(/usr/bin/sed -n '/^## sistem: sha256/,/^## sistem: marime/p' "$CK/inventar-activ.txt" | /usr/bin/grep -c '  \./') fișiere HAO în sistem, $(/usr/bin/grep -c 'haodefs$' "$CK/inventar-activ.txt") definiții → GG-SNAPSHOT-S14/GG-S14-inventar-activ-masurat.txt"
  fi
  # --- copii independente pe iMac ale fișierelor S13 peste care scrie S14 (referința de rollback rămâne snapshotul 0B3BFE8B)
  CP4="$OUT/copii-S13"; /bin/mkdir -p "$CP4"
  for x in $MODS; do [[ -n $(mv_ $x OLD) ]] || continue; f="$sm/$(mv_ $x REL)"; b=$(/usr/bin/basename "$f"); [[ -f $CP4/$b && $(sha "$CP4/$b") == "$(sha "$f")" ]] || /bin/cat "$f" > "$CP4/$b"
    [[ $(sha "$CP4/$b") == "$(mv_ $x OLD)" ]] && log "copie S13 pe iMac ($CP4): $b $(mv_ $x OLD | /usr/bin/cut -c1-8) ✓" || die "copia $b din S13 nu se verifică."; done
  # --- Mach-O: aceleași biblioteci, același nume de instalare, exporturile așteptate
  macho "$sm/$L_REL" > "$TMPD/mo-L0.txt"; for x in $MODS; do macho "$sm/$(mv_ $x REL)" > "$TMPD/mo-${x}0.txt"; done
  /usr/bin/grep -q "^cpu=x86_64 filetype=6 uuid=$CUR_LIB_UUID " "$TMPD/mo-L0.txt" || die "libhao din referință nu are UUID $CUR_LIB_UUID."
  for x in $MODS; do r0=${x}0; m=$(/usr/bin/basename "$(mv_ $x REL)")
    /usr/bin/grep '^lib ' "$TMPD/mo-$m.txt" | /usr/bin/grep -v -E '^lib (/usr/lib/|/System/Library/)' | /usr/bin/grep -vxF -f <(/usr/bin/grep '^lib ' "$TMPD/mo-$r0.txt"; echo '#') > "$TMPD/mo-ext.txt"
    [[ -s $TMPD/mo-ext.txt ]] && { /usr/bin/sed 's/^/    /' "$TMPD/mo-ext.txt" | logf; die "$m: încarcă biblioteci din afara sistemului; nu se instalează."; }
    if [[ -z $(mv_ $x OLD) ]]; then log "  $m: nou (absent în referință), biblioteci doar din sistem: $(/usr/bin/grep -c '^lib ' "$TMPD/mo-$m.txt") ✓"; continue; fi
    d=$(/usr/bin/diff <(/usr/bin/grep '^lib ' "$TMPD/mo-$r0.txt") <(/usr/bin/grep '^lib ' "$TMPD/mo-$m.txt") | /usr/bin/grep '^[<>]' | /usr/bin/tr '\n' ' ')
    w=$(mv_ $x LIBADD 2>/dev/null)
    [[ $d == "$w" ]] && log "  $m: bibliotecile încărcate = referința${w:+ + ${w#> lib } (exact atât)} ✓" || die "$m: biblioteci încărcate diferite de cele așteptate: [$d] (așteptat [${w}])"
    i0=$(/usr/bin/sed -n '1s/.* id=//p' "$TMPD/mo-$r0.txt"); i1=$(/usr/bin/sed -n '1s/.* id=//p' "$TMPD/mo-$m.txt")
    [[ $i0 == "$i1" ]] && log "  $m: nume de instalare $i1 = referința ✓" || die "$m: nume de instalare diferit ($i0 → $i1)."
  done
  for x in $MODS; do [[ -n $(mv_ $x OLD) ]] || { log "  exporturi $(mv_ $x NAME): fișier nou, fără referință"; continue; }
    exps "$sm/$(mv_ $x REL)" > "$TMPD/ex-${x}0"; exps "$(pay_of "$(mv_ $x REL)")" > "$TMPD/ex-${x}1"
    if [[ $x == X && ! -s $TMPD/ex-X0 && ! -s $TMPD/ex-X1 ]] && /usr/bin/nm -gU "$(pay_of "$X_REL")" >/dev/null 2>&1; then log "  $(mv_ $x NAME): 0 exporturi, ca r0 ✓"; continue; fi
    if [[ ! -s $TMPD/ex-${x}0 || ! -s $TMPD/ex-${x}1 ]]; then log "  exporturi $(mv_ $x NAME): NOT_VERIFIED (nm indisponibil pe iMac; testate de GG-S14-Pregatire)"; continue; fi
    case $x in
      K) exp_k_check "$TMPD/ex-K0" "$TMPD/ex-K1" || die "exporturile $K_NAME nu sunt cele așteptate.";;
      L) exp_l_check "$TMPD/ex-L0" "$TMPD/ex-L1" || die "exporturile $L_NAME nu sunt cele așteptate.";;
      *) /usr/bin/cmp -s "$TMPD/ex-${x}0" "$TMPD/ex-${x}1" && log "  $(mv_ $x NAME): exporturi identice cu referința ($(/usr/bin/grep -c . "$TMPD/ex-${x}1")) ✓" || die "$(mv_ $x NAME): exporturile diferă de referință.";;
    esac; done
  if [[ " $MODS " == *" L "* ]]; then
    ul=$(/usr/bin/sed -n '1s/.* uuid=\([^ ]*\) .*/\1/p' "$TMPD/mo-libhao.dylib.txt")
    [[ -n $ul && $ul != - && $ul != "$CUR_LIB_UUID" ]] || die "$L_NAME are LC_UUID ${ul:-lipsă} (= ${CUR_LIBHAO:0:8} sau absent): cache-urile AOT vechi ar trece drept valabile; nu se instalează."
    [[ -z $L_UUID_NEW || $ul == "$L_UUID_NEW" ]] || die "$L_NAME: LC_UUID $ul ≠ cel din raportul probei ($L_UUID_NEW)."
    log "L: libhao ${CUR_LIBHAO:0:12} (UUID $CUR_LIB_UUID) -> $L_NAME ${L_NEW:0:12} (UUID $ul) ✓"
    log "   AOT: Data neatinsă; cache-urile v10 ale ${CUR_LIBHAO:0:8} devin învechite (generația = LC_UUID libhao) și nu se mai încarcă; hao.aot --auto le reface după primul login"
  else log "L: libhao neschimbat ${CUR_LIBHAO:0:12} (UUID $CUR_LIB_UUID); cache-urile AOT rămân valabile (aceeași generație), copia lor de sistem: modulul O"; fi
  if [[ " $MODS " == *" K "* ]]; then
    uk=$(/usr/bin/sed -n '1s/.* uuid=\([^ ]*\) .*/\1/p' "$TMPD/mo-libGGKeplerFramebuffer.dylib.txt")
    [[ $uk == "$K_UUID_NEW" ]] || die "$K_NAME: LC_UUID ${uk:-lipsă} ≠ cel calificat ($K_UUID_NEW)."
    log "K: $K_BASE_NAME ${K_OLD:0:12} -> $K_NAME ${K_NEW:0:12} (UUID $uk, cel calificat de GG-S10-Construire) ✓"
  fi

  if [[ $MODE == --preflight ]]; then
    data_release
    log 'izolez volumul de sistem de Data (test)...'; data_down || die 'nu pot izola volumul de sistem de Data.'
  fi
  printf 'REFSNAP=%s\nREFNAME=%s\nDEV=%s\nVUUID=%s\nMODS=%s\nCUR_LIBHAO=%s\n' "$REFSNAP" "$REFNAME" "$DEV" "$vuuid" "$MODS" "$CUR_LIBHAO" > "$CK/ref.env"
  echo "$efisha" > "$CK/efi.sha256"; cp "$TMPD/rt.now" "$CK/rootto-inainte.txt"; snaps "$DEV" > "$CK/snapshots-inainte.txt"
  for r in $SYSF; do echo "/$r"; done > "$CK/expected-paths.txt"
  [[ -n $O_MAN_SHA ]] && { /usr/bin/awk -v d="/$O_DIR" '{print d "/" $3}' "$TMPD/aot-man.txt"; /bin/ls -A "$sm/$O_DIR" 2>/dev/null | /usr/bin/sed "s|^|/$O_DIR/|"; } >> "$CK/expected-paths.txt"
  step 1200 'inventar de metadate al referinței' meta_tree "$sm" "$CK/meta-ref.txt" || die 'inventarul referinței a eșuat sau a depășit limita.'
  log "  $(/usr/bin/wc -l < "$CK/meta-ref.txt" | /usr/bin/tr -d ' ') intrări"
  if [[ $MODE == --preflight ]]; then
    if step 1200 'volumul viu față de referință' equiv_ref "$mpt" "$sm" "$TMPD/lv"; then log "  volum viu = referință ✓ (mtime diferit la $(/usr/bin/grep -c . "$TMPD/lv.mt") nume)"
    else /usr/bin/head -12 "$TMPD/lv.bad" 2>/dev/null | logf; die 'volumul viu nu este echivalent cu referința.'; fi
    log 'snapshoturi (toate rămân; nu se șterge nimic):'
    snaps "$DEV" | while IFS='|' read -r u n x; do [[ -n $u ]] || continue; pp=$(up "${u:0:8}"); rt=$(/usr/bin/grep "^$u|" "$TMPD/rt.now" | /usr/bin/cut -d'|' -f2)
      log "  $pp XID=$x RootTo=${rt:-?} $n$([[ $u == "$REFSNAP" ]] && echo '  [REFERINȚĂ ROLLBACK]')"; done
  fi
  hao_sigs "$sm" > "$CK/hao-sigs-ref.txt"; hao_sigs "$mpt" > "$CK/hao-sigs-viu.txt"
  /usr/bin/cmp -s "$CK/hao-sigs-ref.txt" "$CK/hao-sigs-viu.txt" && log 'atribute /usr/lib/hao: identice referință/viu ✓' || die 'atributele /usr/lib/hao diferă de referință.'
  for k in $KEEP_SNAPS; do kk=${k%%:*}
    /usr/bin/grep -qi "^$kk" <(snaps "$DEV") && log "  snapshot $kk (${k#*:}) prezent ✓ (recuperabil)" || die "snapshotul $kk (${k#*:}) NU e în listă: lanțul de rollback e incomplet."; done
  step 600 'inventar Preboot' tree_inv "$PBG" "$CK/preboot-inainte" || die 'inventarul Preboot a eșuat.'
  { /usr/bin/grep -i cryptex "$CK/preboot-inainte.sha"; /usr/bin/grep -i cryptex "$CK/preboot-inainte.big"; } > "$CK/cryptex-inainte.txt"
  [[ -s $CK/cryptex-inainte.txt ]] || die 'nu găsesc fișierele Cryptex în Preboot (rezerva 3: integritatea nu se poate verifica).'
  log "  Preboot: $(/usr/bin/wc -l < "$CK/preboot-inainte.meta" | /usr/bin/tr -d ' ') intrări; Cryptex: $(/usr/bin/wc -l < "$CK/cryptex-inainte.txt" | /usr/bin/tr -d ' ') fișiere ($(/usr/bin/grep -i cryptex "$CK/preboot-inainte.sha" | /usr/bin/grep -c .) cu SHA-256; $(/usr/bin/grep -i cryptex "$CK/preboot-inainte.big" | /usr/bin/grep -c .) imagini ≥512 MB, os.dmg/os.clone.dmg, doar prin mărime + mtime: faza 1 nu le atinge)"
  oc_list "$CK/meta-ref.txt" > "$CK/oclp-lista.txt"
  step 600 'hash OCLP/PSP/patcher' oc_hash "$sm" "$CK/oclp-lista.txt" "$CK/oclp-sha-inainte.txt" || die 'hash OCLP a eșuat.'
  [[ -s $CK/oclp-sha-inainte.txt ]] || die 'lista OCLP/PSP e goală (rezerva 3: integritatea nu se poate verifica).'
  log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$CK/oclp-lista.txt" | /usr/bin/tr -d ' ') fișiere cu hash salvat"
  # rezerva Installer (7): precondițiile (Cryptex, OCLP/PSP) intră în TOKEN; EFI nu (al proprietarului, decizia proprietar 08.12 15:10); dacă se schimbă între preflight și apply, tokenul nu mai corespunde
  PRE=$( { /bin/cat "$CK/cryptex-inainte.txt" "$CK/oclp-sha-inainte.txt"; } | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-16)
  log "  amprenta precondițiilor (Cryptex + OCLP/PSP; EFI exclus, al proprietarului): $PRE"
  TOKEN=$(printf '%s' "S14r1:$CUR_LIBHAO:$MODS:$(news):aot=$O_MAN_SHA:$Y_LINK:$G_SHA:$DEFS_CUR_SHA:$REFSNAP:$vuuid:$PRE:gg-snap-s14r1" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  RTOKEN=$(printf '%s' "S14r1:$CUR_LIBHAO:$MODS:$(news):aot=$O_MAN_SHA:$Y_LINK:$G_SHA:$DEFS_CUR_SHA:$REFSNAP:$vuuid:gg-snap-s14r1-rollback" | /usr/bin/shasum -a 256 | /usr/bin/cut -c1-10)
  printf 'PRE=%s\nTOKEN=%s\nRTOKEN=%s\n' "$PRE" "$TOKEN" "$RTOKEN" >> "$CK/ref.env"
fi

if [[ $MODE == --preflight ]]; then
  data_up >/dev/null 2>&1
  log ''; log "GG_SNAP_S14_PREFLIGHT=PASS (S14: module $MODS + O (cele $O_N cache-uri de pe Data = manifestul ${O_MAN_SHA:0:8}); avconferenced ${V_OLD:0:8}, libhao L10, K1n, identitate r5i, OBJC-GAP, symptomsd, libGGGap, Spotlight, ingress, definiții, Cryptex neatinse; nimic scris pe discul E; referințe în $CK)"
  log "TOKEN aplicare : $TOKEN"
  log "TOKEN rollback : $RTOKEN"
  log "Aplicare : bash ~/Desktop/Golden/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command --apply --approve $TOKEN"
  log "Rollback : bash ~/Desktop/Golden/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command --rollback --approve $RTOKEN"
  exit 0
fi

# ---------------------------------------------------------------- [C] scrierea (doar volumul de sistem)
log ''
if [[ $MODE == --apply ]]; then
  [[ $APPROVE == "$TOKEN" ]] || die 'tokenul lipsește sau nu corespunde celui din --preflight (sau s-a schimbat de atunci ceva din: fișiere, Cryptex, OCLP/PSP). Refă --preflight.'
  echo "$CK" > "$OUT/ultima-tranzactie.txt"; TX=open; COMP_DONE=0; jrn INCEPUT
  log '--- [C] APLICARE pe volumul de sistem (faza 1 nu scrie pe Data) ---'
  log 'izolez volumul de sistem de Data...'; data_down || die 'nu pot izola volumul de sistem de Data.'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  SPOTM=""; for x in $MODS; do case $x in C|D) SPOTM="$SPOTM $x";; esac; done   # S8: C, D nu sunt module
  for x in $MODS; do case $x in C|D) ;; *) put_new "$(mv_ $x REL)" || die "scrierea $(mv_ $x REL) a eșuat.";; esac; done
  if [[ -n $O_MAN_SHA ]]; then SYS_TOUCHED=1
    step 1800 "cele $O_N cache-uri în $O_DIR (exact setul manifestului, fără resturi)" aot_put "$mpt/$O_DIR" "$TMPD/aot" "$TMPD/aot-man.txt" || die "scrierea cache-urilor în $O_DIR a eșuat."
  fi
  if [[ " $MODS " == *" S "* ]]; then put_link || die "legătura $Y_REL nu a putut fi creată."; fi
  if [[ -n $SPOTM ]]; then   # Spotlight: dacă o scriere e refuzată, se readuc toate 3 ca în referință și tranzacția continuă fără ele
    SPOT_OK=1; for x in $SPOTM; do put_new "$(mv_ $x REL)" || { SPOT_OK=0; break; }; done
    if [[ $SPOT_OK == 0 ]]; then
      log "  Spotlight: o scriere a fost refuzată; readuc X, C, D ca în referință și continui doar cu celelalte module"
      for x in $SPOTM; do if [[ -n $(mv_ $x OLD) ]]; then swap_from_ref "$mpt" "$(mv_ $x REL)" "$sm" || die "nu pot readuce $(mv_ $x REL)."
        else remove_new "$mpt" "$(mv_ $x REL)" || die "nu pot scoate $(mv_ $x REL)."; fi; done
      /bin/rm -f "$mpt"/usr/lib/hao/.gg-xc-* 2>/dev/null
      MODS=$(printf '%s\n' $MODS | /usr/bin/grep -v -x -E 'X|C|D' | /usr/bin/tr '\n' ' ' | /usr/bin/sed 's/ *$//'); SYSF=""; for x in $MODS; do SYSF="${SYSF:+$SYSF }$(mv_ $x REL)"; done
      log "SPOTLIGHT_NEAPLICAT: fișierele Spotlight readuse ca în referință; module rămase: $MODS"; jrn SPOTLIGHT_NEAPLICAT
    fi
  fi
  jrn FISIERE_OK
  log '  verificări înainte de bless:'
  [[ $(sha "$mpt/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log '    usr/libexec/hao neatins ✓' || die 'usr/libexec/hao diferă de referință.'
  if [[ " $MODS " == *" L "* ]]; then [[ $(sha "$mpt/$L_REL") == "$L_NEW" ]] && log "    libhao = $L_NAME ${L_NEW:0:8} ✓" || die 'libhao nu e cel fixat.'
  else [[ $(sha "$mpt/$L_REL") == "$CUR_LIBHAO" ]] && log "    libhao ${CUR_LIBHAO:0:8} neatins ✓" || die 'libhao s-a schimbat.'; fi
  [[ $(sha "$mpt/$G_REL") == "$G_SHA" ]] && log '    ingress R4 c79544cf neatins ✓' || die 'ingress-ul s-a schimbat.'
  for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$mpt/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] || die "$L diferă de referință."; done; log '    trusted-cdhashes, stub-identities, install.json neatinse ✓'
  refif_ok "$mpt" && log '    if/: cele 9 unități neatinse ✓' || die 'if/ s-a schimbat.'
  if [[ -n $O_MAN_SHA ]]; then step 1200 "$O_DIR față de manifest" aot_check "$mpt/$O_DIR" "$TMPD/aot-man.txt" \
    && log "    $O_DIR: exact cele $O_N cache-uri din manifest (sha256, root:wheel 644, fără flags, ACL, xattr) ✓" || die "$O_DIR nu corespunde manifestului."; fi
  step 1200 'diferența completă față de referință' diff_vs_ref "$mpt" "$TMPD/pre" || die 'diferența față de referință a eșuat sau a depășit limita.'
  log "    în setul așteptat: $(/usr/bin/grep -c . "$TMPD/pre.hao"); ALTELE: $(/usr/bin/grep -c . "$TMPD/pre.other") (așteptat 0)"
  [[ ! -s $TMPD/pre.other ]] || { /usr/bin/head -10 "$TMPD/pre.other" | logf; die 'modificări în afara setului așteptat.'; }
elif [[ $MODE == --rollback ]]; then
  [[ $APPROVE == "$RTOKEN" ]] || die 'tokenul de rollback lipsește sau nu corespunde.'
  TX=rollback
  log "--- [C] ROLLBACK pe volumul de sistem: modulele $MODS din $REF_SHORT (Data neatins) ---"
  data_down || die 'nu pot izola volumul de sistem de Data.'
  /sbin/mount -uw "$mpt" || die 'nu pot remonta volumul cu scriere.'
  restore_all "$mpt" "$sm" || die 'restaurarea din referință a eșuat.'
fi

# ---------------------------------------------------------------- [D] updatePreboot + bless
if [[ $MODE == --apply || $MODE == --rollback ]]; then
  log '--- [D] updatePreboot + bless --create-snapshot ---'
  snaps "$DEV" > "$TMPD/snaps-pre-D.txt"
  data_up || die 'nu pot remonta Data înainte de updatePreboot.'
  STAGE=preboot; [[ $MODE == --apply ]] && jrn PREBOOT_IN_LUCRU
  pb_release
  step 1200 'updatePreboot' run_updatepreboot; uprc=$?
  /usr/bin/tail -2 "$OUT/updatePreboot-$stamp.log" 2>/dev/null | logf
  [[ $uprc == 0 ]] || die "updatePreboot a eșuat (rc=$uprc)."
  step 600 'bless --create-snapshot' run_bless; brc=$?
  /usr/bin/tail -2 "$OUT/bless-$stamp.log" 2>/dev/null | logf
  newsnap=$(/usr/bin/comm -13 <(/usr/bin/cut -d'|' -f1 "$TMPD/snaps-pre-D.txt" | /usr/bin/sort) <(snaps "$DEV" | /usr/bin/cut -d'|' -f1 | /usr/bin/sort))
  if [[ -n $newsnap ]]; then TX=snapshot; jrn "SNAPSHOT $newsnap"; fi
  [[ $brc == 0 ]] || die "bless a eșuat (rc=$brc)."
  log "  snapshot nou: $newsnap"
fi

# ---------------------------------------------------------------- [E] verificare
log ''; log '--- [E] VERIFICARE ---'
ok=1
rootto "$DEV" > "$TMPD/rt.after"
rt=$(/usr/bin/grep '|true$' "$TMPD/rt.after" | /usr/bin/cut -d'|' -f1)
log "RootTo=true: ${rt:-niciunul}; snapshoturi: $(/usr/bin/wc -l < "$TMPD/rt.after" | /usr/bin/tr -d ' ')"
[[ $(/usr/bin/grep -c '|true$' "$TMPD/rt.after") == 1 && -n $rt && $rt != "$REFSNAP" ]] && log '  RootTo = snapshot nou ✓' || { log '  RootTo nu indică exclusiv un snapshot nou ✗'; ok=0; }
/usr/bin/grep -q "^$REFSNAP|" "$TMPD/rt.after" && log "  referința $REFSNAP păstrată ✓" || { log "  LIPSEȘTE referința $REFSNAP ✗"; ok=0; }
/usr/bin/comm -23 <(/usr/bin/cut -d'|' -f1 "$REF/rootto-inainte.txt" | /usr/bin/sort) <(/usr/bin/cut -d'|' -f1 "$TMPD/rt.after" | /usr/bin/sort) > "$TMPD/lipsa.txt"   # S8: nu se șterge niciun snapshot
[[ -s $TMPD/lipsa.txt ]] && { log '  un snapshot de dinainte lipsește ✗'; ok=0; } || log '  niciun snapshot de dinainte șters (0B3BFE8B, 3DA267B4, 41290CA7, 84C69357, C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5 prezente) ✓'
rname=$(snaps "$DEV" | /usr/bin/grep "^$rt|" | /usr/bin/cut -d'|' -f2)
ns=$(mnt_snap "$DEV" "$rname") || { log '  nu pot monta snapshotul selectat ✗'; ok=0; ns=""; }
ROLLED=0; [[ $MODE == --rollback || ( $MODE == --verify && $(/bin/cat "$CK/stare.txt" 2>/dev/null) == ROLLBACK ) ]] && ROLLED=1
if [[ -n $ns ]]; then
  if [[ $ROLLED == 1 ]]; then
    for r in $SYSF $L_REL $G_REL; do [[ $(sha "$ns/$r") == "$(sha "$sm/$r")" ]] && log "  $r = $REF_SHORT ✓" || { log "  $r ≠ $REF_SHORT ✗"; ok=0; }; done
    [[ -z $O_MAN_SHA || "$(aot_list "$ns/$O_DIR")" == "$(aot_list "$sm/$O_DIR")" ]] && log "  $O_DIR = $REF_SHORT ($(nfiles "$ns/$O_DIR") fișiere) ✓" || { log "  $O_DIR ≠ $REF_SHORT ✗"; ok=0; }
    step 1200 "snapshotul nou față de $REF_SHORT" equiv_ref "$ns" "$sm" "$TMPD/rb" && log "  rollback: conținut identic cu $REF_SHORT ✓" || { log "  rollback: diferențe față de $REF_SHORT ✗"; /usr/bin/head -8 "$TMPD/rb.bad" 2>/dev/null | logf; ok=0; }
  else
    for r in $SYSF; do w=$(new_of "$r")
      if [[ $r == "$Y_REL" ]]; then [[ -L $ns/$r && $(/usr/bin/readlink "$ns/$r") == "$Y_LINK" && $(sha "$ns/$r") == "$w" && $(/usr/bin/stat -f '%u:%g' "$ns/$r") == 0:0 ]] && log "  $r -> $Y_LINK (${w:0:12}), root:wheel ✓" || { log "  $r: legătura lipsește sau e greșită ✗"; ok=0; }; continue; fi
      [[ $(sha "$ns/$r") == "$w" && "$(attr_sig "$ns/$r")" == "$(attr_sig "$(attr_src "$r")")" ]] && log "  $r = ${w:0:12}, atribute ca în referință ✓" || { log "  $r: hash sau atribute greșite ✗"; ok=0; }; done
    [[ $(sha "$ns/$G_REL") == "$G_SHA" ]] && log '  ingress = c79544cf (neschimbat) ✓' || { log '  ingress schimbat ✗'; ok=0; }
    if [[ " $MODS " != *" L "* ]]; then [[ $(sha "$ns/$L_REL") == "$CUR_LIBHAO" ]] && log "  libhao = ${CUR_LIBHAO:0:8} (neschimbat) ✓" || { log '  libhao schimbat ✗'; ok=0; }; fi
    if [[ " $MODS " != *" V "* ]]; then [[ $(sha "$ns/$V_REL") == "$V_OLD" ]] && log "  avconferenced = ${V_OLD:0:8} (neschimbat, încarcă garda) ✓" || { log '  avconferenced schimbat ✗'; ok=0; }; fi
    [[ $(sha "$ns/usr/libexec/hao") == "$(sha "$sm/usr/libexec/hao")" ]] && log '  usr/libexec/hao = referință ✓' || { log '  usr/libexec/hao ≠ referință ✗'; ok=0; }
    for L in trusted-cdhashes stub-identities install.json; do [[ $(sha "$ns/usr/lib/hao/$L") == "$(sha "$sm/usr/lib/hao/$L")" ]] || { log "  $L ≠ referință ✗"; ok=0; }; done
    refif_ok "$ns" && log '  if/: cele 9 unități ca în referință ✓' || { log '  if/ diferit ✗'; ok=0; }
    if [[ -n $O_MAN_SHA ]]; then
      if [[ -s $TMPD/aot-man.txt ]] && step 1200 "$O_DIR în snapshotul nou față de manifest" aot_check "$ns/$O_DIR" "$TMPD/aot-man.txt"; then
        log "  $O_DIR: exact cele $O_N cache-uri din manifestul ${O_MAN_SHA:0:8} (sha256, root:wheel 644, fără flags, ACL, xattr) ✓"
      else log "  $O_DIR diferit de manifest ✗"; ok=0; fi
      [[ $(/usr/bin/stat -f '%u:%g %Lp' "$ns/$O_DIR") == '0:0 755' && -z $(/bin/ls -lde "$ns/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] && log "  $O_DIR: root:wheel 755, fără ACL ✓" || { log "  $O_DIR: proprietar, mod sau ACL greșit ✗"; ok=0; }
    fi
  fi
  step 600 'hash OCLP/PSP/patcher' oc_hash "$ns" "$REF/oclp-lista.txt" "$TMPD/oclp-dupa.txt"
  /usr/bin/cmp -s "$REF/oclp-sha-inainte.txt" "$TMPD/oclp-dupa.txt" && log "  OCLP/PSP/patcher: $(/usr/bin/wc -l < "$TMPD/oclp-dupa.txt" | /usr/bin/tr -d ' ') fișiere identice ✓" || { log '  OCLP/PSP/patcher diferit ✗'; ok=0; }
fi
if pb_mount && [[ -d ${PBG:-} ]]; then
  step 600 'inventar Preboot după' tree_inv "$PBG" "$TMPD/pb-dupa"
  { /usr/bin/grep -i cryptex "$TMPD/pb-dupa.sha"; /usr/bin/grep -i cryptex "$TMPD/pb-dupa.big"; } > "$TMPD/cx.txt"
  /usr/bin/cmp -s "$REF/cryptex-inainte.txt" "$TMPD/cx.txt" && log "  Cryptex: neschimbat ($(/usr/bin/grep -c . "$TMPD/cx.txt") fișiere: cele mici prin SHA-256, os.dmg/os.clone.dmg prin mărime + mtime; nu e o identitate criptografică integrală) ✓" || { log '  Cryptex diferit ✗'; ok=0; }
  tree_cmp "$REF/preboot-inainte" "$TMPD/pb-dupa" && log '  restul Preboot: identic' || log '  restul Preboot: regenerat de updatePreboot (informativ)'
else log '  Preboot: nu pot monta pentru verificare (Cryptex NOT_VERIFIED) ✗'; ok=0; fi
[[ $(sha "$sm/$L_REL") == "$CUR_LIBHAO" && $(sha "$sm/$K_REL") == "$K_OLD" && $(sha "$sm/$I_REL") == "$I_OLD" && $(sha "$sm/$M_REL") == "$M_OLD" && $(sha "$sm/$X_REL") == "$X_OLD" && $(sha "$sm/$S_REL") == "$S_OLD" && $(sha "$sm/$V_REL") == "$V_OLD" && $(sha "$sm/$A_REL") == "$A_OLD" && -L $sm/$Y_REL && $(/usr/bin/readlink "$sm/$Y_REL") == "$Y_LINK" && $(nfiles "$sm/$O_DIR") == "$O_REF_N" ]] && refif_ok "$sm" && log "  referința $REFSNAP intactă ✓" || { log '  referința s-a schimbat ✗'; ok=0; }
efisha=$(/bin/cat "$REF/efi.sha256" 2>/dev/null); efi_check || ok=0
# --- Data (doar citire)
if data_attach ro; then
  dd="$DMP/$DREL"
  [[ $(defs_vmax "$dd") == "$DEFS_CUR_V" && $(sha "$dd/26B131-$DEFS_CUR_V.haodefs") == "$DEFS_CUR_SHA" && $(sha "$dd/26B131-$DEFS_PREV_V.haodefs") == "$DEFS_PREV_SHA" ]] \
    && log "  definiții: activ 26B131-$DEFS_CUR_V (${DEFS_CUR_SHA:0:12}), neatinse ✓" || { log '  definiții: starea greșită ✗'; ok=0; }
  log "  AOT (informativ, neatins): $(/usr/bin/find "$DMP/private/var/db/hao" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ') cache-uri în private/var/db/hao"
  data_release
else log '  nu pot monta Data pentru verificare ✗'; ok=0; fi

log ''
if [[ $ok == 1 ]]; then
  case $MODE in
    --apply)
      TX=committed; jrn COMMIS
      EV="$CK/GG-S14-tranzactie.json"
      {
        printf '{\n  "schema": "gg-r5-tranzactie/1",\n  "faza": "S14",\n  "creat": "%s",\n  "tranzactie": "%s",\n' "$(/bin/date -u '+%FT%TZ')" "$(/usr/bin/basename "$CK")"
        printf '  "volum": {"nume": "%s", "uuid": "%s"},\n  "snapshot_referinta": "%s",\n  "snapshot_nou": "%s",\n' "$VOL_NAME" "$vuuid" "$REFSNAP" "$rt"
        if [[ " $MODS " == *" L "* ]]; then LJ="inlocuit de $L_NAME (vezi module); inainte $CUR_LIBHAO"; AJ="Data neatinsa; cache-urile v10 ale libhao-ului anterior invechite (generatia libhao), refacute de hao.aot --auto dupa primul login"; else LJ=$CUR_LIBHAO; AJ="Data neatinsa (sursa copiei de sistem, doar citita); copia de sistem: vezi aot_sistem"; fi
        printf '  "neschimbate": {"libhao": "%s", "libhao_uuid": "%s", "ingress": "%s", "hao": "%s", "install_json": "%s", "trusted_cdhashes": "%s", "stub_identities": "%s", "if_unitati": %d, "definitii": "26B131-%s %s", "aot": "%s", "identitate_dupa": "%s", "objc_gap": "%s", "symptomsd": "%s", "kepler_dupa": "%s", "libGGGap": "legatura simbolica -> %s", "cryptex": "neatins (perechea S4 7cf929cb, adaptorul 4DEF3949)", "efi": "%s"},\n' "$LJ" "$CUR_LIB_UUID" "$G_SHA" "$(sha "$ns/usr/libexec/hao")" "$(sha "$ns/usr/lib/hao/install.json")" "$(sha "$ns/usr/lib/hao/trusted-cdhashes")" "$(sha "$ns/usr/lib/hao/stub-identities")" "$NOLD" "$DEFS_CUR_V" "$DEFS_CUR_SHA" "$AJ" "$(sha "$ns/$I_REL")" "$(sha "$ns/$X_REL")" "$(sha "$ns/$S_REL")" "$(sha "$ns/$K_REL")" "$(/usr/bin/readlink "$ns/$Y_REL")" "${efisha:-NOT_VERIFIED}"
        printf '  "module": {'; sep=""; for x in $MODS; do printf '%s"%s": {"cale": "/%s", "inainte": "%s", "dupa": "%s"}' "$sep" "$(mv_ $x NAME)" "$(mv_ $x REL)" "$(mv_ $x OLD)" "$(mv_ $x NEW)"; sep=", "; done
        printf '},\n'
        printf '  "aot_sistem": {"cale": "/%s", "manifest": "%s", "fisiere": %s, "octeti": %s, "generatie_libhao": "%s", "sursa": "Data /%s (neatinsa)", "inainte": "%s fisiere (referinta)", "regula": "exact setul manifestului; ce nu e in manifest se scoate la fiecare tranzactie (fara resturi)"},\n' "$O_DIR" "$O_MAN_SHA" "$O_N" "$O_BYTES" "$O_GEN" "$O_SRC_REL" "$O_REF_N"
        printf '  "preconditii": "%s",\n  "rollback_ordine": "GG-S14-Instalare --revenire (GG-SNAPSHOT-S14 --rollback: libGGAVCGuard r1 din 0B3BFE8B, usr/lib/hao/aot gol ca in 0B3BFE8B, snapshot nou cu continutul S13); Cryptex si Data neatinse de S14"\n}\n' "$(/usr/bin/awk -F= '$1=="PRE"{print $2}' "$CK/ref.env")"
      } > "$EV"
      /bin/cp "$EV" "$GD/GG-S14-tranzactie.json"
      log "dovada tranzacției: $GD/GG-S14-tranzactie.json"
      log "GG_SNAP_S14_APLICARE=PASS (S14; snapshot nou $rt selectat pentru pornire; module $MODS (garda AVC: $A_NAME ${A_OLD:0:8} -> ${A_NEW:0:8}) + O ($O_DIR: exact cele $O_N cache-uri din manifestul ${O_MAN_SHA:0:8}); avconferenced ${V_OLD:0:8}, libhao L10 ${CUR_LIBHAO:0:8}, K1n ${K_OLD:0:8}, identitate r5i ${I_OLD:0:8}, OBJC-GAP r1, symptomsd, libGGGap, Spotlight, ingress, definiții, Data și Cryptex neatinse; 0B3BFE8B, 3DA267B4, 41290CA7, 84C69357, C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55 și BE08ECE5 păstrate; niciun snapshot șters; OCLP/PSP neschimbate)."
      log "Pasul următor: discul în MacBook, pornire, apoi GG-S14-Dupa."
      log "Rollback (disc la iMac): bash ~/Desktop/Golden/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command --rollback --approve $RTOKEN";;
    --rollback) jrn ROLLBACK; log "GG_SNAP_S14_ROLLBACK=PASS (snapshot nou $rt = conținutul $REF_SHORT, selectat pentru pornire; Data neatins)";;
    --verify)   log "GG_SNAP_S14_VERIFICARE=PASS ($rt)";;
  esac
  exit 0
else
  [[ $MODE == --apply ]] && { TX=snapshot; jrn 'VERIFICARE_ESUATA'; }
  log "GG_SNAP_S14_${MODE#--}=FAIL — NU porni MacBook-ul; trimite raportul (rollback: --rollback --approve $RTOKEN)."
  exit 4
fi
