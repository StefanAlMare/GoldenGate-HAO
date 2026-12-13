# upd_s9z66.py — 13.12 21:30: reconcilierea §0 (starea curentă măsurată) cu realitatea fizică, înaintea predării MBP91-S14:
# §0 rămăsese la S10 (+ nota C1 cu S11); acum S14 60BE1E0E. Sursa: GG-SNAPSHOT-S12/S13/S14 (inventarul măsurat, GG-S1x-tranzactie.json),
# rapoartele Instalare-S12/S13/S14 și Dupa-S12/S13/S14. Profilul: câmpul snapshot_pornire rămăsese la S12 → S14.
import re
p = 'stare_s8.py'; s = open(p, encoding='utf-8').read()
def rep(old, new, cnt=1):
    global s
    assert s.count(old) == cnt, (old[:80], s.count(old)); s = s.replace(old, new)
rep('SNAP_S8 = "84C69357-6EE3-4BC4-9DD6-770570F78DB8"   # S10 (11.12 23:30); S9 = C717523B, S8 = 77A5E856',
    'SNAP_S8 = "60BE1E0E-F680-436B-AFED-B491EA9ACEEF"   # S14 (13.12 18:57); S13 = 0B3BFE8B, S12 = 3DA267B4, S11 = 41290CA7, S10 = 84C69357')
i = s.index('REF_S8 = '); j = s.index('\n# (cale, mărime B sau None, sha256 complet, rețete purtate, notă)')
s = s[:i] + '''REF_S8 = "0B3BFE8B-BA2A-483B-9D04-17C16886CD20 (S13, ținta revenirii imediate); referința ACCEPTATĂ: S12 3DA267B4-0905-4FF0-8D53-01AF23D44D0F (proprietar, 13.12 02:25, card de decizie)"
ACCEPTANTA_S8 = ("GG-S14-Dupa r1 feed1f14, 13.12 19:07–19:22 (rapoarte/Dupa-S14-20261213-190743.txt): PASS 44 / FAIL 2 / NOT_VERIFIED 0. "
  "Cele 2 FAIL = GG-ISS-076 (apelul apare pe ecran la +15.0 s FaceTime și +30.2 s mobil; comenzile 29–32 arată că nu e de la cache-uri și nici de la HAO: pornirea la rece a aplicației de apel, cod nativ, plus lanțul notificării). "
  "GG-ISS-034 REZOLVAT: FaceTime video în ambele sensuri, cu sunet; garda r2 INSTALLED 1 / REFUSED 0. /usr/lib/hao/aot = 958 cache-uri = manifestul 791127ab; 0 refuzuri sandbox (Data, FaceTime, Telefon, /usr/lib/hao). "
  "S14 NU e acceptat ca întreg: referința acceptată rămâne S12 3DA267B4 (GG-S12-Dupa 81/0/0, GG-ISS-068 rezolvat). Fără snapshot de închidere: erorile urmărite nu sunt închise.")
ROLLBACK_S8 = "GG-S14-Instalare --revenire (RTOKEN REDACTED) → conținutul S13 0B3BFE8B → GG-S13-Instalare --revenire (RTOKEN REDACTED) → S12 3DA267B4 → GG-S12-Instalare --revenire (RTOKEN REDACTED) → S11 41290CA7 → S10 84C69357 (RTOKEN REDACTED) → …"
''' + s[j:]
rep(''' ("/usr/lib/hao/libhao.dylib", 4865968, "1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910",
  "R3 01–05 + 06 GENRES-BARE + 07 STUB-BINDER-QUIET + 08–16, 18–21 (ramura USDZ) + 17 ERRBOX-XI + 26 STACKWORDS-L1", "L6, UUID C8A4CAEE-E893-3091-85F8-D02464790787; arbore 9c35a9bb; fără 22/23 PLANWORD, 24 STACKWORDS r1–r5, 25 LOWLIMIT"),''',
''' ("/usr/lib/hao/libhao.dylib", 4877152, "752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7",
  "R3 01–05 + 06 GENRES-BARE + 07 STUB-BINDER-QUIET + 08–16, 18–21 (ramura USDZ) + 17 ERRBOX-XI + 26 STACKWORDS-L1 + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 + 29 SWIFT-ACFUNCS r1",
  "L10, UUID 0B960629-8BE2-3460-8C17-19E2DEC3E8D9; din S12 (înainte L9 666f6f2a în S11, L6 1758a308 în S8–S10); fără 22/23 PLANWORD, 24 STACKWORDS r1–r5, 25 LOWLIMIT"),
 ("/usr/lib/hao/libGGAVCGuard.dylib", 42752, "83589c2603617a0f19304c3b629fb83f7db7749d0908dffae23e1be24934d171",
  "HAO-AVC-GROUPGUARD r2", "UUID 00A9B8D4-A5E2-304A-A3A0-99AA68280700, compatibilitate 1.0.0, sursa 512c2e68; din S14 (înainte r1 3ca93b44 în S13)"),
 ("/usr/libexec/avconferenced", 247664, "0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36", "HAO-AVC-GROUPGUARD (încărcarea)",
  "binar Apple: GG a adăugat LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib DOAR în felia x86_64 (felia arm64e neatinsă), semnătură ad hoc; original 3c6e0c08 (247728 B); din S13; NU se publică"),
 ("/usr/lib/hao/aot (958 cache-uri AOT)", 3862394407, "manifest 791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12", "HAO-AOT-SISTEM r1 (necontabilizat: cache-uri)",
  "generația libhao 0b960629; root:wheel 644, fără flags/ACL/xattr; din S14; copia din Data /private/var/db/hao (sursa) rămâne până la acceptarea S14"),''')
