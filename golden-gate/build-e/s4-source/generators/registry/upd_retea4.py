import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
upd('GG-ISS-041','10.12 15:55: GG-RETEA/gg-macbook.sh r4 9b3ca454 (r3 c3c7c19c arhivat în GG-ETAPA2/arhiva) — reparație sistemică de unelte, necontabilizată: proba GG-VREME-R4-K1g 15:43 a dat „MacBook negăsit” deși la <lan-ip> login-ul manual mergea (cheia gazdei neschimbată, fără avertisment); ssh-keyscan -T 3 nu a primit cheia la timp. Acum: ssh-keyscan 12 s + a doua încercare după 5 s; dacă tot nu vine, cheia se verifică prin ssh (BatchMode, fără parolă, StrictHostKeyChecking=yes, HostKeyAlias=<lan-ip>; „Permission denied” = cheia MacBook-ului), known_hosts neatins; motivul fiecărui eșec intră în raport. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; s=open(q,encoding='utf-8').read()
o='GG-RETEA/gg-macbook.sh r3 c3c7c19c îl găsește și prin subrețeaua /24, după cheia SSH)'; assert s.count(o)==1
s=s.replace(o,'GG-RETEA/gg-macbook.sh r4 9b3ca454 îl găsește și prin subrețeaua /24, după cheia SSH, verificată prin ssh-keyscan sau, dacă acesta întârzie, prin ssh fără parolă)')
open(q,'w',encoding='utf-8').write(s)
