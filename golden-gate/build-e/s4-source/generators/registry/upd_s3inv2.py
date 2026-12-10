import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
R='GG-ETAPA2/rapoarte/S3-Inventar-20261210-175627'
upd('GG-ISS-039','10.12 18:00 (GG-S3-Inventar pe 46BA8228 = S3 + K1g, libhao L1 fbafeff5 cu ERRBOX-XI): MacBook → iMac MERGE (Alex). iMac → MacBook EȘUEAZĂ: în dialogul iMac-ului apar două icoane MacBook Pro, prima dă eroare, a doua cere un cod care nu apare pe MacBook; sharingd de pe MacBook cade în timpul probei (sharingd-2026-12-10-175937.ips, SIGBUS KERN_PROTECTION_FAILURE: swift_retain ← initializeBufferWithCopyOfBuffer for Character ← swift_cvw_initWithCopy ← hao_swift_witness_native) = semnătura GG-ISS-056 ⇒ sensul MacBook → iMac e reparat de L1 (ERRBOX-XI), sensul iMac → MacBook trece la GG-ISS-056. Dosar: '+R+'. || ')
upd('GG-ISS-056','10.12 18:00 REAPĂRUT ȘI LEGAT DE AIRDROP: a treia cădere (sharingd-2026-12-10-175937, pe libhao L1 fbafeff5) exact în timpul primirii AirDrop iMac → MacBook (Alex: două icoane MacBook Pro, prima eroare, a doua cere un cod care nu apare). Aceeași semnătură ca 08.12 20:26 și 09.12 22:33. Candidat pentru libhao-ul din tranzacția S4 (de analizat: obiectul din memorie doar-citire = imagine oaspete, martorul de copiere al lui Character chemat prin hao_swift_witness_native). || ')
upd('GG-ISS-030','10.12 18:00 (GG-S3-Inventar): python3 din CLT pornește (PY-OK), 0 linii „unresolved import dyld_stub_binder”, 0 alte linii „hao:” ⇒ reparat de STUB-BINDER-QUIET din L1, de închis la acceptanța finală. || ')
upd('GG-ISS-052','10.12 18:00 (GG-S3-Inventar): 0 rapoarte MTLCompilerService de la pornirea S3/K1g (ultimele 39 = parseBitcodeFile, 07.12–09.12 23:27, înainte de S3); garda le conține. Pe K1g: 3 CONTAINED la deschiderea Vremii (17:07). || ')
upd('GG-ISS-053','10.12 18:00 (GG-S3-Inventar): findmylocateagent 10 căderi în 48 h (8 SIGSEGV + 2 SIGBUS, cod oaspete ← run_loop), ultima 10.12 12:39, înainte de S3; 0 de la pornirea S3/K1g. Se urmărește. || ')
upd('GG-ISS-023','10.12 18:00: pasul 3 al GG-S3-Inventar (jurnalul de compilare Metal de la pornire) a întors 0 linii (citirea jurnalului, nu sistemul) ⇒ 023/042 NEVERIFICATE; se refac cu citirea din GG-K1g-Dupa r2. || ')
upd('GG-ISS-042','10.12 18:00: NEVERIFICAT (pasul 3 al GG-S3-Inventar a întors 0 linii). || ')
s='\n'.join(lines)
anchor=[l for l in s.split('\n') if l.strip().startswith("('GG-ISS-061',")][0]
new62=("    ('GG-ISS-062', 'symptomsd cade în buclă: excepție „selector nerecunoscut” din -[WiFiShim networkProfileAttributes] (SymptomEvaluator nativ x86_64), apoi cădere la desfășurarea excepției [canonic: încă fără corespondent]', "
 "'găsit de GG-S3-Inventar 10.12 18:00: 70 de rapoarte în 48 h, 3 de la pornirea K1g (16:54); nu e raportat de Alex', "
 "'DOVEDIT ca semnătură (symptomsd-2026-12-10-170437.ips): -[NetworkAnalyticsEngine wifiNetworkChangedForInterface:…] → -[WiFiShim networkProfileAttributes] → ___forwarding___ → doesNotRecognizeSelector → objc_exception_throw → SIGSEGV în _Unwind_RaiseException. Aceeași familie ca GG-ISS-046 (felia x86_64 a framework-urilor 27.x rămâne în urma feliei arm64e) și ca stratul corewifi_compat omis de Build E (info Core 2: symptomsd pe CoreWiFi). Selectorul lipsă nu apare în raport: de citit (doar citire) comparând metodele claselor CoreWiFi x86_64 cu arm64e.', "
 "'DESCHIS — candidat S4 (lista unică): extinderea GG-HAO-X86-OBJC-GAP (tabela clasă/selector) cu metodele CoreWiFi lipsă + drumul de încărcare în symptomsd/sharingd, după citirea selectorului.', "
 "'—', '"+R+"/ips (70 symptomsd), symptomsd-2026-12-10-170437.ips'),\n"
 "    ('GG-ISS-063', 'logd_reporter cade: objc_retain ← hao_native_call ← cod oaspete (activitate XPC) [canonic: încă fără corespondent]', "
 "'găsit de GG-S3-Inventar 10.12 18:00: o cădere 10.12 17:31 (pe K1g); nu e raportat de Alex', "
 "'OBSERVAT (logd_reporter-2026-12-10-173138.ips): EXC_BAD_ACCESS SIGSEGV în objc_retain ← hao_native_call ← native_call ← hao_native_fused ← cod oaspete ← hao_callback ← __XPC_ACTIVITY_CALLING_HANDLER__; rdi 0x7f89f0004b30 (nu 0x2 ca în ISS-036). Familia puntea HAO nativ ↔ oaspete; neanalizat.', "
 "'DESCHIS — de analizat pentru libhao-ul din S4; se urmărește dacă se repetă.', '—', '"+R+"/ips/…/logd_reporter-2026-12-10-173138.ips'),")
s=s.replace(anchor, new62+'\n'+anchor,1) if 'GG-ISS-062' not in s else s
open(p,'w',encoding='utf-8').write(s)
