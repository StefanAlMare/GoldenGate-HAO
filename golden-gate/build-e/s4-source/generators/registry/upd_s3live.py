import ast
p='data.py'; s=open(p,encoding='utf-8').read()
anchor='rec(id="GG-METAL-ABI-DIAG-QUIET",'
assert s.count(anchor)==1
new='''rec(id="GG-LIVE-LIBSYSTEM", rev="r1 (10.12 ~10:30: adapter-s3/live_libsystem.h b8729e77, inclus din compiler_guard.h 1f8b566d, gl_tsd_pin.h 4e82d23e, demand.h 6dfa35c6)", strat="MODUL HARDWARE", modul="gfx-legacy-metal — adaptorul comun libGGMetalABI din cache-ul S3 (r1b)", stare="CANDIDAT r1 — scris și verificat sintactic (testul gărzii compilat curat cu -Wall -Wextra -Werror); se construiește și se califică prin GG-S3-Refacere (Adaptor r2 → Construire r2 → Calificare r2d: linia ARMED live=create:L, proba „keys” ONE_ALLOCATOR)", contabilizat=False,
    titlu="Adaptorul folosește libsystem_pthread / libsystem_kernel ÎNCĂRCATE (de pe disc, ale HAO), nu copiile neinițializate din cache, pentru apelurile cu stare de proces: pthread_create/detach, pthread_key_create/delete, getpid",
    fisiere=[("/usr/lib/hao/libGGMetalABI.dylib în cache-ul S3 (de construit)","—","adaptorul S3 r1 aa4dc452 / 53D3BDB7 (arhivat, neinstalat)")],
    sursa="live_libsystem.h: rezolvare o singură dată per apel prin dlopen(RTLD_NOLOAD) pe numele de instalare + dlsym; dacă nu există copie încărcată sau ținta e în adaptor (trie-ul cache-ului arată spre adaptor), rămâne pointerul de import, ca înainte; macro-uri care redenumesc apelurile în cele trei antete; starea pe tip de apel (L rerutat / S același / I import). Garda compilatorului rezolvă firul de ieșire în gg_cg_init (niciun apel dyld după o cădere) și creează firul fără atribute, apoi pthread_detach.",
    dependente=["GG-METAL-COMPILER-GUARD r1b (același adaptor)", "GG-LEGACY-GL-TSD-GUARD r5 (GLPIN, același adaptor)", "identitatea r5g reconstruită pentru UUID-ul nou"],
    dovezi="GG-S3-Abort-Garda 10.12 09:48: ambele rapoarte ale copiei MTLCompilerService (03:29, 03:55) = SIGABRT LIBSYSTEM cod 4 „PThread Corruption” în _pthread_start al firului de ieșire al gărzii; în toate rapoartele de pe MacBook (și pe S2 instalat) libsystem_kernel/platform/pthread sunt încărcate în afara cache-ului, libsystem_c din cache. Probele GLPIN r2c: cheile adaptorului sunt 256, 257, 258 în orice proces (alocatorul copiei din cache pornește mereu de la 256).",
    aplicabilitate="SISTEMIC: tot codul adaptorului (gate-ul Metal, GLPIN, garda compilatorului), în toate procesele; în S3 GLPIN e atins de pthread_key_create al ORICĂRUI binar de pe disc (trie-ul libSystem.B), deci fără r1 toate acele chei ar fi venit din al doilea alocator",
    rollback="Cryptex-ul anterior (S2)", inlocuieste="—",
    note="Apelurile pure (șiruri/memorie, setjmp, syscall-uri, TSD get/set, once și mutex pe obiectele adaptorului) rămân pe import. De verificat separat: adaptorul S2 instalat ia și el cheia gate-ului Metal (demand.h) din copia din cache — posibilă suprapunere de chei în procesele care încarcă Metal (ipoteză, nedovedită; legătură posibilă cu ISS-053).")
'''
s=s.replace(anchor,new+anchor)
old='stare="CANDIDAT r1 — CONSTRUIT în cache-ul S3 10.12 02:28'
assert s.count(old)==1
s=s.replace(old,'stare="CANDIDAT r1b (10.12 ~10:30, compiler_guard.h 1f8b566d: firul de ieșire prin libsystem_pthread încărcat, GG-LIVE-LIBSYSTEM r1; ARMED arată live=…) — r1 a conținut căderea în testul real (CONTAINED, rc=0), dar în cache-ul S3 copia MTLCompilerService a murit cu „PThread Corruption” la pornirea firului de ieșire (cauza dovedită 10.12 09:48); r1b se construiește prin GG-S3-Refacere. Istoric r1: CONSTRUIT în cache-ul S3 10.12 02:28')
old='stare="CANDIDAT r5g — CONSTRUIT 10.12 01:53 (build/libhao_identity-r5g.dylib ddef0dd5, UUID 5A4F6845; admite adaptorul S3 53D3BDB7);'
assert s.count(old)==1
s=s.replace(old,'stare="CANDIDAT r5g — SE RECONSTRUIEȘTE în GG-S3-Adaptor r2 pentru UUID-ul adaptorului S3 r1b (versiunea ddef0dd5 pentru 53D3BDB7 arhivată în GG-ETAPA2/arhiva, neinstalată). Istoric: CONSTRUIT 10.12 01:53 (build/libhao_identity-r5g.dylib ddef0dd5, UUID 5A4F6845; admite adaptorul S3 53D3BDB7);')
open(p,'w',encoding='utf-8').write(s)
lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[col]=pre+t[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','CAUZA ABORTULUI GĂRZII DOVEDITĂ 10.12 09:48 (GG-S3-Abort-Garda r1, rapoarte/S3-abort-garda-20261210-094814): ambele rapoarte ale copiei MTLCompilerService (03:29 r2b, 03:55 r2c) = SIGABRT LIBSYSTEM cod 4 „PThread Corruption” în _pthread_start al firului de ieșire; firul principal era încă în printf-ul răspunsului (r2b) sau în dladdr (r2c), deci conținerea mergea. HAO încarcă libsystem_kernel/platform/pthread de pe disc (în toate rapoartele MacBook-ului, și pe S2), iar adaptorul, atins prin trie fără a fi încărcat de dyld, chema pthread_create din copia NEINIȚIALIZATĂ din cache (semnătura firului făcută cu alt token decât cel verificat de copia încărcată). Reparație SISTEMICĂ: GG-LIVE-LIBSYSTEM r1 + garda r1b; calificarea r2d verifică live=create:L și conținerea. Tot din acest drum: filtrul .ips al calificării reparat (calea anonimizată). || ')
upd('GG-ISS-028','10.12 ~10:30: în cache-ul S3 r1, GLPIN lua cheile (și ale driverelor, și ale ORICĂRUI binar de pe disc, prin trie-ul libSystem.B) din copia neinițializată a libsystem_pthread din cache — al doilea alocator, care pornește mereu de la 256 (probe r2c: 256/257 și 256–258), deci chei comune cu restul procesului. Nu s-ar fi văzut în calificarea r2c, ci după instalare. Reparat sistemic în adaptorul S3 r1b (GG-LIVE-LIBSYSTEM r1); calificarea r2d are proba „keys” (un singur alocator: k1<k2<k3, k2 eliberat prin adaptor e refolosit de copia încărcată). || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='cauza abortului de citit din .ips-ul rămas pe MacBook)'
assert t.count(o)==1
t=t.replace(o,'cauza abortului: „PThread Corruption” — HAO încarcă libsystem_kernel/platform/pthread de pe disc, adaptorul atins prin trie folosea copiile neinițializate din cache; reparația sistemică GG-LIVE-LIBSYSTEM r1 + garda r1b, refacere prin GG-S3-Refacere)')
open(q,'w',encoding='utf-8').write(t)
