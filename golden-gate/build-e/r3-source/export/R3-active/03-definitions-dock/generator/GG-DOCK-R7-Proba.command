#!/bin/bash
# GG-DOCK-R7-Proba — GG-ISSUE-11 (Dock/Cmd+Tab): R7 = R6 cu unitatea FUZIONATĂ (cele 4 înregistrări existente CGS/SLSInput* + cele 4 noi), pentru că unitatea SkyLight 21acabfa e deja instalată (255 B) și un fișier nou cu același nume ar înlocui-o. R5 a arătat că HAO ignoră HAO_IF_DIR pentru procesele „guarded” (calea CLI prin /usr/libexec/hao). R6 încorporează PRIVAT programul ARM cu stub-ul și libhao private din ~/Developer/GG-RECON-R1 (ca GG-VREME-P3) și îl rulează de două ori: fără unitate / cu unitatea candidat. Nimic nu se instalează.
# Întrebarea: când codul ARM cheamă _CPSEqualProcess (nativ x86_64) pentru două procese DIFERITE, primește w0 curat (0) sau murdar (≠0 = „egale”)?
# Precedent: __ISProcessIsRoot (GG-ICON-R3): rezultat bool doar în AL, w0 murdar, reparat cu „TYPED B” într-o unitate if/.
# DOAR CITIRE pe MacBook: compilează un program mic (C, arm64 + x86_64) în ~/Developer/GG-DOCK-R7, îl rulează, șterge tot. Nu atinge Dock-ul, sistemul sau /usr/lib/hao.
#   pas 0 (≤30 s)   context: snapshot, libhao, identitate
#   pas 1 (≤2 min)  compilez proba (clang -arch arm64 / -arch x86_64)
#   pas 2 (≤1 min)  4 aplicații pornite (ASN din lsappinfo); rulez nativ x86_64 = referința (doar AL contează) + imaginea și octeții funcției
#   pas 3 (≤2 min)  rulez arm64 prin HAO de 2 ori; număr perechile DIFERITE la care w0 ≠ 0 (fals „egale”) și cele EGALE la care w0 ≠ 1
#   pas 4           verdict + dovezi pe iMac + ZERO LEFTOVERS
# Progres live cu ora pe linii, test de viață în 30 s, puls la ~30 s fără linii noi (doar afișează; nu oprește nimic).
set -u
export LC_ALL=C   # sed/grep/tr pe octeți, nu pe UTF-8: ieșirile cu octeți ne-UTF8 nu mai blochează bucla
caffeinate -dimsu -w $$ >/dev/null 2>&1 &
D="$HOME/Desktop/Golden/GG-DOCK-R7/rapoarte"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Dock-R7-$STAMP.txt"; EV="$D/Dovezi-Dock-R7-$STAMP.tgz"
CP="/tmp/gg-dock7-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
W="$HOME/Developer/GG-DOCK-R7"
echo "VIATA_DOCK7 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_DOCK7_REMOTE_END; exit 1; }
caffeinate -dimsu -w $$ & CAF=$!
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
mkdir -p dovezi; DR="$HOME/Library/Logs/DiagnosticReports"; BGP=""
fin(){ for p in $BGP; do kill $p 2>/dev/null; done; kill $CAF 2>/dev/null
  echo; echo "REZULTAT: PASS=$PASS FAIL=$FAIL INFO=$INFO"
  echo "pas 4: arhivez dovezile"; t 60 tar czf /tmp/gg-dock7-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-dock7-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_DOCK7_REMOTE_END; exit 0; }
ask(){ rm -f "$W/ans-$1"; echo "@@ASK $1 $2"; s=$(date +%s); while [ ! -f "$W/ans-$1" ] && [ $(( $(date +%s)-s )) -lt ${3:-840} ]; do sleep 1; done
  A=$(cat "$W/ans-$1" 2>/dev/null | head -1); echo "răspuns owner ($1): ${A:-fără răspuns}"; }


echo "=== pas 0: context (≤30 s)"
echo "uptime: $(uptime | sed 's/.*up/up/'); snapshot: $(t 20 diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo "libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8), identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-8), if/: $(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' ') fișiere"

