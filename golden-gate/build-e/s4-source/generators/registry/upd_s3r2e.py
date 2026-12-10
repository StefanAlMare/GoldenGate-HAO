import ast
p='data.py'; s=open(p,encoding='utf-8').read()
old='rec(id="GG-LIVE-LIBSYSTEM", rev="r1 (10.12 ~10:30: adapter-s3/live_libsystem.h b8729e77, inclus din compiler_guard.h 1f8b566d, gl_tsd_pin.h 4e82d23e, demand.h 6dfa35c6)"'
assert s.count(old)==1
s=s.replace(old,'rec(id="GG-LIVE-LIBSYSTEM", rev="r2 (10.12 12:10: live_libsystem.h ff858fff + pthread_getspecific/setspecific; r1 b8729e77; inclus din compiler_guard.h 00c7457a (garda r1c), gl_tsd_pin.h 4e82d23e, demand.h 6dfa35c6)"')
old='stare="CANDIDAT r1 — scris și verificat sintactic (testul gărzii compilat curat cu -Wall -Wextra -Werror);'
assert s.count(old)==1
s=s.replace(old,'stare="CANDIDAT r2 — r1 CALIFICAT PARȚIAL 10.12 11:56 (GG-S3-Refacere, cache 29609BAD, adaptor B880F182): un singur alocator de chei PASS (k1=262 k2=263 k3=264 k4=263), firul gărzii rerutat (live=create:L,detach:L); dar copia din cache a pthread_setspecific refuză cheile alocatorului încărcat ⇒ garda nu a prins căderea (SIGSEGV) și gate-ul Metal din demand.h a sărit peste prepare (0 linii PREPARED în s3m). r2 rerutează și get/setspecific; Calificare r2e verifică live=…get:L,set:L și PREPARED. Istoric r1: scris și verificat sintactic (testul gărzii compilat curat cu -Wall -Wextra -Werror);')
open(p,'w',encoding='utf-8').write(s)
lines=s.split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','GG-S3-Refacere r2 10.12 10:58–11:56 (rapoarte/S3-Refacere-20261210-105815, S3-calificare-20261210-113522): Adaptor r2 PASS (B880F182), Construire r2 PASS (cache 29609BAD), Calificare r2d FAIL doar pe gardă: copia MTLCompilerService SIGSEGV în 1,8 s fără răspuns (cadrul gărzii nu s-a salvat: pthread_setspecific din copia cache refuză cheia alocatorului încărcat). Restul PASS: un singur alocator de chei, live=create:L,detach:L, GLPIN păzit/neutralizat, martorii comutator și WindowServer cad acum ca ISS-028 (diferențialul așteptat). Găsit tot de aici: gate-ul Metal (demand.h) sărea peste prepare în s3m (0 PREPARED). Reparat: GG-LIVE-LIBSYSTEM r2 + garda r1c; Adaptor r2c b6316b53, Calificare r2e d47dca5b (verifică și PREPARED). || ')
upd('GG-ISS-039','10.12 ~12:15 (întrebarea lui Alex: AirDrop are aceeași cauză ca symptomsd pe Core 2 — CoreWiFi 25G342 fără corewifi_compat?): NU, după datele existente. Toate cele 13 căderi sharingd de pe MacBook (06–09.12, retea/lant-20261209-212930/ips) sunt EXC_BAD_ACCESS în puntea HAO (8× objc_retain(0x2) = nil Swift pe x86_64, 4× SFProcessCanShareURL reparat, 2× Character = ISS-056), niciuna abort/selector nerecunoscut; transportul AirDrop (Bonjour/BLE, QUIC pe awdl0, ASK trimis și primit) mergea, căderea vine la procesarea răspunsului ASK. Reparația rămâne GG-CORE-ERRBOX-XI r1 din libhao L1 (tranzacția S3). symptomsd cade și pe MacBook (42 rapoarte/24 h, 09.12), dar conținutul acelor rapoarte NU e citit; legătura cu cauza Core 2 (CoreWiFi/Connectivity Assist) e de verificat separat, doar citire. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
