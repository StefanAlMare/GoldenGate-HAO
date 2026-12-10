#!/bin/bash
# GG-GENRES-R1a-Arbore — DOAR CITIRE. De ce ~/Developer/GG-R3/arbore nu mai are digestul R3 full c8fca352 (GG-GENRES-R1 oprită la pasul 1).
# Compară arborele cu manifestul fișier-cu-fișier al R3 full (GENRES-BARE-r1/R3-full-c8fca352.manifest), arată ce e în plus,
# ce lipsește și ce e modificat (cu data), și aduce pe iMac o arhivă doar cu fișierele diferite. Nu schimbă nimic pe MacBook.
set -u
D="$HOME/Desktop/Golden/GG-AIRDROP-R1"; MF="$D/GENRES-BARE-r1/R3-full-c8fca352.manifest"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte"; OUT="$D/rapoarte/GENRES-R1a-$S.txt"
CP="/tmp/gg-genres-r1a-%C"; SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m "$TARGET")
{
echo "GG_GENRES_R1a start $(date '+%F %T')"
[ "$(shasum -a 256 < "$MF" | cut -c1-64)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || { echo "STOP: manifestul lipsește sau nu are digestul c8fca352"; exit 1; }
echo ">>> Dacă MacBook-ul cere parola SSH, scrie-o."
"${SSH[@]}" 'rm -rf /tmp/gg-genres-r1a; mkdir -p /tmp/gg-genres-r1a' || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
scp -q -o ControlPath="$CP" "$MF" "$TARGET:/tmp/gg-genres-r1a/m0.txt" || { echo "STOP: copierea manifestului a eșuat"; exit 1; }
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
A="$HOME/Developer/GG-R3/arbore/hao-runtime-e0422273"; T=/tmp/gg-genres-r1a
cd "$A" || { echo "STOP: lipsește $A"; exit 0; }
find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 > $T/m1.txt
echo "digest acum: $(shasum -a 256 < $T/m1.txt | cut -c1-64) (R3 full = c8fca352…); fișiere: $(wc -l < $T/m1.txt | tr -d ' ') (R3 full: $(wc -l < $T/m0.txt | tr -d ' '))"
awk 'NR==FNR{h[$2]=$1;next} !($2 in h){print "+ "$2} ($2 in h) && h[$2]!=$1 {print "~ "$2}' $T/m0.txt $T/m1.txt > $T/dif.txt
awk 'NR==FNR{h[$2]=1;next} !($2 in h){print "- "$2}' $T/m1.txt $T/m0.txt >> $T/dif.txt
echo "diferențe (+ în plus, - lipsă, ~ modificat): $(wc -l < $T/dif.txt | tr -d ' ')"
while read -r k f; do if [ -e "$f" ]; then echo "  $k $f  [$(stat -f '%Sm, %z B' -t '%F %T' "$f")]"; else echo "  $k $f"; fi; done < $T/dif.txt | head -60
grep -v '^- ' $T/dif.txt | awk '{print $2}' > $T/lista.txt
[ -s $T/lista.txt ] && tar czf $T/dif.tgz -T $T/lista.txt 2>/dev/null && echo "arhiva fișierelor diferite: $(stat -f %z $T/dif.tgz) B"
echo "--- obiectele compilate"
echo "build/libhao.dylib: $(shasum -a 256 build/libhao.dylib 2>/dev/null | cut -c1-16) [$(stat -f '%Sm' -t '%F %T' build/libhao.dylib 2>/dev/null)]; instalat: $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16); priv/full: $(shasum -a 256 "$HOME/Developer/GG-R3/priv/full/libhao.dylib" 2>/dev/null | cut -c1-16)"
echo "cele mai noi 5 obiecte: $(ls -t build/*.o 2>/dev/null | head -5 | while read o; do echo -n "$(basename $o) [$(stat -f '%Sm' -t '%F %T' $o)] "; done)"
echo "conținutul ~/Developer/GG-R3: $(ls -A "$HOME/Developer/GG-R3" | tr '\n' ' ')"
echo "alte copii ale arborelui în ~/Developer: $(ls -d "$HOME"/Developer/*/arbore 2>/dev/null | tr '\n' ' ')"
EOF
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-genres-r1a/dif.tgz" "$D/rapoarte/GENRES-R1a-$S-dif.tgz" 2>/dev/null && echo "fișierele diferite: $D/rapoarte/GENRES-R1a-$S-dif.tgz"
"${SSH[@]}" 'rm -rf /tmp/gg-genres-r1a' 2>/dev/null; echo "pe MacBook nu rămâne nimic de la R1a"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_GENRES_R1a gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
