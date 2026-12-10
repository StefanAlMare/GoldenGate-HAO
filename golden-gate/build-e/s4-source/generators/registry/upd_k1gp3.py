import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n='10.12 16:25: proba privată GG-VREME-R4-K1g r3 16:18 = PASS (K1g 275d24e9, UUID D95F5B19, 210064 octeți): izolare 0, DSGUARD 29/2/0, CPUGUARD 14/0, garda de texturi 22/0 (și cu Cocoa), regresia K1e PASS, k1gtest PASS (ASTC 16 texturi, 0 eșecuri; vederi K1g-a). Instalarea pregătită: GG-SNAPSHOT-K1g d027a375 (referința S3 CC484768, un singur modul K) + GG-VREME-R4/GG-K1g-Instalare 7a9dd2ae (--revert = K1f-ds4 a2a23150 din CC484768). Rețetele rămân CANDIDAT până la instalare și privirea în Vremea. || '
upd('GG-ISS-060', n); upd('GG-ISS-061', n)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
