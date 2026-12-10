import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
upd('GG-ISS-060','10.12 20:32 ADAPTORUL S4 RECONSTRUIT PRIVAT (GG-S4-Privat 20b012b4, rapoarte/S4-Privat-20261210-203228, GG_S4_PRIVAT=PASS eșecuri=0): build/libGGMetalABI-S4-candidat.dylib 6fb542f6 (133.712 B, UUID 4DEF3949-BEF5-3069-9BE1-4CAF83C95737; înlocuiește 30e745cf/14B220E6); exporturi, dependențe, __interpose, TLV și inițializatori identici cu S3; marcajele GG_E_AIR_AMP ARMED/ENTRY/REWRITTEN și garda r1c prezente. Următorul pas: identitatea r5h (GG-S4-Identitate 181ae37b), care admite 4DEF3949. || ')
upd('GG-ISS-062','10.12 20:32 GG-S4-Privat PASS: OBJC-GAP r1 e047a436 (UUID A6AE09F3), tabela CWFNetworkProfile/isConnectivityAssistEnabled + CSSearchQueryContext/compiledRankingFactsConfiguration verificată. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
