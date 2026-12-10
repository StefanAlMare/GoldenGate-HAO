import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','GG-S3-Refacere r1 10.12 10:48–10:50: pasul 0 al Adaptor r2 PASS pe iMac (adaptorul S3 r1b compilat cu -Werror: sha 75846d79, UUID B880F182, 114.256 B; exporturi, dependențe, __interpose, fără TLV/inițializatori noi, marcaje ARMED r1b și live=; importuri noi _pthread_detach etc.; antet r5g 952a950e), apoi STOP: SSH — sshd a închis conexiunea după 133 s fără parolă (limita de 2 min). Refacere r2 (0e742b75): o singură parolă MacBook la început, conexiune comună pentru Adaptor r2 (564905da) și Calificare r2d (2c200f91), MacBook ținut treaz cu caffeinate. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
