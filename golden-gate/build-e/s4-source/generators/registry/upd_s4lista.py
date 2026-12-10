import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
L='GG-S4-PLAN/GG-S4-Lista-Unica-R2.md (10.12 20:40)'
upd('GG-ISS-056','10.12 20:40 LISTA UNICĂ S4 R2 ('+L+'): B1 = libhao L2 86be8804 (UUID F802E94D, patch 22 GG-HAO-PLANWORD-GUARD r1), construit și calificat privat; acceptanța după S4: AirDrop iMac → MacBook, 0 căderi sharingd, linia GG_HAO_PLANWORD dacă garda intervine. || ')
upd('GG-ISS-063','10.12 20:40 LISTA UNICĂ S4 R2: fără reparație în S4; proba la rulare se face pe S4 (cu L2 instalat), ca să nu se repete pe libhao L1 care va fi înlocuit. || ')
upd('GG-ISS-060','10.12 20:40 LISTA UNICĂ S4 R2: A1 = adaptorul S4 cu GG-LEGACY-METAL-AIR-AMPLIFICATION r1 (adapter.m 411a914a, compiler_guard.h cef6f092, air_amplification.h 6f8f7015, pagina 4096); reconstruirea privată GG-S4-Privat 20b012b4 dată lui Alex; amprenta nouă înlocuiește 30e745cf / 14B220E6. || ')
upd('GG-ISS-062','10.12 20:40 LISTA UNICĂ S4 R2: B2 = GG-HAO-X86-OBJC-GAP r1 (build/libGGX86ObjCGap-r1-candidat.dylib, sursa 0ec27319) + încărcarea în symptomsd, în snapshotul S4. || ')
upd('GG-ISS-057','10.12 20:40 LISTA UNICĂ S4 R2: A2 = fișierul de șiruri al jurnalului pentru cache-ul S4 („jurnalele cache”), pas obligatoriu al construirii S4. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
