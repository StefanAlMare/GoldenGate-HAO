#!/bin/bash
S=/tmp/sim5; K=$S/home/GG-C2N/kit; export SIMST=$S/st GG_DEVR=$S/dev SIMTREE=$S/tree PATH=$S/bin:$PATH
R() { bash $K/GG-C2N-05-P5Q.sh "$@" 2>&1; }
tok() { cat $K/stare/token.txt; }
kitsum() { (cd $K && shasum -a 256 GG-C2N-05-P5Q.sh GG-C2N-05-CONTRACT.md GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256 > KIT.sha256); }
ind() { IFS='|' read -r PS RAW GZS GZB _ < $K/stare/copie.ok; printf '%s|%s|%s\n' "$GZS" "$RAW" "iMac:/Users/gg/sim" > $K/jurnale/copie-independenta.ok; }
chk() { # nume regex
  local out=$3 dsha=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16)
  if echo "$out" | grep -q "=FAIL" && echo "$out" | grep -Eq "$2" && ! echo "$out" | grep -q '=== SCRIERE'; then
    echo "NEG $1: OK  ($(echo "$out" | grep -m1 OPRIT | sed 's/.*OPRIT: //' | cut -c1-100)) dev=$dsha"
  else echo "NEG $1: ESEC"; echo "$out" | tail -5; fi; }
O=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16); echo "dev original $O"
$S/setup.sh >/dev/null; R --verificare >/dev/null; chk token-gresit 'TOKEN lipsă' "$(R --copie 000000000000)"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; sed -i 's/"boot": "1700000000"/"boot": "1700000555"/' $SIMST/state.json; chk repornit-intre 'repornit după copie' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; echo changed >> $S/tree/efi/EFI/OC/config.plist; chk efi-schimbat 'discul s-a schimbat' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; cp $S/dev/rdisk0s6 $S/dev/rdisk0s5; python3 -c "
import json;s=json.load(open('$SIMST/state.json'));p=s['parts'][4];p.update(attached=True,cont='disk3',content='00000000-0000-4000-8000-000000000008');json.dump(s,open('$SIMST/state.json','w'))"; chk doua-r271 'găsesc 2 containere' "$(R --verificare)"
$S/setup.sh >/dev/null; sed -i 's/R271_PSIZE=67108864/R271_PSIZE=245989638144/' $K/GG-C2N-B.conf; chk kit-conf-alterat 'nu corespund cu KIT.sha256' "$(R --verificare)"
kitsum; chk marime-gresita 'partiția R271 are' "$(R --verificare)"
$S/setup.sh >/dev/null; printf X | dd of=$K/GG-C2N-B.dmg bs=1 seek=100 conv=notrunc 2>/dev/null; chk imagine-alterata 'transfer corupt' "$(R --verificare)"
$S/setup.sh >/dev/null; rm $K/GG-C2N-B.installed-meta.txt; chk dependenta-lipsa 'kitul e incomplet' "$(R --verificare)"
$S/setup.sh >/dev/null; out=$(SIM_DF_SMALL=1 R --verificare); echo "$out" | grep -q 'NU ajunge' && echo "  (verificare: loc insuficient semnalat)"; chk spatiu-insuficient 'nu ajungea' "$(R --copie $(tok))"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; chk copie-exista 'există deja o copie' "$(R --verificare)"
$S/setup.sh >/dev/null; R --verificare >/dev/null; out=$(SIM_UNMOUNT_FAIL=1 R --copie $(tok)); chk demontare-esuata 'nu pot demonta volumele' "$out"; ls $S/home/GG-C2N/copie-R271/ 2>/dev/null | grep -q gz && echo '  gz creat?!'
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; out=$(SIM_ASR_FAIL=1 R --instalare $(tok)); echo "$out" | grep -E 'asr a eșuat|=FAIL' | head -2
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; python3 -c "
import json;s=json.load(open('$SIMST/state.json'));c=s['parts'][5]['cont'];s['mounts'][c+'s1']='/tmp/x';json.dump(s,open('$SIMST/state.json','w'))"; chk montat-dupa-copie 'un volum R271 e montat' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; python3 -c "f=open('$S/dev/rdisk0s6','r+b');f.seek(8192);f.write(b'W')"; chk superbloc-schimbat-dupa-copie 'superblocul R271 diferă' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; R --instalare $(tok) > /dev/null; python3 -c "
import json;s=json.load(open('$SIMST/state.json'));s['parts'][2]['uuid']='ALTUL';json.dump(s,open('$SIMST/state.json','w'))"; out=$(R --revenire $(tok)); chk revenire-tabela-schimbata 'tabela de partiții diferă' "$out"
$S/setup.sh >/dev/null; R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; R --instalare $(tok) > /dev/null; printf 'Z' | dd of=$S/home/GG-C2N/copie-R271/R271-partitie.raw.gz bs=1 seek=200000 conv=notrunc 2>/dev/null; chk revenire-copie-corupta 'copia nu mai corespunde|mărime' "$(R --revenire $(tok))"
