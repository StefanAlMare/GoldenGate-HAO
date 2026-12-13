# upd_s9z22.py — 12.12 19:40: decizia lui proprietar: 28 r2 se păstrează (beneficiu colateral Find My → ndoagent).
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
E = '12.12 19:40 DECIZIA proprietar (card): 28 r2 SE PĂSTREAZĂ pentru beneficiul colateral dovedit (FindMyDeviceSharedConfigurationXPCService → com.apple.ndoagent). Nu rezolvă GG-ISS-068; investigația ISS-068 continuă separat, fără privilegii noi. || '
upd('GG-ISS-068', lambda t: t.__setitem__(4, E + t[4]))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-XPC-USERSESSION", rev="r2'); j = s.index('stare="', k) + len('stare="')
s = s[:j] + 'CANDIDAT INSTALAT în S11 — PĂSTRAT (decizia proprietar 12.12 19:40, beneficiu colateral Find My → ndoagent; nu rezolvă GG-ISS-068) || ' + s[j:]
open(p, 'w', encoding='utf-8').write(s); print('ok')
