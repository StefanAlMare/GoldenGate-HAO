# upd_s9z62.py — 13.12 19:55: comanda 29 (GG-ISS076-Sonda2, 19:35–19:42) PASS: ipoteza „cache-ul AOT încetinește pornirea” INFIRMATĂ;
# Telefon/FaceTime consumă mult procesor la pornire independent de cache ⇒ comanda 30 (GG-ISS076-Sonda3 097b81f6): unde se duce procesorul.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
REP = 'GG-ETAPA2/rapoarte/ISS076-Sonda2-20261213-193528.txt (+ dosar)'
def f076(t):
    t[3] = ('COMANDA 29 (GG-ISS076-Sonda2 28f3ee92, PASS 5/0): ipoteza cache-ului INFIRMATĂ. 10 lansări prin open --env: Telefon cu cache (A) / fără cache (HAO_NO_AOT=1, N): '
            'NotificationServiceManager la 1.8 s / 1.8 s, CPU în primele 32 s 20.8 s / 23.0 s, RSS ~300 MB; FaceTime 2.2 s / 2.1 s, CPU 10.4 s / 10.2 s, RSS ~250 MB. '
            'Doar 3 imagini sunt cod oaspete (arm64) în fiecare aplicație: swift.thunks (unitate de interfață), executabilul principal (cache încărcat: Telefon 1b109d20 ~1 MB, FaceTime ~7 MB) și FaceTimeMacHelper (fără cache: nu e în manifest); restul e nativ x86_64. '
            'Încărcarea cache-ului: 3 ms (Telefon), 11 ms (FaceTime); pornirea HAO până la main ~1.1 s. Sistemul la 19:35: 16 GB RAM, fără swap, 74% memorie liberă, încărcare 3.7 / 5.5 / 9.2 ⇒ apelurile comenzii 28 (19:16–19:19) s-au făcut cu sistemul foarte încărcat, deci comparația S13/S14 e afectată. '
            'Faptul important: Telefon consumă ~0.7 nuclee în primele 32 s (FaceTime ~0.3), iar firul principal e cel care trebuie să prezinte apelul. Comanda 30 (GG-ISS076-Sonda3 097b81f6): CPU la fiecare 10 s timp de 130 s, firele (ps -M), sample 5 s la 20 s și 110 s (sudo, doar citire), '
            'HAO_NX_STATS=1 (treceri nativ→oaspete prin excepție NX) și HAO_BRIDGE_STATS=1 (apeluri oaspete→nativ), comparația cu Telefon nativ pe iMac. || ' + t[3])
    t[4] = '13.12 19:55 comanda 29 PASS: cache-ul nu e cauza; comanda 30 dată. || ' + t[4]
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-076', f076)
def f073(t):
    t[3] = ('Comanda 29: efectul de viteză al cache-urilor din /usr/lib/hao/aot e NEUTRU la pornirea Telefon/FaceTime (încărcare 3–11 ms; A/N egale); încetinirea din comanda 28 nu vine de la cache. || ' + t[3])
    t[6] = t[6] + '; ' + REP
upd('GG-ISS-073', f073)
s = '\n'.join(lines)
a = '⇒ efect în verificare (comanda 29, GG-ISS076-Sonda2)"'
assert s.count(a) == 1
s = s.replace(a, '⇒ comanda 29: efect NEUTRU (încărcare 3–11 ms, pornire egală cu și fără cache); încetinirea nu vine de aici"')
open(p, 'w', encoding='utf-8').write(s); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
old = 'comanda 29 măsoară costul încărcării cache-urilor. '
assert t.count(old) == 1
t = t.replace(old, 'comanda 29: cache-ul nu e cauza (3–11 ms, pornire egală cu și fără); Telefon consumă ~20 s de procesor în primele 32 s, FaceTime ~10 s; comanda 30 caută pe ce. ')
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
