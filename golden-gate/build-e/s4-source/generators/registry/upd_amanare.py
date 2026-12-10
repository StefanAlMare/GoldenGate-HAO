import ast
p='data.py'; s=open(p,encoding='utf-8').read()
o='    stare="r5 PREGĂTIT, NECONSTRUIT (09.12 22:52): '
n='    stare="r5 PREGĂTIT, NECONSTRUIT; CONSTRUIREA AMÂNATĂ 09.12 22:55 la cererea lui Alex (o singură construire S3 și o singură instalare, după ce se închide lista celorlalte probleme; poate intra și altceva în cache). Rulul eșuat run-s2-20261209-202042 șters de Alex 22:53 (FAIL fals rc=9, înlocuit de run-s2-20261209-204231). || r5 PREGĂTIT, NECONSTRUIT (09.12 22:52): '
assert s.count(o)==1; s=s.replace(o,n)
lines=s.split('\n')
def upd(iid, log_pre):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]=log_pre+t[4]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-028','S3 AMÂNAT 09.12 22:55 (decizia lui Alex): GG-S3-Construire nu se rulează până nu se închide lista problemelor deschise, ca să intre totul într-o singură construire a cache-ului și o singură instalare (cache S3 + libhao L1 + identitate, discul o dată la iMac). Ordinea: USDZ R13 Martor, apoi ISS-052/023/042 (cache), ISS-053 (HAO), Continuity Camera. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='Garda 22:36 CAUZA_DOVEDITA, S3 pregătit 22:52)'
assert t.count(o)==1; t=t.replace(o,'Garda 22:36 CAUZA_DOVEDITA, S3 pregătit 22:52, construirea S3 amânată 22:55 la cererea lui Alex)'); open(q,'w',encoding='utf-8').write(t)
print('ok')
