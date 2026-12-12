#!/bin/bash
# GG-BUILD-CURATARE-R1 — ZERO LEFTOVERS dupa probele Toolchain: arhiveaza pe iMac dovezile mici (jurnale, rezultate, JSON) din directoarele de test
# de pe MacBook, verifica arhiva, apoi sterge DOAR cele 7 directoare de test ~/Developer/GG-Build-* si jurnalele mele /tmp/gg*.log.
# NU atinge: ~/Developer/GoldenGateToolchain (serviciul Intel), ~/Developer/GoldenGateToolchain-Backups (rollback lansator), sistemul, libhao.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
TS=$(date +%Y%m%d-%H%M%S); ARH="$R/Dovezi-Build-E-$TS.tar.gz"; LOG="$R/Curatare-Build-E-R1-$TS.txt"; exec > >(tee -a "$LOG") 2>&1
DIRS="GG-Build-Validare GG-Build-Validare2 GG-Build-ProbaC GG-Build-Matrice GG-Build-SwiftPM GG-Build-GUI GG-Build-Release"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-cur-%r@%h -o ControlPersist=30m -o ConnectTimeout=10"
S(){ ssh $CM -T $MB "$@"; }
echo "-- parola MacBook (o data)"; S 'echo ok' >/dev/null || { echo "GG_CURATARE=FAIL ssh"; exit 1; }
echo "-- 1 inainte: dimensiuni"; S "cd ~/Developer && du -sh $DIRS 2>/dev/null; ls -l /tmp/ggbuild.log /tmp/ggbuild2.log /tmp/ggmatrice.log /tmp/ggrelease.log /tmp/ggspm.log 2>/dev/null"
echo "-- 2 arhiva dovezilor mici pe iMac: $ARH"
S "cd ~/Developer && find $DIRS -type f \( -name '*.log' -o -name '*.out' -o -name '*.json' -o -name '*.txt' -o -name '*.rc' -o -name 'Plan.json' -o -name 'Linker.jsonl' -o -name 'Invocari.log' \) -not -path '*/DerivedData/*' -not -path '*/.build/*' -not -path '*/Obiecte/*' -size -5M 2>/dev/null | tar -czf - -T - " > "$ARH"
N=$(tar -tzf "$ARH" 2>/dev/null | wc -l | tr -d ' ')
echo "fisiere in arhiva: $N ($(du -h "$ARH" | cut -f1))"
[ "$N" -gt 20 ] || { echo "GG_CURATARE=FAIL arhiva prea mica, nu sterg nimic"; exit 1; }
echo "-- 3 stergere (doar directoarele de test si jurnalele mele din /tmp)"
S "pgrep -fl 'ggmatrice.py|ggrelease.py|ggbuild-job|ggbuild2-job|ggspm-job' && { echo 'job inca activ, nu sterg'; exit 3; }; cd ~/Developer && rm -rf $DIRS && rm -f /tmp/ggbuild.log /tmp/ggbuild2.log /tmp/ggmatrice.log /tmp/ggrelease.log /tmp/ggspm.log; ls -d $DIRS 2>/dev/null || echo 'directoare de test: sterse'; ls -d ~/Developer/GoldenGateToolchain ~/Developer/GoldenGateToolchain-Backups"
echo "-- 4 procese ramase din toolchain-ul Xcode"; S "ps -axo pid,etime,comm | grep XcodeDefault.xctoolchain | grep -v grep || echo niciunul"
echo "GG_CURATARE=PASS  arhiva: $ARH"
