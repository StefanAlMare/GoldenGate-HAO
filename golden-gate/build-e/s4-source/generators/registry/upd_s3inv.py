import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith(("('%s',"%iid, '("%s",'%iid)):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
N='10.12 14:20: probă de citire GG-ETAPA2/GG-S3-Inventar.command r1 d9150298 pregătită (fără sudo, fără instalare; crash-uri de la pornire + 48 h pe procesele urmărite, python3 CLT, jurnalul de compilare Metal și „hao:”, AirDrop în ambele sensuri, Spotlight/CoreWiFi) — de rulat de Alex. || '
for iid in ('GG-ISS-039','GG-ISS-053','GG-ISS-030','GG-ISS-023','GG-ISS-042'): upd(iid,N)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