echo; echo "=== pas 1: compilez proba (≤2 min)"
cat > cps.c <<'C'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
#include <mach-o/loader.h>
typedef struct { uint32_t hi, lo; } PSN;
extern uint32_t _CPSEqualProcess(const PSN *, const PSN *);   /* tip lărgit intenționat: vedem tot registrul */
static void uuid_of(const void *p) {
    Dl_info d; if (!dladdr(p, &d)) { puts("IMAGINE dladdr eșuat"); return; }
    const struct mach_header_64 *h = d.dli_fbase; const struct load_command *lc = (const void *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
            printf("IMAGINE %s UUID ", d.dli_fname); for (int k = 0; k < 16; k++) printf("%02x", u[k]);
            printf(" simbol=%s\n", d.dli_sname ? d.dli_sname : "?"); return; }
        lc = (const void *)((const char *)lc + lc->cmdsize);
    }
}
int main(int argc, char **argv) {
#if defined(__x86_64__)
    const char *arch = "x86_64";
#else
    const char *arch = "arm64";
#endif
    void *f = dlsym(RTLD_DEFAULT, "_CPSEqualProcess");
    printf("ARH %s dlsym=%s\n", arch, f ? "da" : "nu");
#if defined(__x86_64__)
    if (f) { uuid_of(f); const uint8_t *b = f; printf("OCTETI "); for (int i = 0; i < 48; i++) printf("%02x", b[i]); printf("\n"); }
#endif
    int n = argc - 1 > 8 ? 8 : argc - 1; PSN p[8];
    for (int i = 0; i < n; i++) { p[i].hi = 0; p[i].lo = (uint32_t)strtoul(argv[i + 1], 0, 0); }
    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
        uint32_t r = _CPSEqualProcess(&p[i], &p[j]);
        uint32_t r2 = f ? ((uint32_t (*)(const PSN *, const PSN *))f)(&p[i], &p[j]) : 0;
        printf("PERECHE %s 0x%x 0x%x egale=%d import_w0=0x%08x dlsym_w0=0x%08x\n", arch, p[i].lo, p[j].lo, i == j, r, r2);
    }
    return 0;
}
C
t 90 xcrun clang -O1 -arch x86_64 cps.c -o cps-x86 -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
t 90 xcrun clang -O1 -arch arm64 cps.c -o cps-arm -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
[ -x cps-x86 ] && ok "compilat x86_64 ($(file -b cps-x86 | cut -c1-40))" || ko "compilarea x86_64 a eșuat"
[ -x cps-arm ] && ok "compilat arm64 ($(file -b cps-arm | cut -c1-40))" || ko "compilarea arm64 a eșuat"

mkdir -p ifdir
printf '%s' "SEFPSUYwMQACAAAAQAAAACGsq/q2zD7Jo89tTWtjf1oIAAAAGAAAAAABAACnAAAApwEAAAAAAADT/usncZI9CQEAAAAAAAAAAAAAAAAAAAAAAAJDAAAAABYAAAAAAAAAAAAAAAAAAAAAAAJDAAAAADAAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAEEAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAFMAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAGgAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAIIAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAJQAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAABfQ0dTSW5wdXRCdXR0b25TdGF0ZQBfQ0dTSW5wdXRNb2RpZmllcktleVN0YXRlAF9DUFNFcXVhbFByb2Nlc3MAX1NMUFNFcXVhbFByb2Nlc3MAX1NMU0lucHV0QnV0dG9uU3RhdGUAX1NMU0lucHV0TW9kaWZpZXJLZXlTdGF0ZQBfX0NQU0VxdWFsUHJvY2VzcwBfX1NMUFNFcXVhbFByb2Nlc3MA" | (base64 -D 2>/dev/null || base64 -d) > ifdir/21acabfab6cc3ec9a3cf6d4d6b637f5a
[ "$(shasum -a 256 ifdir/21acabfab6cc3ec9a3cf6d4d6b637f5a | cut -c1-16)" = 29112cb6cd9c4868 ] && ok "unitatea candidat scrisă în director privat (sha 29112cb6, FUZIONAT: 4 vechi + 4 noi)" || ko "unitatea candidat are alt hash"
mkdir -p d-fara d-U prog; cp ifdir/21acabfab6cc3ec9a3cf6d4d6b637f5a d-U/; chmod -R u+rwX,go+rX d-fara d-U
echo; echo "=== pas 2: referința nativă x86_64 (≤1 min)"
t 30 lsappinfo list > dovezi/ls.txt 2>&1
ASNS=$(grep -o 'ASN:0x0-0x[0-9a-f]*' dovezi/ls.txt | sed 's/ASN:0x0-//' | awk '!s[$0]++' | head -4 | tr '\n' ' ')
NUME=$(grep -o '^ *[0-9]*) "[^"]*" ASN' dovezi/ls.txt | head -4 | sed 's/^ *[0-9]*) //; s/ ASN//' | tr '\n' ' ')
echo "procese folosite (ASN): $ASNS = $NUME"
if [ -x cps-x86 ]; then t 30 ./cps-x86 $ASNS > dovezi/x86.txt 2>&1; echo "rc=$?"; grep -E "^(ARH|IMAGINE|OCTETI)" dovezi/x86.txt
  awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{split($6,a,"=");split($7,b,"="); v=hx(a[2]); lo=v%256; e=substr($5,7); if(lo!=e) bad++; n++; if(v!=lo) murdar++} END{printf "x86_64: %d perechi, octetul de jos corect la %d, registru cu biți în plus (murdar) la %d\n", n, n-bad, murdar}' dovezi/x86.txt
fi

