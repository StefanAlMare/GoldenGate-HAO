#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-CLT-SCOATERE.command R1 — rulează pe iMac. Copiază p5q/gg-c2u-clt-scoatere.sh pe P5Q și îl rulează
# cu sudo. Cere parola P5Q (ssh, o dată) și parola de administrator a P5Q (sudo, o dată). Jurnal: rapoarte/c2u-clt-<ora>.txt
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
T=gg-user@192.0.2.10
S=$R/p5q/gg-c2u-clt-scoatere.sh
S_SHA=bfaa6d11b0fe108e37eee05a2cfa3ac1bfa391a0a4c386fde986763552433771
[ "$(shasum -a 256 "$S" | cut -d' ' -f1)" = "$S_SHA" ] || { echo "OPRIT: SHA script"; exit 1; }
CP=$(mktemp -u /tmp/gg-c2u-clt-ssh.XXXXXX)
SO=(-o ConnectTimeout=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=5m)
L=$R/rapoarte/c2u-clt-$(date +%Y%m%d-%H%M%S).txt
scp -q "${SO[@]}" "$S" "$T:gg-c2u-clt-scoatere.sh" || { echo "OPRIT: nu pot copia pe P5Q (pornit? Remote Login?)"; exit 1; }
ssh -t "${SO[@]}" "$T" 'sudo /bin/bash ./gg-c2u-clt-scoatere.sh; rc=$?; rm -f ./gg-c2u-clt-scoatere.sh; exit $rc' 2>&1 | tee "$L"
ssh "${SO[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"
echo "Jurnal: $L"
