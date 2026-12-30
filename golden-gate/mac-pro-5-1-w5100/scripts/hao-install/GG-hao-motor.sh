#!/bin/bash
# GG-hao-motor r2 (27.12) - ruleaza ca root pe calculatorul pornit din Golden. r1 a dat PASS pe 27.12. Fara build, fara sume vechi fixate: orice Golden, orice Intel.
#   --aplica : schimba pe volumul de sistem numai fisierele HAO (nu Apple) din FISIERE.txt (cale|suma noua|nume) si face un singur snapshot nou.
# Ce e instalat se recunoaste dupa rol: fisierul nou trebuie sa aiba tot ce are cel vechi (functiile hao_ si reparatiile GG); altfel se opreste si spune ce ar lipsi.
# Intoarcerea: revenire.sh, pus in Preboot/GG-hao-N impreuna cu fisierele vechi; merge din Golden, din alt macOS si din Recovery.
# Orice nepotrivire inainte de scriere = oprire. Esec dupa scriere, inainte de snapshot = fisierele vechi se pun la loc.
# Nu atinge: Cryptex, EFI, Data, alte fisiere; nu sterge niciun snapshot.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
MOD="${1:-}"; AICI="$(cd "$(dirname "$0")" && pwd)"; D=usr/lib/hao; FT="$AICI/FISIERE.txt"; FL=/usr/share/firmlinks; RAD=/
W=""; LIVE=""; NM=""; OM=""; SCRIS=0; BLESS=0; G=""; GNOU=0
zi() { echo "[$(date +%T)] $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
info() { diskutil info -plist "$1" 2>/dev/null | plutil -extract "$2" raw - 2>/dev/null; }
jos() { umount "$1" 2>/dev/null || diskutil unmount "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
curat() { local m; sync; for m in "$NM" "$OM" "$LIVE"; do [ -z "$m" ] || jos "$m" || zi "nu pot demonta $m (dispare la repornire)"; done; NM=""; OM=""; LIVE=""
  [ -z "$W" ] || { rm -f "${W:?}"/*.txt "${W:?}"/*.plist "${W:?}"/*.log; rmdir "$W" 2>/dev/null; W=""; }; }
vechi() { local f v n l r=0; while IFS='|' read -r f v n l; do [ "$(sha "$LIVE/$f")" = "$v" ] || inloc "$G/veche-$l" "$LIVE/$f"; [ "$(sha "$LIVE/$f")" = "$v" ] || r=1; done < "$FT"; return $r; }   # fisierele vechi, la loc
fiecare() { local f v n l; while IFS='|' read -r f v n l; do "$1" "$f" "$v" "$n" "$l" </dev/null || return 1; done < "$FT"; }   # FUNCTIE pentru fiecare fisier din lista
stop() { zi "OPRIT: $*"
  if [ $BLESS = 1 ]; then zi "Snapshotul nou exista. Nu reporni pana nu trimiti raportul; intoarcerea: aceeasi comanda cu --revenire"
  else if [ $SCRIS = 1 ]; then vechi && zi "fisierele vechi sunt din nou la loc" || zi "ATENTIE: un fisier vechi nu s-a putut repune; pornirea ramane pe snapshotul de acum"; fi
    [ $GNOU = 0 ] || { rm -f "${G:?}/date.txt" "${G:?}/fisiere.txt" "${G:?}/revenire.sh" "${G:?}"/veche-*; rmdir "$G" 2>/dev/null; }; zi "Pornirea calculatorului NU s-a schimbat."; fi
  curat; echo "GG_PC_HAO=FAIL"; exit 1; }
lista() { local i=0 u; diskutil apfs listSnapshots -plist "$1" > "$W/ls.plist" 2>/dev/null || return 1   # punct de montare -> UUID|RootTo|nume
  while u=$(plutil -extract "Snapshots.$i.SnapshotUUID" raw "$W/ls.plist" 2>/dev/null); do
    echo "$u|$(plutil -extract "Snapshots.$i.RootTo" raw "$W/ls.plist" 2>/dev/null)|$(plutil -extract "Snapshots.$i.SnapshotName" raw "$W/ls.plist" 2>/dev/null)"; i=$((i+1)); done; [ $i -gt 0 ]; }
# sumele colectiei de nucleu (volumul de sistem si Preboot): numai citite, pentru raport; kextul din EFI este legat de ea
# locurile acoperite, citite direct: volumul fata de un snapshot al lui (intai cele nepornite), cu lista de fisiere, drepturi, ore si continut
amprenta() { ( cd "$1" || exit 1; while IFS= read -r p; do p="${p%/}"; [ -d "$p" ] || continue; find "$p" -xdev \( -type f -o -type l \) -exec stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g|%Y' {} +; find "$p" -xdev -type f -exec shasum -a 256 {} +; done < "$W/pm.txt" ) 2>/dev/null | sort; }
acoperite() { local n; amprenta "$LIVE" > "$W/ac1.txt"; [ -s "$W/ac1.txt" ] || return 0
  { cut -d'|' -f1,3 "$W/inainte.txt" | grep -v "^$REF|"; echo "$REF|$RN"; } | cut -d'|' -f2 > "$W/sn.txt"
  while IFS= read -r n; do OM=$(mktemp -d /private/tmp/gg-pco.XXXXXX) || return 1
    if mount_apfs -o rdonly,nobrowse -s "$n" "/dev/$DEV" "$OM" 2>"$W/m.log" </dev/null; then amprenta "$OM" > "$W/ac2.txt"; jos "$OM" </dev/null || return 1; OM=""
      if cmp -s "$W/ac1.txt" "$W/ac2.txt"; then zi "    $(grep -c '|' "$W/ac1.txt") fisiere acoperite de alte montari, comparate cu snapshotul $n: OK"; return 0; fi; zi "    fata de $n difera"
    else zi "    snapshotul $n nu se deschide: $(head -1 "$W/m.log")"; rmdir "$OM"; OM=""; fi; done < "$W/sn.txt"; return 1; }
nucleu() { local f; for f in "$LIVE" "$PB"/*/boot; do f="$f/System/Library/KernelCollections/BootKernelExtensions.kc"; [ ! -f "$f" ] || echo "KC $(sha "$f") $(stat -f %z "$f") $([ "${f#"$LIVE"}" = "$f" ] && echo preboot || echo sistem)"; done; }
ales() { lista "$LIVE" | grep '|true|' | cut -d'|' -f1; }
inloc() { local t="${2:?}.gg-pc" r=0; stat -f %Sf "$2" 2>/dev/null | grep -q restricted && r=1   # SURSA TINTA: inlocuire atomica, root:wheel 755
  cat "$1" > "$t" && xattr -c "$t" && chown 0:0 "$t" && chmod 755 "$t" && touch -r "$1" "$t" && [ "$(sha "$t")" = "$(sha "$1")" ] || { rm -f "${t:?}"; return 1; }
  [ ! -e "$2" ] || chflags norestricted "$2" 2>/dev/null; mv -f "$t" "$2" || { rm -f "${t:?}"; return 1; }
  [ $r = 0 ] || chflags restricted "$2" 2>/dev/null || zi "  restricted nu s-a putut repune (informativ)"; sync; }
# fisierele de sub DOSAR ale volumului de lucru fata de sistemul pornit: tip, marime, ora, drepturi, proprietar. Se sar fisierele din lista (verificate separat), legaturile spre Data si fisierele pe care bless le rescrie.
compara() { local x d; awk -F'\t' '{print "./" $2 "/"}' "$FL" > "$W/fl.txt"; [ -s "$W/fl.txt" ] || return 1
  ( cd "$LIVE" && find "$1" -xdev \( -type f -o -type l \) -print0 ) > "$W/cai.txt" 2>"$W/find.log" && [ -s "$W/cai.txt" ] || { head -5 "$W/find.log"; return 1; }
  for x in viu ref; do d="$LIVE"; [ $x = viu ] || d="$RAD"; ( cd "$d" && xargs -0 stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g' < "$W/cai.txt" ) > "$W/${x}0.txt" 2>/dev/null & done; wait
  for x in viu ref; do awk 'NR==FNR{p[++n]=$0; next} {for(i=1;i<=n;i++) if (index($0,p[i])==1) next; print}' "$W/fl.txt" "$W/${x}0.txt" \
    | grep -v -E '^\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)|^\./System/Library/CoreServices/(boot\.efi|[^|]*\.im4m|[^|]*\.efires|PlatformSupport\.plist|bootbase|\.disk_label)' | awk -F'|' -v L="$FT" 'BEGIN{while((getline l < L)>0){split(l,a,"|"); s["./" a[1]]=1}} !($1 in s)' | sort > "$W/$x.txt"; done
  # locurile acoperite pe sistemul pornit de alte montari (SimpleBCM pune EAPOLController si awdl_d2d): acolo "/" arata copiile lor, nu volumul. Se verifica separat, cu acoperite().
  mount | sed -nE 's/^.* on (\/.+) \(([^()]*)\)$/\2|\1/p' | grep -vE '(^|, )union(,|\|)' | cut -d'|' -f2- | awk '$0!="/"{print "." $0 "/"}' > "$W/pm.txt"; [ -s "$W/pm.txt" ] || return 1
  for x in viu ref; do awk 'NR==FNR{p[++n]=$0; next} {for(i=1;i<=n;i++) if (index($0,p[i])==1) next; print}' "$W/pm.txt" "$W/$x.txt" > "$W/$x.l.txt"; mv -f "$W/$x.l.txt" "$W/$x.txt"; done
  [ -s "$W/viu.txt" ] || return 1; comm -3 "$W/ref.txt" "$W/viu.txt" | sed 's/^	//' | cut -d'|' -f1 | sort -u > "$W/dif.txt"; }
[ "$MOD" = --aplica ] || { echo "se porneste din comanda de pe Mac Pro"; exit 2; }
[ -s "$FT" ] && ! grep -qvE '^usr/lib/hao/[A-Za-z0-9_.-]+\|[0-9a-f]{64}\|[A-Za-z0-9_.-]+$' "$FT" || { echo "FISIERE.txt nu e in regula"; exit 2; }
[ "$(id -u)" = 0 ] || stop "trebuie root"; W=$(mktemp -d /private/tmp/gg-pcw.XXXXXX) || { W=""; stop "nu pot face dosarul temporar"; }

# INLOCUITE.txt: functii interne legate de un singur macOS, inlocuite in fisierul nou de cele gasite dupa rol (_hao_native_callback_roles)
# numele functiilor hao_ si semnele reparatiilor GG dintr-un fisier: rolul lui, fara adrese si fara sume
rol() { grep -aoE '_hao_[A-Za-z0-9_]+|GG[-_][A-Z][A-Z0-9_-]+' "$1" | sort -u; }
zi "1/5 verific sistemul si discul"
RD=$(info / DeviceIdentifier); DEV="${RD%s*}"; REF=$(info / APFSSnapshotUUID); PD=$(info / BooterDeviceIdentifier)
VER="$(sw_vers -productVersion) ($(sw_vers -buildVersion))"; case "$VER" in 27.*) ;; *) stop "calculatorul nu e pornit din Golden Gate, ci din macOS $VER";; esac
[ -n "$REF" ] && [ -n "$DEV" ] || stop "sistemul pornit nu are snapshot; nu e o instalare Golden obisnuita"
VOL=$(info "$DEV" VolumeUUID); [ -n "$VOL" ] || stop "nu pot citi volumul de sistem $DEV"
PB=$(info "$PD" MountPoint); [ -n "$PB" ] || stop "nu gasesc Preboot"; N=2; while [ -e "$PB/GG-hao-$N" ]; do N=$((N+1)); done; G="$PB/GG-hao-$N"
M=$(info "$DEV" MountPoint); [ -z "$M" ] || stop "volumul de sistem e deja montat in $M; reporneste calculatorul si reia"
LIVE=$(mktemp -d /private/tmp/gg-pcv.XXXXXX) && mount_apfs -o nobrowse "/dev/$DEV" "$LIVE" 2>"$W/m.log" || { cat "$W/m.log"; stop "nu pot monta volumul de sistem"; }
lista "$LIVE" > "$W/inainte.txt" || stop "nu pot citi snapshoturile"
RN=$(grep "^$REF|" "$W/inainte.txt" | cut -d'|' -f3); [ -n "$RN" ] || stop "snapshotul pornit lipseste din lista"
SEL=$(ales); [ -z "$SEL" ] || [ "$SEL" = "$REF" ] || stop "e deja pregatit alt snapshot pentru pornire ($SEL); reporneste mai intai"
L=$(df -k "$LIVE" | awk 'END{print $4}'); [ "${L:-0}" -gt 5000000 ] || stop "prea putin spatiu liber"
FN="$FT"; FT="$W/fisiere.txt"; : > "$FT"; NOI=0      # lista de lucru: cale|suma de acum|suma noua|nume
while IFS='|' read -r f n l; do [ "$(sha "$AICI/$l")" = "$n" ] || stop "$l trimis nu e intreg"; [ -f "$LIVE/$f" ] || stop "/$f nu exista: HAO nu e instalat"
  rol "$LIVE/$f" > "$W/r1.txt"; rol "$AICI/$l" > "$W/r2.txt"; [ -s "$W/r1.txt" ] || stop "/$f nu arata ca o piesa HAO"
  comm -23 "$W/r1.txt" "$W/r2.txt" | grep -vxF -f "$AICI/INLOCUITE.txt" > "$W/r3.txt"; [ ! -s "$W/r3.txt" ] || { head -10 "$W/r3.txt"; stop "/$f instalat are ceva ce fisierul nou nu are (mai sus)"; }
  v=$(sha "$LIVE/$f"); [ "$v" = "$n" ] || NOI=$((NOI+1)); echo "$f|$v|$n|$l" >> "$FT"; zi "    /$f: $(comm -13 "$W/r1.txt" "$W/r2.txt" | tr '\n' ' ')in plus fata de cel instalat"; done < "$FN"
[ $NOI -gt 0 ] || stop "fisierele HAO noi sunt deja instalate"
[ "$(stat -f '%u:%g %Lp' "$LIVE/$D")" = "0:0 755" ] || stop "dosarul HAO nu e root:wheel 755"
zi "    Golden $VER, $DEV, $(grep -c . "$W/inainte.txt") snapshoturi, $((L/1048576)) GB liberi: OK"
zi "2/5 compar volumul cu sistemul pornit, 2-3 minute"
compara . || stop "comparatia volumului a esuat"; [ ! -s "$W/dif.txt" ] || { head -10 "$W/dif.txt"; stop "volumul difera de sistemul pornit in $(grep -c . "$W/dif.txt") fisiere"; }
zi "    $(grep -c . "$W/viu.txt") fisiere comparate: OK"
acoperite || stop "fisierele acoperite de alte montari nu s-au putut verifica"
nucleu > "$W/kc1.txt"; cat "$W/kc1.txt"
zi "3/5 scriu fisierele HAO"
pastreaza() { cat "$LIVE/$1" > "$G/veche-$4" && touch -r "$LIVE/$1" "$G/veche-$4" && [ "$(sha "$G/veche-$4")" = "$2" ]; }
pune() { inloc "$AICI/$4" "$LIVE/$1"; }
scris() { [ "$(stat -f '%u:%g %Lp' "$LIVE/$1")" = "0:0 755" ] && [ "$(sha "$LIVE/$1")" = "$3" ]; }
mkdir -p "$G" && GNOU=1 && printf 'VOL=%s\nREF=%s\nRN=%s\n' "$VOL" "$REF" "$RN" > "$G/date.txt" && [ "$(grep -c '=.' "$G/date.txt")" = 3 ] \
  && fiecare pastreaza && cat "$FT" > "$G/fisiere.txt" && [ "$(sha "$G/fisiere.txt")" = "$(sha "$FT")" ] \
  && cat "$AICI/GG-hao-revenire.sh" > "$G/revenire.sh" && chmod 755 "$G/revenire.sh" && [ "$(sha "$G/revenire.sh")" = "$(sha "$AICI/GG-hao-revenire.sh")" ] || stop "nu pot scrie datele de intoarcere"
SCRIS=1; fiecare pune || stop "fisierele nu s-au putut scrie"
compara ./usr/lib/hao || stop "comparatia de dupa scriere a esuat"; [ ! -s "$W/dif.txt" ] || { head -10 "$W/dif.txt"; stop "s-a schimbat altceva decat fisierele din lista"; }
fiecare scris || stop "un fisier scris nu e cel asteptat"
zi "    s-au schimbat numai cele $(grep -c . "$FT") fisiere ale lui HAO: OK"
zi "4/5 fac snapshotul nou"
bless --folder "$LIVE/System/Library/CoreServices" --bootefi --create-snapshot > "$W/bless.log" 2>&1; RC=$?
lista "$LIVE" > "$W/dupa.txt" || { [ $RC = 0 ] && BLESS=1; stop "nu pot reciti snapshoturile (bless cod $RC)"; }
cut -d'|' -f1 "$W/inainte.txt" | sort > "$W/a.txt"; cut -d'|' -f1 "$W/dupa.txt" | sort > "$W/b.txt"; NS=$(comm -13 "$W/a.txt" "$W/b.txt"); [ -z "$NS" ] || BLESS=1
[ $RC = 0 ] && [ "$(printf '%s\n' "$NS" | grep -c .)" = 1 ] || { tail -5 "$W/bless.log"; stop "bless nu a facut snapshotul (cod $RC)"; }
[ -z "$(comm -23 "$W/a.txt" "$W/b.txt")" ] || stop "a disparut un snapshot vechi"
zi "5/5 verific snapshotul nou"
[ "$(grep '|true|' "$W/dupa.txt" | cut -d'|' -f1)" = "$NS" ] || stop "snapshotul nou nu e ales pentru pornire"
NM=$(mktemp -d /private/tmp/gg-pcn.XXXXXX) && mount_apfs -o rdonly,nobrowse -s "$(grep "^$NS|" "$W/dupa.txt" | cut -d'|' -f3)" "/dev/$DEV" "$NM" 2>"$W/m.log" || stop "nu pot deschide snapshotul nou"
inauntru() { [ "$(sha "$NM/$1")" = "$3" ]; }
fiecare inauntru || stop "snapshotul nou nu are fisierele noi"
zi "    snapshotul nou $NS e ales pentru pornire; cele $(grep -c . "$W/a.txt") vechi sunt pastrate"
nucleu > "$W/kc2.txt"; if [ -s "$W/kc1.txt" ] && cmp -s "$W/kc1.txt" "$W/kc2.txt"; then zi "    colectia de nucleu: neschimbata"; else cat "$W/kc2.txt"; zi "    colectia de nucleu: SCHIMBATA sau necitita (informativ, vezi raportul)"; fi
curat; echo "SNAPSHOT_VECHI=$REF"; echo "SNAPSHOT_NOU=$NS"; echo "PREBOOT_UUID=$(info "$PD" VolumeUUID)"; echo "INTOARCERE=${G##*/}"; echo "GG_PC_HAO=PASS"
