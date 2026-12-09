#!/usr/bin/env python3
# pin_L.py VARIANTA SHA UUID  — fixează slotul L în motorul R5F3r3 (rev4 = doar 06; r1b = 06 + 07)
import sys,re
var,sha,uuid=sys.argv[1:4]
assert re.fullmatch(r'[0-9a-f]{64}',sha) and re.fullmatch(r'[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}',uuid)
p='/mnt/project-files/GG-R6C/r5f3r3/GG-SNAPSHOT-R5F3r3.command'; s=open(p,encoding='utf-8').read()
V={'rev4':('libhao-GENRES-BARE-r1.dylib','libhao-genres-bare-r1','sha-GENRES-R1.txt, proba GG-GENRES-R1 rev. 4 PASS 34/0 08.12 21:16'),
   'r1b':('libhao-GENRES06-STUB07.dylib','libhao-genres06-stub07','sha-GENRES-R1b.txt, proba GG-GENRES-R1b-Combinat PASS (06 GENRES-BARE + 07 STUB-BINDER-QUIET, GG-ISS-030)')}[var]
def sub(pat,rep):
    global s; n=len(re.findall(pat,s,flags=re.M)); assert n==1,(pat,n); s=re.sub(pat,rep,s,flags=re.M)
sub(r'^L_NEW="[^"]*" .*$', f'L_NEW={sha}   # FIXAT: {V[2]}')
sub(r'^L_SRC="[^"]*"$', f'L_SRC="$UH/Desktop/Golden/GG-AIRDROP-R1/GENRES-BARE-r1/build/{V[0]}"')
sub(r'^L_UUID_NEW="[^"]*" .*$', f'L_UUID_NEW={uuid}   # LC_UUID din raportul probei')
sub(r'L_NAME=libhao-genres-bare-r1$', f'L_NAME={V[1]}')
open(p,'w',encoding='utf-8').write(s); print('pinned',var,sha[:8],uuid[:8],V[1])
