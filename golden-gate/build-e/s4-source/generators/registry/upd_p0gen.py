# P0: starea fizică curentă în antetul registrului (JSON + MD), 10.12 după K1g.
p='gen.py'; t=open(p,encoding='utf-8').read()
NOTA=("Stare la 10.12 16:52 (măsurată, nu dedusă): pornire din 46BA8228-C855-4F7C-91FB-DCDFA7573076 (K1g, GG-SNAPSHOT-K1g aplicare PASS) = S3 CC484768 + libGGKeplerFramebuffer K1g 275d24e9 în locul K1f-ds4 a2a23150. "
 "S3 (GG-S3-Instalare 10.12 13:08–13:27, acceptat GG-S3-Dupa 14:07 PASS 23/0/2): identitatea r5g dccce48d, libhao L1 fbafeff5 (UUID E1F74400, R3 + 06..21), Cryptex S3 os.dmg 5e52428f = cache CFA34DA5 cu adaptorul d76e4be4 / F68F36C2 (GLPIN r5, garda compilatorului r1c, LIVE-LIBSYSTEM r2, DIAG-QUIET r1, admiterea Kepler nativă). "
 "Neschimbate față de R6E: ingress c79544cf, OBJC-GAP d8c87c04, lowerer 50d01dad, libhao_swift_compat 0d40a6c4, /usr/libexec/hao d838eee0, if/ 9 unități, definiții 26B131-4 577094c7 (Data), 958 cache-uri AOT. "
 "Inventarul măsurat al CC484768: GG-SNAPSHOT-K1g/GG-K1g-inventar-activ-masurat.txt (10.12 14:47Z). Acceptanța K1g în curs (Vremea + GG-K1g-Dupa).")
o='"stare_fizica":{"model":"MacBookPro9,1","snapshot":SNAP,"nota_20261209":'
assert t.count(o)==1
t=t.replace(o,'"stare_fizica":{"model":"MacBookPro9,1","snapshot":SNAP,"nota_20261210":'+repr(NOTA).replace("'",'"')+',"lant_rollback":"46BA8228 (K1g) → CC484768 (S3) → F237AE10 (S2) → 46C43500 (R6C/R6E) → 473967BD (R5B) → 224990E0 → AC9DC9AB → 0EAC206B (R4) → 3E52E2F0 (R3) → 90FEAB55 (R1) → BE08ECE5; K1g: GG-K1g-Instalare --revert; S3: GG-S3-Instalare --revenire-cryptex, apoi GG-SNAPSHOT-S3 --rollback","nota_20261209":')
o='A("**STARE CURENTĂ (09.12 16:52'
assert t.count(o)==1
t=t.replace(o,'A("**STARE CURENTĂ (10.12 16:52, măsurată):** "+'+repr(NOTA)+')\nA("")\nA("**STARE ANTERIOARĂ (09.12 16:52')
open(p,'w',encoding='utf-8').write(t)
