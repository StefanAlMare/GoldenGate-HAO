import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
m='10.12 20:32 CONFIRMAT de Alex după mutarea lui Xcode real (GG-XCODE-REAL-LOCATION): „Command B a mers după mutare.” || '
upd('GG-ISS-020',m); upd('GG-ISS-064',m)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
