import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
for iid in ('GG-ISS-052','GG-ISS-028','GG-ISS-039'):
    upd(iid,'INSTALAT 10.12 13:08–13:27 cu GO-ul lui Alex (GG-S3-Instalare b4c2d8b2, rapoarte/Instalare-S3-20261210-130850, GG_S3_INSTALARE=PASS): GG-SNAPSHOT-S3 preflight + aplicare PASS — snapshot nou CC484768-DCE5-4D4C-873D-14E4EA254383 (RootTo), identitate r5g dccce48d + libhao L1 fbafeff5, F237AE10 și tot lanțul păstrate, K1f/Spotlight/ingress/definiții/Data/OCLP/PSP neatinse; Cryptex S3 os.dmg 5e52428f (+ clonă) scris și verificat prin citire înapoi (adaptor F68F36C2, cache CFA34DA5). Revenire: GG-S3-Instalare --revenire-cryptex, apoi GG-SNAPSHOT-S3 --rollback --approve <token>. Urmează pornirea MacBook-ului și GG-S3-Dupa. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='neinstalat, așteaptă GO)'
assert t.count(o)==1
t=t.replace(o,'INSTALAT 10.12 13:27 cu GO: snapshot CC484768 (RootTo), r5g dccce48d + libhao L1 fbafeff5, Cryptex S3 5e52428f; acceptanța GG-S3-Dupa în curs)')
open(q,'w',encoding='utf-8').write(t)
