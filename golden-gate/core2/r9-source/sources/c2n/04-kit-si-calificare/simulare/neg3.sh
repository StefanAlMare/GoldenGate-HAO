#!/bin/bash
# R296: instalarea cu derogarea proprietarului (fără copie R271): pozitive, reluare și negative
S=/tmp/sim5; K=$S/home/GG-C2N/kit; export SIMST=$S/st GG_DEVR=$S/dev SIMTREE=$S/tree PATH=$S/bin:$PATH
DW=DEROGARE-FARA-COPIE
R() { bash $K/GG-C2N-05-P5Q.sh "$@" 2>&1; }
tok() { cat $K/stare/token.txt; }
setst() { python3 -c "import json;s=json.load(open('$SIMST/state.json'));$1;json.dump(s,open('$SIMST/state.json','w'))"; }
mnt() { setst "[s['mounts'].__setitem__('disk2s%d'%i,'/Volumes/R271-%d'%i) for i in (1,2,3,4)]"; }   # ca pe P5Q: volumele R271 montate
rest() { sha256sum $S/dev/rdisk0s1 $S/dev/rdisk0s2 $S/dev/rdisk0s3 $S/dev/rdisk0s4 $S/dev/rdisk0s5 $S/tree/efi/EFI/OC/config.plist | cut -c1-16 | tr '\n' ' '; }
chk() { local out=$3 d=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16)
  if echo "$out" | grep -q "=FAIL" && echo "$out" | grep -Eq "$2" && ! echo "$out" | grep -q '=== SCRIERE' && [[ $d == "$D0" ]]; then
    echo "NEG $1: OK ($(echo "$out" | grep -m1 OPRIT | sed 's/.*OPRIT: //' | cut -c1-100)) R271 neatins"
  else echo "NEG $1: ESEC (dev $d vs $D0)"; echo "$out" | tail -4; fi; }
pos() { if echo "$3" | grep -q "GG_C2N_05_.*=PASS"; then echo "POZ $1: OK ($2)"; else echo "POZ $1: ESEC"; echo "$3" | tail -6; fi; }
base() { $S/setup.sh >/dev/null; D0=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16); mnt; R --verificare > /dev/null || echo '  verificare ESEC'; }

# --- pozitiv: volume R271 montate, unmountDisk fără force refuzat (ocupat), cu force reușește
base; R0=$(rest); out=$(SIM_UNMOUNT_BUSY=1 R --instalare $(tok) $DW)
pos instalare-derogare "$(echo "$out" | grep -c '✓') controale ✓" "$out"
echo "$out" | grep -E 'DEROGARE|unmountDisk force|asr rc|identice ✓|Cryptex os|snapshot de pornire' | sed 's/^/    /'
[[ $(rest) == "$R0" ]] && echo '  celelalte partiții și EFI: octet cu octet neschimbate ✓' || echo '  !! s-a scris în afara țintei'
[[ $(sha256sum $S/dev/rdisk0s6 | cut -c1-16) != "$D0" ]] && echo '  ținta rescrisă de asr ✓'
[[ -f $K/stare/derogare.txt && -f $K/stare/instalare-terminata.txt && ! -f $K/stare/instalare-inceputa.txt ]] && echo "  derogare.txt: $(cut -d'|' -f1,3,6,7 $K/stare/derogare.txt | cut -c1-150)" || echo '  !! marcajele lipsesc'
tail -1 $K/stare/ultima-executie.txt | awk -F'|' '{print "  ultima-executie: " $2 " rc=" $3}'
D0=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16)
chk reinstalare-peste-c2nb 'deja instalat' "$(R --instalare $(tok) $DW)"
chk verificare-dupa-instalare 'deja instalat' "$(R --verificare)"
chk revenire-fara-copie 'nimic de restaurat' "$(R --revenire $(tok))"