echo; echo "=== pas 3: încorporare privată (≤2 min) și două rulări (≤1 min fiecare)"
R="$HOME/Developer/GG-RECON-R1"; S="$R/source"; P="$R/private"; CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
for f in "$S/tools/hao-embed" "$P/hao-stub" "$P/libhao.dylib"; do [ -e "$f" ] || { ko "lipsește $f (nu pot încorpora privat)"; fin; }; done
[ -n "$PY" ] || { ko "lipsește python3 MacPorts (pentru hao-embed)"; fin; }
W6="$PWD"; ( cd "$S" && t 120 $PY tools/hao-embed --stub "$P/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W6/prog/cps" "$W6/cps-arm" ) > dovezi/emb.log 2>&1
[ -x prog/cps ] && ok "încorporat privat: prog/cps" || { ko "hao-embed a eșuat: $(tail -3 dovezi/emb.log | tr -cd '[:print:]\n' | cut -c1-300)"; fin; }
for c in fara U; do
  t 60 env HAO_VERBOSE=1 HAO_IF_DIR="$W6/d-$c" ./prog/cps $ASNS > dovezi/arm-$c.txt 2> dovezi/arm-$c.err; r=$?
  echo "rularea „$c”: rc=$r; $(grep -c ^PERECHE dovezi/arm-$c.txt) perechi; linii despre unitate: $(grep -a -c -i '21acabfab6cc' dovezi/arm-$c.err)"
  grep -a -i '21acabfab6cc' dovezi/arm-$c.err | head -2 | cut -c1-220 | sed 's/^/    /'
  grep -a -i 'ignored (guarded' dovezi/arm-$c.err | head -1 | sed 's/^/    ATENȚIE: /'
  awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{e=substr($5,7); split($6,a,"="); split($7,b,"="); v=hx(a[2]); w=hx(b[2]);
       if(e==0 && v!=0) fi++; if(e==1 && v!=1) fe++; if(e==0 && w!=0) di++; n++; if(e==0 && v!=0 && shown<3){print "    FALS EGALE: " $3 " vs " $4 " w0=" a[2]; shown++}}
       END{printf "  %d perechi; DIFERITE „egale” (import): %d; EGALE greșit: %d; DIFERITE „egale” (dlsym): %d\n", n, fi+0, fe+0, di+0}' dovezi/arm-$c.txt
done
cnt(){ awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{e=substr($5,7); split($6,a,"="); if(e==0 && hx(a[2])!=0) c++} END{print c+0}' "$1"; }
F0=$(cnt dovezi/arm-fara.txt); F1=$(cnt dovezi/arm-U.txt)
echo; echo "fără unitate: $F0 greșeli; cu unitate: $F1 greșeli"
grep -a -c '4 records' dovezi/arm-U.err >/dev/null; echo "unitatea privată: $(grep -a -o '[0-9]* records, [0-9]* at their addresses' dovezi/arm-U.err | head -1) (aștept 8 records)"
if [ "$F0" -gt 0 ] && [ "$F1" = 0 ]; then echo "VERDICT: REPARAT PRIVAT — unitatea candidat curăță rezultatul ($F0 → 0)."
elif [ "$F0" = 0 ]; then echo "VERDICT: INCONCLUDENT — nici fără unitate nu apare defectul în programul încorporat (probă diferită de R4)."
else echo "VERDICT: NEREPARAT — cu unitatea tot $F1 greșeli (unitate neaplicată pe acest import sau alt nume)."; fi
fin
EOF
{
echo "GG_DOCK7 start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9]|SNAP-DUPA|DOCK-R1|DOCK-R2|DOCK-R4|DOCK-R5|DOCK-R6|DOCK-R7)/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-DOCK-R7" /tmp/gg-dock7.txt /tmp/gg-dock7-dovezi.tgz; mkdir -p "$HOME/Developer/GG-DOCK-R7"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-DOCK-R7/d.sh"; nohup bash "$HOME/Developer/GG-DOCK-R7/d.sh" > /tmp/gg-dock7.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_DOCK7" /tmp/gg-dock7.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-dock7.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-DOCK-R7 /tmp/gg-dock7.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_DOCK7_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 600); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-dock7.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new" | grep -v '\] @@ASK '; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$new" | grep '\] @@ASK ' | while IFS= read -r q; do
    key=$(printf '%s' "$q" | sed 's/.*@@ASK \([A-Z0-9]*\) .*/\1/'); txt=$(printf '%s' "$q" | sed 's/.*@@ASK [A-Z0-9]* //')
    afplay /System/Library/Sounds/Glass.aiff >/dev/null 2>&1 & printf '\a\n>>> %s\n>>> răspuns (apoi Enter): ' "$txt"; ans=""; read -t 840 -r ans </dev/tty; echo "[$(date +%T)] răspuns owner ($key): ${ans:-fără răspuns}"
    ans=$(printf '%s' "$ans" | tr -cd 'a-zA-Z0-9 ' | cut -c1-40)
    "${SSH[@]}" "printf '%s\n' '${ans:-gol}' > \$HOME/Developer/GG-DOCK-R7/ans-$key" </dev/null 2>/dev/null
  done
  printf '%s\n' "$chunk" | grep -q GG_DOCK7_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-dock7.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_DOCK7_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-dock7.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-dock7-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-dock7.txt /tmp/gg-dock7-dovezi.tgz; ls -d "$HOME/Developer/GG-DOCK-R7" /tmp/gg-dock7* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_DOCK7_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
