p='data.py'; s=open(p,encoding='utf-8').read()
anchor='\n# ---------- CANDIDAT / STUDIU fără patch ----------'
assert anchor in s and 'GG-HAO-PLANWORD-GUARD' not in s
rec='''
rec(id="GG-HAO-PLANWORD-GUARD", rev="r1 (10.12 19:55: GG-ETAPA2/libhao/22-HAO-PLANWORD-GUARD-r1.patch 99ebb7c5; arbore c3c11435 + 22 = 63830ec8)", strat="NUCLEU HAO", modul="core (libhao: puntea nativ↔oaspete, independent de hardware)", stare="CANDIDAT S4 — scris, de construit privat (GG-ETAPA2/l2/GG-L2-Construire.command b9028534), neinstalat; ales de Alex 10.12 (card: „Gardă sistemică în S4”)", contabilizat=False,
    titlu="Nicio adresă de plan HAO (planurile comune unknown_* și arena planurilor) nu ajunge în registrele aplicației oaspete: test după fiecare apel nativ (x0–x3, x21, inclusiv reluarea async pe coadă) și pe argumentele callback-urilor; la prima apariție pe drum o linie GG_HAO_PLANWORD în jurnalul unificat (drumul, registrul, ținta nativă, adresa de întoarcere a oaspetelui), cuvântul șters",
    fisiere=[("src/bridge.c 11620fd6, src/runtime.c fdc5a30c, include/hao/runtime.h 92777009","libhao L2 (de construit)","libhao L1 fbafeff5 / E1F74400")],
    sursa="patch 22 peste L1 c3c11435; punct unic de trecere hao_native_invoke (toate apelurile native ale oaspetelui) + plain_arg (callback-uri)",
    dependente=["libhao L2 în tranzacția S4 (Cryptex + snapshot)", "proba AirDrop iMac→MacBook după S4 (jurnal GG_HAO_PLANWORD)"],
    dovezi="GG-ISS-056: 3 rapoarte sharingd pe 3 build-uri libhao, swift_retain(&unknown_import_sitepack) ca obiect al unui Character, într-un job Swift async; analiza statică a sursei L1 (10.12 19:40) a lăsat două drumuri nefiltrate",
    aplicabilitate="SISTEMIC: toate procesele sub HAO, toate apelurile native și callback-urile",
    rollback="libhao L1 fbafeff5 (snapshotul anterior S4)", inlocuieste="—",
    note="Diagnostic + izolare: dacă garda prinde cuvântul, căderea dispare și jurnalul numește locul exact pentru reparația de cauză; nu schimbă nimic altceva. Varianta doar-diagnostic GG-HAO-IPTR-DIAG r1 (VM, nelivrată) retrasă în favoarea acesteia."),
'''
s=s.replace(anchor, rec+anchor,1)
open(p,'w',encoding='utf-8').write(s)
