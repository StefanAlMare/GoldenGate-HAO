#!/bin/bash
# GG-PYSPAWN-R2t-Teste — DOAR TESTE, fără compilarea HAO (GG-ISS-029, rețeta GG-CORE-SPAWN-ARMPREF r1, patch 4d7b10f8).
# Folosește imaginile lăsate de GG-R3-Build pe MacBook:  CONTROL = ~/Developer/GG-R3/priv/core/hao-r (fără ARMPREF),
#   CANDIDAT = ~/Developer/GG-R3/priv/full/hao-r (cu ARMPREF). Rulează DUPĂ GG-R3-Build (refuză dacă o compilare GG rulează).
# Compilează doar programele de probă mici (clang, ~3 min). Nimic instalat. Pe MacBook șterge la final ~/Developer/GG-PYSPAWN-R2t.
# CRITERIUL PASS (REZULTAT PYSPAWN-R2t: FAIL=0, toate liniile de mai jos PASS):
#   P1 python3.9 real: candidat PY-OK; P2–P5 preferință arm64 spre țintă doar-ARM (posix_spawn, posix_spawnp, archpref arm64e,
#   cu file actions): candidat exit=7 (control: eșec EBADARCH = defectul).
#   N1 țintă doar-x86 cu preferință arm64: candidat = control (refuz păstrat, nu se traduce)
#   N2 țintă universală cu x86_64 NATIV: candidat = control (refuz păstrat)
#   N3 listă onorabilă [arm64,x86_64] și N4 fără preferință: candidat = control (exit=7, neatinse)
#   N5 țintă doar-ARM cu SEMNĂTURĂ INVALIDĂ (octet modificat după codesign): candidatul cu preferința arm64 dă EXACT ce dă
#      controlul pe lansarea fără preferință (aceeași verificare de identitate/autorizare; preferința nu e bypass); dacă ruta
#      refuză ținta, și candidatul o refuză.
#   R1 regresie C arm64 prin candidat.
set -u
D="$HOME/Desktop/Golden/GG-PYSPAWN-R1"; TARGET="${1:-gg-user@192.0.2.10}"; STAMP=$(date +%Y%m%d-%H%M%S)
mkdir -p "$D/rapoarte"; OUT="$D/rapoarte/PYSPAWN-R2t-$STAMP.txt"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_PYSPAWN_R2t start $(date '+%F %T') țintă $TARGET"
perl -e 'alarm shift; exec @ARGV' 900 ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
M="$HOME/Developer/GG-PYSPAWN-R2t"; G="$HOME/Developer/GG-R3/priv"; H0="$G/core/hao-r"; H1="$G/full/hao-r"
fin(){ cd "$HOME" && rm -rf "${M:?}"; echo; echo "REZULTAT PYSPAWN-R2t: PASS=$PASS FAIL=$FAIL INFO=$INFO"; exit 0; }
stop(){ ko "STOP: $1"; fin; }
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
PYF=/Library/Developer/CommandLineTools/Library/Frameworks/Python3.framework/Versions/3.9
echo "=== pas 0: stare"
b=$(pgrep -f 'Developer/GG-(NSURL|AGGSPI|MODA|A-SEC|R3)/|cc1.*GG-' | tr '\n' ' '); [ -z "${b// /}" ] || stop "o compilare GG rulează încă (pid $b): rulează testele după ea"
for f in "$H0" "$H1" "$G/core/libhao.dylib" "$G/full/libhao.dylib" "$PYF/bin/python3.9"; do [ -e "$f" ] || stop "lipsește $f (GG-R3-Build a terminat?)"; done
for v in core full; do echo "  $v: libhao $(shasum -a 256 "$G/$v/libhao.dylib" | cut -c1-16)  identitate $(shasum -a 256 "$G/$v/libhao_identity.dylib" | cut -c1-16)  hao-r $(shasum -a 256 "$G/$v/hao-r" | cut -c1-16)"; done
[ "$(shasum -a 256 "$G/core/libhao.dylib" | cut -c1-16)" != "$(shasum -a 256 "$G/full/libhao.dylib" | cut -c1-16)" ] && ok "core ≠ full (ARMPREF e în full)" || stop "core și full sunt identice"
LC_ALL=C grep -q -a 'arm64 preference passed as x86_64' "$G/full/libhao.dylib" && ! LC_ALL=C grep -q -a 'arm64 preference passed as x86_64' "$G/core/libhao.dylib" && ok "ARMPREF doar în full" || ko "marcajul ARMPREF nu e unde trebuie"
rm -rf "$M"; mkdir -p "$M/pb" && cd "$M" || stop "nu pot crea $M"
echo "=== pas 1: programele de probă (≤5 min)"
cat > sp.c <<'C'
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <sys/wait.h>
#include <mach/machine.h>
extern char **environ;
int main(int argc, char **argv)
{
    if (argc < 3) return 2;
    const char *m = argv[1];
    posix_spawnattr_t a; posix_spawnattr_init(&a);
    posix_spawn_file_actions_t fa, *pfa = NULL;
    size_t oc = 0;
    cpu_type_t arm = CPU_TYPE_ARM64, two[2] = {CPU_TYPE_ARM64, CPU_TYPE_X86_64};
    cpu_subtype_t e = CPU_SUBTYPE_ARM64E;
    if (!strcmp(m, "spawn") || !strcmp(m, "spawnp") || !strcmp(m, "actions")) posix_spawnattr_setbinpref_np(&a, 1, &arm, &oc);
    else if (!strcmp(m, "archpref")) posix_spawnattr_setarchpref_np(&a, 1, &arm, &e, &oc);
    else if (!strcmp(m, "mixed")) posix_spawnattr_setbinpref_np(&a, 2, two, &oc);
    if (!strcmp(m, "actions")) { posix_spawn_file_actions_init(&fa); posix_spawn_file_actions_addopen(&fa, 1, "/dev/null", O_WRONLY, 0); pfa = &fa; }
    pid_t pid;
    int r = !strcmp(m, "spawnp") ? posix_spawnp(&pid, argv[2], pfa, &a, argv + 2, environ)
                                 : posix_spawn(&pid, argv[2], pfa, &a, argv + 2, environ);
    if (r) { printf("REZ rc=%d (%s)\n", r, strerror(r)); return 0; }
    int st; waitpid(pid, &st, 0);
    printf("REZ rc=0 %s=%d\n", WIFEXITED(st) ? "exit" : "semnal", WIFEXITED(st) ? WEXITSTATUS(st) : WTERMSIG(st));
    return 0;
}
C
printf '#include <stdio.h>\nint main(void){puts("GG-CHILD-OK");return 7;}\n' > ch.c
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c
t 180 clang -arch arm64 -isysroot "$SDK" sp.c -o sp || stop "sp"
t 120 clang -arch arm64 -isysroot "$SDK" ch.c -o child-arm || stop "child-arm"
t 120 clang -arch x86_64 -isysroot "$SDK" ch.c -o child-x86 || stop "child-x86"
t 120 clang -arch arm64 -arch x86_64 -isysroot "$SDK" ch.c -o child-uni || stop "child-uni"
t 120 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm || stop "c-arm"
cp child-arm pb/gg-child-arm; cp child-arm child-bad
# semnătură invalidă: un octet din __TEXT,__cstring („GG-CHILD-OK” → „GG-CHILD-OX”) schimbat DUPĂ semnare
perl -pi -e 's/GG-CHILD-OK/GG-CHILD-OX/' child-bad
codesign -v child-arm >/dev/null 2>&1 && echo "  child-arm: semnătură validă"; codesign -v child-bad >/dev/null 2>&1 && stop "child-bad are încă semnătură validă" || echo "  child-bad: semnătură INVALIDĂ ($(codesign -v child-bad 2>&1 | tail -1 | cut -c1-120))"
echo "  ținte: child-arm [$(lipo -archs child-arm)] child-x86 [$(lipo -archs child-x86)] child-uni [$(lipo -archs child-uni)]"
F="$(pwd -P)"
r(){ local h=$1; shift; t 20 "$h" -- "$@" 2>&1 | grep '^REZ' | tail -1 | cut -c5-; }
echo "=== pas 2: pozitive (control = core, candidat = full)"
oc=$(t 20 "$H0" -- "$PYF/bin/python3.9" -c 'print("PY-OK")' 2>&1 | grep -v 'unresolved import' | tail -1); on=$(t 20 "$H1" -- "$PYF/bin/python3.9" -c 'import platform;print("PY-OK",platform.machine())' 2>&1 | grep -v 'unresolved import' | tail -1)
echo "  P1 python3.9: control [$(printf '%s' "$oc" | cut -c1-160)] candidat [$on]"
case "$on" in PY-OK*) ok "P1 python3 pornește prin candidat";; *) ko "P1 python3 prin candidat: $on";; esac
printf '%s' "$oc" | grep -q 'Undefined error: 0' && inf "P1 control reproduce defectul" || inf "P1 control: $oc"
for m in spawn spawnp archpref actions; do
  tg="$F/child-arm"; [ $m = spawnp ] && tg=gg-child-arm
  c=$(PATH="$F/pb:$PATH" r "$H0" ./sp $m "$tg"); n=$(PATH="$F/pb:$PATH" r "$H1" ./sp $m "$tg")
  echo "  $m → doar-ARM: control [$c] candidat [$n]"
  [ "$n" = "rc=0 exit=7" ] && ok "P $m: candidatul lansează ținta ARM" || ko "P $m: candidat [$n]"
