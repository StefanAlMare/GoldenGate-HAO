# upd_s9z37.py — 13.12 00:55: ISS-068 cauza (observația lui proprietar 00:16 + reanaliza jurnalelor Sonda12, fără rulări noi) + golul HAO găsit static + profil.
import ast, json
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 00:55 CAUZA (doar citire; reanaliza dosarului Sonda12-20261213-000357, fără rulări noi pe MacBook): '
    'OBSERVAȚIA LUI proprietar (00:16): cu MacBook pe „Doar contacte” apare o singură icoană; toate celelalte Mac-uri native ale lui sunt pe „Oricine” și apar o singură dată ⇒ dublura NU e comportament nativ, e defect al portării (închide NEDOVEDIT-ul din 00:25). '
    'LANȚUL: iMac rapportd 551 (00:09:42.869) face PairVerify cu anunțul de împerechere al MacBook-ului (endpoint B5855411) prin apelul distributed $s8rapportd25RPPairingDistributedActorC28startPairVerifyWithSessionID22createEncryptionStream10Foundation4UUIDVSb_tYaKFTE pe AWDL; '
    'MacBook rapportd 478 (00:09:43.334–.335): „Handling message of type remoteCallProtobuf” → „Performing remote call” → „Returning singleton” (actorul e găsit) → în 1 ms „CallID threw error” + „Error is not codable, attempting to convert to NSError”; '
    'iMac 00:09:43.231: „PairVerify error: Error Domain=Distributed.ExecuteDistributedTargetError Code=1” → „Invalidating actor” → endpointul B5855411 rămâne nelegat de cont (icoana de persoană). '
    'MARTOR în aceeași fereastră: același apel startPairVerify… + processPairVerifyData… către un aparat nativ (00:09:56.625–00:09:57.880) → „PairVerify completed successfully”. '
    'GOLUL HAO (static, sursa hao-runtime e0422273 + patch-urile 01–28, niciunul nu atinge swift.c/swiftmeta.c): src/swift.c hao_swift_register_image predă runtime-ului Swift nativ doar __swift5_protos, __swift5_types, __swift5_types2 și __swift5_proto (prin swift_registerProtocols / swift_registerTypeMetadataRecords / swift_registerProtocolConformances); '
    'libswiftCore nativ (cache x86_64 26B131, trie de exporturi citit) nu exportă nicio funcție de înregistrare pentru funcțiile accesibile, doar _swift_findAccessibleFunction; în runtime-ul Swift pe Mach-O, __swift5_acfuncs se încarcă numai din callback-ul dyld de adăugare a imaginii (ImageInspectionMachO.cpp initializeAccessibleFunctionsLookup), care nu vede imaginile oaspete ⇒ '
    'swift_findAccessibleFunction întoarce nul pentru orice țintă distributed din cod oaspete ⇒ libswiftDistributed (dispatchToDistributedAccessor) aruncă ExecuteDistributedTargetError (targetAccessorNotFound); se potrivește cu eroarea la 1 ms după rezolvarea actorului. '
    'În plus: swiftmeta.c accessible_functions() pregătește insula pentru accesorul distributed (K_DISTRIBUTED) doar ca punte de registre neexactă (semnătura e swiftasync cu 9 argumente; varianta cu izolare, bitul 1 din Flags, are 11) și ignoră bitul 1. '
    'Punctul de legare există: libswiftDistributed cheamă swift_findAccessibleFunction prin stub-ul 0x7ff9239a88ee → slot GOT unificat 0x7ff94009c238 (cache S4, adrese nealunecate). '
    'SISTEMIC: lovește orice proces tradus cu actori Swift distributed executați de un sistem de actori nativ (Network Distributed, XPCDistributed etc.), nu doar rapportd/AirDrop. Aceeași clasă de gol: __swift5_replace/__swift5_replac2 (înlocuiri dinamice) nu sunt nici ele predate; consumatorii lor sunt de evaluat. '
    'REPARAȚIE PROPUSĂ (candidat, NEAPLICAT, nescris): GG-HAO-SWIFT-ACFUNCS: (1) index al secțiunilor __swift5_acfuncs oaspete, construit la înregistrarea imaginii; (2) importul swift_findAccessibleFunction al consumatorilor nativi legat la o funcție HAO: întâi căutarea nativă, apoi indexul oaspete; (3) punte swiftasync exactă pentru accesorul distributed (9 argumente; 11 dacă bitul 1). '
    'Fără privilegii noi, fără relaxarea autorizării, fără jetsam, fără fișiere Apple modificate; S10 rămâne referința. '
    'PASUL URMĂTOR: Sonda13 (doar citire) pe sistemul S11 instalat: rapportd rulează sub HAO, recordul din __swift5_acfuncs al rapportd și biții lui Flags, versiunea libswiftDistributed nativ încărcat. '
    'Răspuns lui proprietar 00:20.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok data')
q = 'profile.py'; t = open(q, encoding='utf-8').read()
anchor = '   "airdrop_descoperire": '
i = t.index(anchor); j = t.index('\n', i)
old = t[i:j]
val = json.loads(old[len(anchor):].rstrip(','))
val = val + (' || 13.12 00:55: dublura din modul „Oricine” e defect de port (Mac-urile native apar o dată): iMac-ul nu poate verifica (PairVerify) anunțul de împerechere al MacBook-ului, pentru că rapportd tradus nu poate executa ținte Swift distributed '
       '(runtime-ul Swift nativ nu vede __swift5_acfuncs din imaginile oaspete; HAO nu le predă). Cu „Doar contacte” apare o singură icoană. Reparația aparține HAO (GG-HAO-SWIFT-ACFUNCS, propus).')
t = t[:i] + anchor + json.dumps(val, ensure_ascii=False) + ',' + t[j:]
open(q, 'w', encoding='utf-8').write(t); print('ok profile')
