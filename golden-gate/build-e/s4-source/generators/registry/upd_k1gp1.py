import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n='10.12 16:05: proba privată GG-VREME-R4-K1g 15:50 = FAIL de probă, nu de bibliotecă: K1g 275d24e9 construit reproductibil (exporturi K1f-ds4 + 2, 0 constructori), DSGUARD 29/2/0 și CPUGUARD 14/0 PASS; k1gtest și regresia K1e „NEEMULAT” pentru că adaptorul S3 (GG-KEPLER-NATIVE-ADMIT, ISS-023) armează K1f-ds4-ul instalat și în programele de probă (două biblioteci Kepler în același proces). Observație: cu K-ul instalat armat, randarea NVIDIA din garda de texturi trece (fosta limită a probei). Proba r2 f4e31bdc (r1 b51825c1 arhivat): GG_KEPLER_DISABLE=1 pentru toate programele de probă + verdict FAIL dacă apare contaminarea. Rețetele K1g rămân CANDIDAT. || '
upd('GG-ISS-060', n); upd('GG-ISS-061', n)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