done
echo "=== pas 3: negative de autorizare (trebuie neschimbate)"
for cs in "N1 spawn child-x86" "N2 spawn child-uni" "N3 mixed child-arm" "N4 none child-arm" "N3b mixed child-x86"; do
  set -- $cs; c=$(r "$H0" ./sp $2 "$F/$3"); n=$(r "$H1" ./sp $2 "$F/$3")
  echo "  $1 $2 → $3: control [$c] candidat [$n]"
  [ -n "$c" ] && [ "$c" = "$n" ] && ok "$1 neschimbat" || ko "$1 diferă"
done
b0=$(r "$H0" ./sp none "$F/child-bad"); b1=$(r "$H1" ./sp spawn "$F/child-bad"); b2=$(r "$H0" ./sp spawn "$F/child-bad")
echo "  N5 semnătură invalidă: control fără preferință [$b0]  candidat cu arm64 [$b1]  control cu arm64 [$b2]"
[ -n "$b0" ] && [ "$b0" = "$b1" ] && ok "N5 candidatul cu preferința arm64 = ruta normală (aceeași verificare de identitate)" || ko "N5 candidatul diferă de ruta normală"
case "$b1" in "rc=0 exit=7") inf "N5 ruta normală (HaoExec + HAO instalat) rulează ținta cu semnătură invalidă și fără preferință: verificarea nu e a acestei rețete; preferința nu adaugă acces";; *) ok "N5 ținta cu semnătură invalidă rămâne refuzată [$b1]";; esac
o=$(t 20 "$H1" -- "$F/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "R1 regresie C arm64" || ko "R1 C arm64: $o"
fin
REMOTE
echo "GG_PYSPAWN_R2t gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"
