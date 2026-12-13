# upd_s9z63.py — 13.12 20:20: comanda 30 (GG-ISS076-Sonda3 097b81f6, 19:58–20:04) PASS 5/0: fără buclă după pornire; consumul e concentrat
# în primele ~10 s (Telefon 18.7 s CPU, FaceTime 10.5 s); NX 0, punte neglijabilă; Telefon nativ pe iMac 4.2 s. Eșantionul a venit prea târziu (la 20 s)
# ⇒ comanda 31 (GG-ISS076-Sonda4 5e6bc705): sample din prima clipă, 12 s, împărțit pe biblioteci și pe calcul/așteptare.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
REP = 'GG-ETAPA2/rapoarte/ISS076-Sonda3-20261213-195842.txt (+ dosar)'
def f076(t):
    t[3] = ('COMANDA 30 (GG-ISS076-Sonda3 097b81f6, PASS 5/0, încărcare 2.8 / 3.3 / 4.2): NU există buclă după pornire. Telefon: CPU 18.7 s la 10 s (~1.9 nuclee), 21.8 s la 20 s, apoi 0.02 nuclee până la 130 s; '
            'firul principal 9.3 s, restul de ~12 s pe fire care s-au terminat înainte de 30 s. FaceTime: 10.5 s la 10 s, apoi 0. '
            'HAO_NX_STATS: 0 treceri nativ→oaspete prin NX (ambele aplicații). HAO_BRIDGE_STATS: Telefon ~1360 apeluri oaspete→nativ, FaceTime ~31 000 (neglijabil). '
            'Telefon nativ pe iMac (i9-9900K, macOS 26): 4.2 s CPU în total ⇒ pe MacBook ~5× mai mult (diferența de procesor Ivy Bridge/Coffee Lake explică ~2×). '
            'Jurnalul comenzii 28: firul principal al Telefon lucrează continuu 44.5–59 s (fără pauze mari, ~4600 linii: UIKit, SwiftUI, ContactsUI, AVAudioDevice), deci întârzierea e calcul pe firul principal, nu o așteptare. '
            'LIMITA probei: sample-ul de la 20 s a prins aplicația deja liniștită (100% așteptare în kernel), deci nu arată unde se duce timpul. '
            'Comanda 31 (GG-ISS076-Sonda4 5e6bc705): sample pornit imediat ce apare procesul, 12 s, lansare normală (fără comutatoare), CPU la fiecare secundă; analiza împarte timpul pe fire, '
            'pe categorii (HAO, cod oaspete tradus, runtime Swift/ObjC, Metal/driver GPU, dyld, UIKit/AppKit, SwiftUI, grafică) și, pe firul principal, în calcul / așteptare după alte procese / liber. '
            'Simulare Linux: PASS 5/0; sample eșuat ⇒ FAIL corect; snapshot greșit ⇒ STOP corect. || ' + t[3])
    t[4] = '13.12 20:20 comanda 30 PASS: fără buclă, consum concentrat în primele ~10 s, NX/punte neglijabile; comanda 31 dată. || ' + t[4]
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-076', f076)
s = '\n'.join(lines)
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'comanda 30 caută pe ce. '
assert t.count(old) == 1
t = t.replace(old, 'comanda 30: fără buclă, consumul e în primele ~10 s ale pornirii (Telefon ~5× față de nativ pe iMac), NX și puntea HAO neglijabile; comanda 31 eșantionează exact pornirea. ')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
