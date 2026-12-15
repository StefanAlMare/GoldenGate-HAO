# L13 — plan de lucru (15.12 02:55, firul MacBook). Baza: L12 ddf1cae9, arborele /tmp/l12/c (jit.c e5f7dc68), acceptat în S17.
Ținta: findmylocateagent sub limita fatală 15 MB (S17: media la oprire 20,1 MB, 11 opriri / 22 min; S16 32,0; L10 21,0).
Date existente (fără probă nouă): S15-Noapte-20261214-041848/findmy/f-1.txt (L10, pid 18450): 1,2 s 8,0 MB; 2,5 s 15,0 MB (arenă 3,4, Malloc 5,3,
alt Untagged 2,6); 4 s 21,0 MB (arenă 6,4, Malloc 6,7, alt Untagged 3,3); oprit la 21,4 s cu 23 480 KB. Fără cod tradus ≈ 14,6 MB la 4 s.

## 4b GG-HAO-CODE-BUDGET (jit.c)
- footprint_ledger() există (jit.c ~6880): phys_footprint + limita din ledger. aot_fits() o folosește doar la încărcare.
- Nou: code_budget_ok(): sub o limită finită, dacă amprenta ≥ limita − rezerva (rezerva = max(1,5 MB, limita/8)) → cache_exhausted()
  (mecanismul existent: nimic nou tradus, ratările merg în interpretor, aot_lazy_take nu mai umple pagini).
- Puncte de verificare: deschiderea unei pagini noi de cod JIT (block_open/block_commit când cache_ptr trece pe o pagină nouă),
  aot_lazy_fill (înainte de lazy_write), cache_alloc_pages (blob AOT întreg). Indexul phys_footprint din șablon memorat o dată.
- HAO_AOT_LIMIT_KB (comutator de test existent) înlocuiește limita și pentru buget, ca proba să-l poată forța pe un program de test.

## 4c GG-HAO-TABLES-RELEASE
- gmap.c: grow() păstrează toate tabelele vechi (n->prev = t) pentru cititorii fără lacăt → ~2× tabela finală rezidentă
  (hao_gmap_claim 1,3–1,8 MB la findmylocateagent). Eliberare sigură doar cu perioadă de grație; de studiat tiparul cititorilor.
- dsc.c usd_tables(): tabelele închiderii OpenUSD (0,45–0,51 MB) construite o dată și păstrate; de eliberat după interogările de pornire
  (reconstruite la cerere, rar).
- hao_aot_load: temporarele încărcării (0,26–0,45 MB).

## GG-ISS-080 (numele după semnătură) — atinge tot lanțul cache-urilor (generator, --check, clasificator, manifeste, Dupa): separat.

## Ciclul pentru Alex la fiecare libhao nou: Construire (~20 min) + Pregatire (~12) + Instalare (~40) + Dupa (~10).
