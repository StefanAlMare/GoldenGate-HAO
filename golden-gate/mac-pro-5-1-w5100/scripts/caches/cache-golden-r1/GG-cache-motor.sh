#!/bin/bash
# GG-cache-motor r1 - din GG-hao-motor r2. Ca root, pe Golden pornit, dupa GG-cache-pregatire.sh. Fara build si fara sume fixate: orice Golden, orice Intel.
#   --aplica : pune setul de cache-uri HAO pregatit in dosarul de cache-uri al lui HAO de pe volumul de sistem si face un singur snapshot nou.
# Nu schimba niciun fisier Apple si niciun program HAO. Intoarcerea: revenire.sh, pus in Preboot/GG-hao-N, in acelasi sir cu celelalte piese HAO.
# Orice nepotrivire inainte de scriere = oprire. Esec dupa scriere, inainte de snapshot = dosarul vechi se pune la loc, din sistemul pornit.
# Nu atinge: Cryptex, EFI, alte fisiere; nu sterge niciun snapshot. Pregatirea de pe Data se sterge numai dupa reusita.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
MOD="${1:-}"; AICI="$(cd "$(dirname "$0")" && pwd)"; D=usr/lib/hao; C=$D/aot; ST=/private/var/db/gg-hao-cache; FT=/dev/null; FL=/usr/share/firmlinks; RAD=/; SARI=""
W=""; LIVE=""; NM=""; OM=""; SCRIS=0; BLESS=0; G=""; GNOU=0
zi() { echo "[$(date +%T)] $*"; }
sha() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
info() { diskutil info -plist "$1" 2>/dev/null | plutil -extract "$2" raw - 2>/dev/null; }
jos() { umount "$1" 2>/dev/null || diskutil unmount "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
curat() { local m; sync; for m in "$NM" "$OM" "$LIVE"; do [ -z "$m" ] || jos "$m" || zi "nu pot demonta $m (dispare la repornire)"; done; NM=""; OM=""; LIVE=""
  [ -z "$W" ] || { rm -f "${W:?}"/*.txt "${W:?}"/*.plist "${W:?}"/*.log; rmdir "$W" 2>/dev/null; W=""; }; }
vechi() { rm -rf "${LIVE:?}/$C" "${LIVE:?}/$C.gg-nou" && cp -Rp "/$C" "$LIVE/$C" && citeste "$LIVE/$C" > "$W/repus.txt" && cmp -s "$W/repus.txt" "$W/acum.txt"; }   # dosarul vechi, la loc
stop() { zi "OPRIT: $*"
  if [ $BLESS = 1 ]; then zi "Snapshotul nou exista. Nu reporni pana nu trimiti raportul; intoarcerea: aceeasi comanda cu --inapoi"
  else if [ $SCRIS = 1 ]; then vechi && zi "dosarul vechi e din nou la loc" || zi "ATENTIE: dosarul vechi nu s-a putut repune; pornirea ramane pe snapshotul de acum"; fi
    [ $GNOU = 0 ] || { rm -f "${G:?}/date.txt" "${G:?}/revenire.sh"; rmdir "$G" 2>/dev/null; }; zi "Pornirea calculatorului NU s-a schimbat."; fi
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
# suma, marimea si numele fiecarui cache din DOSAR, in ordinea manifestului
citeste() { ( cd "$1" && perl -MDigest::SHA -e 'opendir(my $h,".") or exit 1; for (sort grep { !/^\.\.?$/ } readdir $h) { open(my $f,"<",$_) or exit 1; binmode $f; my $d=Digest::SHA->new(256); $d->addfile($f); printf "%s  %d  %s\n",$d->hexdigest,-s $f,$_ }' ); }
# fisierele de sub DOSAR ale volumului de lucru fata de sistemul pornit: tip, marime, ora, drepturi, proprietar. Se sar fisierele din lista (verificate separat), legaturile spre Data si fisierele pe care bless le rescrie.
compara() { local x d; awk -F'\t' '{print "./" $2 "/"}' "$FL" > "$W/fl.txt"; [ -s "$W/fl.txt" ] || return 1
  ( cd "$LIVE" && find "$1" -xdev \( -type f -o -type l \) -print0 ) > "$W/cai.txt" 2>"$W/find.log" && [ -s "$W/cai.txt" ] || { head -5 "$W/find.log"; return 1; }
  for x in viu ref; do d="$LIVE"; [ $x = viu ] || d="$RAD"; ( cd "$d" && xargs -0 stat -f '%N|%HT|%z|%m|%Mp%Lp|%u:%g' < "$W/cai.txt" ) > "$W/${x}0.txt" 2>/dev/null & done; wait
  for x in viu ref; do awk 'NR==FNR{p[++n]=$0; next} {for(i=1;i<=n;i++) if (index($0,p[i])==1) next; print}' "$W/fl.txt" "$W/${x}0.txt" \
    | grep -v -E '^\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)|^\./System/Library/CoreServices/(boot\.efi|[^|]*\.im4m|[^|]*\.efires|PlatformSupport\.plist|bootbase|\.disk_label)' | awk -F'|' -v L="$FT" 'BEGIN{while((getline l < L)>0){split(l,a,"|"); s["./" a[1]]=1}} !($1 in s)' | sort > "$W/$x.txt"; done
  # locurile acoperite pe sistemul pornit de alte montari (SimpleBCM pune EAPOLController si awdl_d2d): acolo "/" arata copiile lor, nu volumul. Se verifica separat, cu acoperite().
  mount | sed -nE 's/^.* on (\/.+) \(([^()]*)\)$/\2|\1/p' | grep -vE '(^|, )union(,|\|)' | cut -d'|' -f2- | awk '$0!="/"{print "." $0 "/"}' > "$W/pm.txt"; [ -s "$W/pm.txt" ] || return 1
  for x in viu ref; do awk 'NR==FNR{p[++n]=$0; next} {for(i=1;i<=n;i++) if (index($0,p[i])==1) next; print}' "$W/pm.txt" "$W/$x.txt" > "$W/$x.l.txt"; mv -f "$W/$x.l.txt" "$W/$x.txt"; done
  [ -s "$W/viu.txt" ] || return 1; comm -3 "$W/ref.txt" "$W/viu.txt" | sed 's/^	//' | cut -d'|' -f1 | sort -u > "$W/dif.txt"; [ -z "$SARI" ] || { grep -v "^\./$C/" "$W/dif.txt" > "$W/dif.l.txt"; mv -f "$W/dif.l.txt" "$W/dif.txt"; }; }
[ "$MOD" = --aplica ] || { echo "se porneste din comanda de pe Mac Pro"; exit 2; }
[ "$(id -u)" = 0 ] || stop "trebuie root"; [ -s "$ST/manifest.txt" ] || stop "setul de cache-uri nu e pregatit"; W=$(mktemp -d /private/tmp/gg-pcw.XXXXXX) || { W=""; stop "nu pot face dosarul temporar"; }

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
L=$(df -k "$LIVE" | awk 'END{print $4}'); T=$(du -sk "$ST/aot" | awk '{print $1}'); [ "${L:-0}" -gt $((T+5000000)) ] || stop "prea putin spatiu liber"
[ -d "$LIVE/$C" ] && [ ! -L "$LIVE/$C" ] && [ -d "/$C" ] || stop "HAO-ul instalat nu are dosarul de cache-uri /$C"
[ ! -e "$LIVE/$C.gg-nou" ] || stop "a ramas /$C.gg-nou dintr-o rulare intrerupta; trimite raportul"
citeste "$LIVE/$C" > "$W/acum.txt" || stop "nu pot citi /$C"; ! cmp -s "$W/acum.txt" "$ST/manifest.txt" || stop "setul acesta de cache-uri e deja instalat"
zi "    in /$C sunt acum $(grep -c . "$W/acum.txt") fisiere; se pun $(grep -c . "$ST/manifest.txt")"
[ "$(stat -f '%u:%g %Lp' "$LIVE/$D")" = "0:0 755" ] || stop "dosarul HAO nu e root:wheel 755"
zi "    Golden $VER, $DEV, $(grep -c . "$W/inainte.txt") snapshoturi, $((L/1048576)) GB liberi: OK"
zi "2/5 compar volumul cu sistemul pornit, 2-3 minute"
compara . || stop "comparatia volumului a esuat"; [ ! -s "$W/dif.txt" ] || { head -10 "$W/dif.txt"; stop "volumul difera de sistemul pornit in $(grep -c . "$W/dif.txt") fisiere"; }
zi "    $(grep -c . "$W/viu.txt") fisiere comparate: OK"
acoperite || stop "fisierele acoperite de alte montari nu s-au putut verifica"
nucleu > "$W/kc1.txt"
zi "3/5 scriu cache-urile"
mkdir -p "$G" && GNOU=1 && printf 'VOL=%s\nREF=%s\nRN=%s\nDOSAR=%s\n' "$VOL" "$REF" "$RN" "$C" > "$G/date.txt" && [ "$(grep -c '=.' "$G/date.txt")" = 4 ] \
  && cat "$AICI/GG-cache-revenire.sh" > "$G/revenire.sh" && chmod 755 "$G/revenire.sh" && [ "$(sha "$G/revenire.sh")" = "$(sha "$AICI/GG-cache-revenire.sh")" ] || stop "nu pot scrie datele de intoarcere"
SCRIS=1; N9="$LIVE/$C.gg-nou"; mkdir -m 755 "$N9" && ( cd "$ST/aot" && find . -maxdepth 1 -type f -print0 | xargs -0 -n 200 sh -c 'd="$1"; shift; cp "$@" "$d/"' sh "$N9" ) || stop "cache-urile nu s-au putut copia"
chown -R 0:0 "$N9" && find "$N9" -type f -exec chmod 644 {} + || stop "drepturile cache-urilor nu s-au putut pune"; find "$N9" -exec xattr -c {} + 2>/dev/null; sync
citeste "$N9" > "$W/scris.txt" && cmp -s "$W/scris.txt" "$ST/manifest.txt" || stop "cache-urile scrise nu sunt cele pregatite"
[ -z "$(find "$N9" \( ! -user 0 -o ! -group 0 -o -perm -020 -o -perm -002 \) -print | head -1)" ] || stop "drepturile cache-urilor nu sunt bune"
r1=0; stat -f %Sf "$LIVE/$C" | grep -q restricted && r1=1; chflags norestricted "$LIVE/$C" 2>/dev/null
rm -rf "${LIVE:?}/$C" && mv "$N9" "$LIVE/$C" || stop "dosarul de cache-uri nu s-a putut inlocui"
[ $r1 = 0 ] || chflags restricted "$LIVE/$C" 2>/dev/null || zi "  restricted nu s-a putut repune (informativ)"
SARI=1; compara ./usr/lib/hao || stop "comparatia de dupa scriere a esuat"; SARI=""; [ ! -s "$W/dif.txt" ] || { head -10 "$W/dif.txt"; stop "s-a schimbat altceva decat cache-urile"; }
zi "    s-a schimbat numai dosarul de cache-uri al lui HAO: OK"
zi "4/5 fac snapshotul nou"
bless --folder "$LIVE/System/Library/CoreServices" --bootefi --create-snapshot > "$W/bless.log" 2>&1; RC=$?
lista "$LIVE" > "$W/dupa.txt" || { [ $RC = 0 ] && BLESS=1; stop "nu pot reciti snapshoturile (bless cod $RC)"; }
cut -d'|' -f1 "$W/inainte.txt" | sort > "$W/a.txt"; cut -d'|' -f1 "$W/dupa.txt" | sort > "$W/b.txt"; NS=$(comm -13 "$W/a.txt" "$W/b.txt"); [ -z "$NS" ] || BLESS=1
[ $RC = 0 ] && [ "$(printf '%s\n' "$NS" | grep -c .)" = 1 ] || { tail -5 "$W/bless.log"; stop "bless nu a facut snapshotul (cod $RC)"; }
[ -z "$(comm -23 "$W/a.txt" "$W/b.txt")" ] || stop "a disparut un snapshot vechi"
zi "5/5 verific snapshotul nou"
[ "$(grep '|true|' "$W/dupa.txt" | cut -d'|' -f1)" = "$NS" ] || stop "snapshotul nou nu e ales pentru pornire"
NM=$(mktemp -d /private/tmp/gg-pcn.XXXXXX) && mount_apfs -o rdonly,nobrowse -s "$(grep "^$NS|" "$W/dupa.txt" | cut -d'|' -f3)" "/dev/$DEV" "$NM" 2>"$W/m.log" || stop "nu pot deschide snapshotul nou"
citeste "$NM/$C" > "$W/snap.txt" && cmp -s "$W/snap.txt" "$ST/manifest.txt" || stop "snapshotul nou nu are cache-urile noi"
zi "    snapshotul nou $NS e ales pentru pornire; cele $(grep -c . "$W/a.txt") vechi sunt pastrate"
nucleu > "$W/kc2.txt"; if [ -s "$W/kc1.txt" ] && cmp -s "$W/kc1.txt" "$W/kc2.txt"; then zi "    colectia de nucleu: neschimbata"; else cat "$W/kc2.txt"; zi "    colectia de nucleu: SCHIMBATA sau necitita (informativ, vezi raportul)"; fi
curat; rm -rf /private/var/db/gg-hao-cache || zi "pregatirea din /private/var/db/gg-hao-cache nu s-a putut sterge"; echo "SNAPSHOT_VECHI=$REF"; echo "SNAPSHOT_NOU=$NS"; echo "PREBOOT_UUID=$(info "$PD" VolumeUUID)"; echo "INTOARCERE=${G##*/}"; echo "GG_PC_HAO=PASS"