# --- reluare după asr eșuat
$S/setup.sh >/dev/null; D0=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16); mnt; R --verificare >/dev/null
out=$(SIM_ASR_FAIL=1 R --instalare $(tok) $DW); echo "$out" | grep -q 'reia aceeași comandă' && [[ -f $K/stare/instalare-inceputa.txt ]] && echo "POZ asr-esuat: oprit cu indicația de reluare, marcaj scris ✓" || { echo 'POZ asr-esuat: ESEC'; echo "$out" | tail -3; }
D0=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16)
chk verificare-in-timpul-reluarii 'reia-o cu --instalare' "$(R --verificare)"
cp $K/stare/instalare-inceputa.txt $S/m.bak; sed -i 's/^[0-9a-f]*|/000000000000|/' $K/stare/instalare-inceputa.txt
chk reluare-marcaj-alt-token 'alt TOKEN' "$(R --instalare $(tok) $DW)"; cp $S/m.bak $K/stare/instalare-inceputa.txt
setst "c=s['parts'][5]['cont'];s['mounts'][c+'s1']='/Volumes/partial'"
out=$(SIM_UNMOUNT_BUSY=1 R --instalare $(tok) $DW); pos reluare "$(echo "$out" | grep -o 'reluare: instalarea[^;]*' | cut -c1-70)" "$out"
[[ -f $K/stare/instalare-terminata.txt && $(grep -c . $K/stare/derogare.txt) == 2 ]] && echo '  derogarea înregistrată la ambele execuții; marcaj terminat ✓'

# --- negative (nimic scris pe R271)
base; chk cuvant-gresit 'permis doar ca' "$(R --instalare $(tok) DEROGARE)"
base; chk derogare-la-copie 'permis doar ca' "$(R --copie $(tok) $DW)"
base; chk prea-multe-argumente 'prea multe argumente' "$(R --instalare $(tok) $DW x)"
base; chk fara-derogare-fara-copie 'nu există o copie R271 verificată' "$(R --instalare $(tok))"
base; chk token-gresit 'TOKEN lipsă sau diferit' "$(R --instalare 000000000000 $DW)"
base; echo changed >> $S/tree/efi/EFI/OC/config.plist; chk efi-schimbat 'discul s-a schimbat' "$(R --instalare $(tok) $DW)"
base; chk efi-neverificabil 'EFI nu se poate verifica' "$(SIM_EFI_FAIL=1 R --instalare $(tok) $DW)"
base; setst "s['parts'][2]['uuid']='ALTUL'"; chk alta-partitie-schimbata 'discul s-a schimbat' "$(R --instalare $(tok) $DW)"
base; setst "s.setdefault('media',{})['disk0']='ALT SSD'"; chk disc-schimbat 'nu mai este cel de la --verificare' "$(R --instalare $(tok) $DW)"
base; setst "s['parts'][5]['uuid']='ALT-UUID'"; chk partitie-alt-uuid 'are UUID' "$(R --instalare $(tok) $DW)"
base; python3 -c "
import json;f=open('$S/dev/rdisk0s6','r+b');h=json.loads(f.read(4096).rstrip(b'\0'));h['cuuid']='ALT-CONT';d=json.dumps(h).encode();f.seek(0);f.write(d+b'\0'*(4096-len(d)))"; D0=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16); chk alt-container 'nu mai e containerul R271' "$(R --instalare $(tok) $DW)"
base; touch -r $K/GG-C2N-B.dmg $S/ref; printf Q | dd of=$K/GG-C2N-B.dmg bs=1 seek=777 conv=notrunc 2>/dev/null; touch -r $S/ref $K/GG-C2N-B.dmg; chk imagine-alterata-aceeasi-amprenta 'are acum SHA-256' "$(R --instalare $(tok) $DW)"
base; printf Q | dd of=$K/GG-C2N-B.dmg bs=1 seek=999 conv=notrunc 2>/dev/null; chk imagine-schimbata 'imaginea C2N-B s-a schimbat' "$(R --instalare $(tok) $DW)"
base; chk demontare-esuata 'nu pot demonta volumele' "$(SIM_UNMOUNT_FAIL=1 R --instalare $(tok) $DW)"
base; [[ ! -f $K/stare/derogare.txt ]] && echo '  (derogare.txt nescris la negative ✓)'
base; R --copie $(tok) >/dev/null; chk derogare-cu-copie-existenta 'există o copie R271 verificată' "$(R --instalare $(tok) $DW)"
