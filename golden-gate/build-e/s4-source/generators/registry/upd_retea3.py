import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
upd('GG-ISS-041','10.12 14:15: GG-RETEA/gg-macbook.sh r3 c3c7c19c (r2 af9adce9 arhivat în GG-ETAPA2/arhiva) — reparație sistemică de unelte, necontabilizată: după S3 MacBook-ul a primit <lan-ip> și Bonjour nu l-a anunțat (GG-S3-Dupa 13:54 „MacBook negăsit”); acum, după Bonjour, se caută toate adresele din /24-ul iMac-ului cu portul 22 deschis, fiecare acceptată doar cu cheia SSH deja cunoscută; folosit de toate cele 13 scripturi GG-ETAPA2 care o includ. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; s=open(q,encoding='utf-8').read()
o='IP-ul MacBook-ului acum <lan-ip>)'; assert s.count(o)==1
s=s.replace(o,'IP-ul MacBook-ului acum <lan-ip>; GG-RETEA/gg-macbook.sh r3 c3c7c19c îl găsește și prin subrețeaua /24, după cheia SSH)')
open(q,'w',encoding='utf-8').write(s)