rep('"AOT 958 cache-uri refăcute pentru L6 17:49 (necontabilizate)"', '"AOT: 958 cache-uri în Data, generația L10 0b960629 (sursa copiei din /usr/lib/hao/aot; necontabilizate)"')
rep('L6 = "libhao L6 1758a308"', 'L6 = "libhao L10 752866dd"')
rep(' "GG-HAO-MENUGUARD": (ACC, "K1m a03a3876", "r1; ISS-070; acceptat Dupa-S9 52/0/0 (1 intervenție reală, Weather)"),',
    ''' "GG-HAO-MENUGUARD": (ACC, "K1m a03a3876", "r1; ISS-070; acceptat Dupa-S9 52/0/0 (1 intervenție reală, Weather)"),
 "GG-KEPLER-AIR-I16": (ACC, "K1n a9e66d03", "r1; GG-ISS-069 închis (GG-S10-Dupa 68/0/0; GG-S12-Dupa: armat 43, legalizate 6, refuzate 0)"),
 "GG-HAO-SWIFT-ACFUNCS": (ACC, L6, "29 r1; S12 acceptat (GG-S12-Dupa 81/0/0; GG-ISS-068 rezolvat)"),
 "GG-HAO-AVC-GROUPGUARD": ("INSTALAT, ACCEPTAT ÎN APELURI REALE (S14 neacceptat ca întreg)", "libGGAVCGuard 83589c26 + avconferenced 0761d373", "r2; GG-ISS-034 rezolvat: FaceTime video în ambele sensuri (comanda 28)"),''')
s = s.replace('# stare_s8.py — 12.12 01:35: SINGURA stare curentă măsurată = S10 84C69357',
              '# stare_s8.py — 13.12 21:30 (upd_s9z66): SINGURA stare curentă măsurată = S14 60BE1E0E (înainte, 12.12 01:35: S10 84C69357)', 1)
open(p, 'w', encoding='utf-8').write(s); print('ok stare')
g = 'gen.py'; t = open(g, encoding='utf-8').read()
o1 = 'A("## 0. STAREA CURENTĂ MĂSURATĂ — S10 (singura sursă; restul documentului e istoric; cheia JSON păstrează numele stare_curenta_s8)")'
o2 = 'A(f"Snapshot de pornire **{S8.SNAP_S8}** (S10: libhao L6, K1n, identitate r5i), referință {S8.REF_S8}. Sursa: inventarul măsurat S8 + tranzacțiile S9/S10 + re-măsurarea GG-S10-Dupa pas 0. Acceptanța: {S8.ACCEPTANTA_S8} Rollback: {S8.ROLLBACK_S8}.")'
assert t.count(o1) == 1 and t.count(o2) == 1
t = t.replace(o1, 'A("## 0. STAREA CURENTĂ MĂSURATĂ — S14 (singura sursă; restul documentului e istoric; cheia JSON păstrează numele stare_curenta_s8)")')
t = t.replace(o2, 'A(f"Snapshot de pornire **{S8.SNAP_S8}** (S14: libhao L10, garda AVC r2, cache-urile AOT în /usr/lib/hao/aot, K1n, identitate r5i), referință {S8.REF_S8}. Sursa: inventarul măsurat S14 (GG-SNAPSHOT-S14/GG-S14-inventar-activ-masurat.txt) + tranzacțiile S12/S13/S14 (GG-S1x-tranzactie.json) + GG-S14-Dupa. Acceptanța: {S8.ACCEPTANTA_S8} Rollback: {S8.ROLLBACK_S8}.")')
t = t.replace('A("**Starea fizică la checkpointul C1:** " + S8.CHECKPOINT_C1)', 'A("**Istoric — starea fizică la checkpointul C1 (12.12 22:35):** " + S8.CHECKPOINT_C1)', 1)
open(g, 'w', encoding='utf-8').write(t); print('ok gen')
q = 'profile.py'; u = open(q, encoding='utf-8').read()
old = '3DA267B4-0905-4FF0-8D53-01AF23D44D0F (S12, 13.12 01:37:'
assert u.count(old) == 1, u.count(old)
u = u.replace(old, '60BE1E0E-F680-436B-AFED-B491EA9ACEEF (S14, 13.12 18:57: S13 + garda AVC r2 83589c26 în locul r1 3ca93b44 + cele 958 de cache-uri AOT în /usr/lib/hao/aot, manifest 791127ab; GG-S14-Dupa 19:22: 44/2/0, cele 2 FAIL = GG-ISS-076; FaceTime video în ambele sensuri; NEACCEPTAT ca întreg; revenire GG-S14-Instalare --revenire, RTOKEN REDACTED). ÎNAINTE: 0B3BFE8B-BA2A-483B-9D04-17C16886CD20 (S13, 13.12 04:37: S12 + garda AVC r1 3ca93b44 + avconferenced 0761d373 (LC_LOAD_DYLIB doar în felia x86_64); GG-S13-Dupa: FAIL (garda r1 păstra cam2); revenire GG-S13-Instalare --revenire, RTOKEN REDACTED). ÎNAINTE: 3DA267B4-0905-4FF0-8D53-01AF23D44D0F (S12, 13.12 01:37:')
open(q, 'w', encoding='utf-8').write(u); print('ok profile')
