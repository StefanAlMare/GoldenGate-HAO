import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
R='GG-ETAPA2/rapoarte/S4-Date-20261210-185355'
upd('GG-ISS-062','10.12 18:54 CAUZĂ DOVEDITĂ (GG-S4-Date r3, gg_wifisel pe MacBook, doar citire, '+R+'/wifisel.txt): -[WiFiShim networkProfileAttributes] (SymptomEvaluator x86_64) trimite -isConnectivityAssistEnabled (încărcat la +572, apelul se întoarce la +585 = cadrul din .ips) profilului CWFNetworkProfile; felia x86_64 a CoreWiFi nu are metoda (printre clasele CW*/WiFi* doar WiFiShim o are). REPARAȚIE CANDIDAT S4: GG-HAO-X86-OBJC-GAP r1 (GG-ETAPA2/objcgap-r1/gg_x86_objc_gap.c 0ec27319) = r0 + rândul CWFNetworkProfile isConnectivityAssistEnabled → ivarul omonim BOOL dacă există, altfel NO; tip nou GAP_BOOL_NO. Calea de încărcare în symptomsd = mecanismul rețetei 12 (LC_LOAD_DYLIB), de inclus în tranzacția S4. Neconstruit, neinstalat. || ')
upd('GG-ISS-063','10.12 18:54 JURNAL (GG-S4-Date r3): activitatea XPC com.apple.logd_reporter.report_statistics; la 17:31:23.053 „Error getting filehandle … logdata.statistics.1.jsonl” (NSCocoaErrorDomain 4), la 17:31:27.99 „Trying to stop in-flight reporting work”, căderea la 17:31:35 (objc_retain ← hao_native_call). Drumul = o eroare Cocoa/Swift dusă prin puntea HAO: aceeași familie ca GG-ISS-036 (ERRBOX). De reprodus privat. || ')
upd('GG-ISS-056','10.12 18:54 JURNAL (GG-S4-Date r3, pid 536): ultima linie înainte de cădere (17:59:19.26) e „Receive StateMachine PreChecks START” (17:59:18.900), după verificarea expeditorului (ASK primit, înregistrarea de validare verificată, „Auth tag verified against none of … ad-hoc paired identities”). Căderea e în pre-verificările de primire. Niciun mesaj „hao:” în jurnal (HAO scrie în stderr). Sursa libhao L1 reconstituită exact (c3c11435) pentru analiză. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
