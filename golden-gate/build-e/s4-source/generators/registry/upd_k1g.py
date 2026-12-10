p='data.py'; t=open(p,encoding='utf-8').read()
lines=t.split('\n')
assert lines[66]==']', lines[66]
iss=[
 ('GG-ISS-060','Vremea: fundalul dinamic (norii, ploaia, vântul care se mișcă) lipsește; se vede doar culoarea cerului după oră [canonic: încă fără corespondent]',
  'Alex 10.12 (după S3): Vremea merge excelent, dar fundalul nu are nori/animație, cum avea în build-urile C/D',
  'CAUZĂ PROBABILĂ (din jurnal, GG-MBP91-STRATEGIE-VREME-S3-R1): adaptorul ColorRamps K1d e intenționat îngust; în ambele rulări reale ale Vremii jurnalul arată GG_WEATHER_RAMP refused class=NVMTLTexture format=55 type=0 (R32Float 1D, de 6 ori) și format=115 (RGBA16Float); fără excepție, dar fără textură, deci straturile VFX care cer acele vederi nu se desenează',
  'ÎN LUCRU 10.12 15:40: K1g construit în GG-VREME-R4 (GG-LEGACY-METAL-TEXVIEW r1, vederile cu 5 argumente pentru toate formatele, sistemic); proba privată GG-VREME-R4-K1g.command de rulat de Alex (aprobarea lui Alex 10.12 15:26 „începe construirea pentru MacBook Pro”)',
  'GG-LEGACY-METAL-TEXVIEW r1 (K1g-a, CANDIDAT, neinstalat)',
  'GG-VREME-R2/rapoarte/Raport-VREME-R2-P1-20261208-013613.txt; GG-VREME-R1/Raport-VREME-P12-20261207-164051.txt; /mnt/project-files/GG-STRATEGIE-R1/GG-MBP91-STRATEGIE-VREME-S3-R1.md'),
 ('GG-ISS-061','Vremea: miniatura hărții nu arată precipitațiile (se vede doar harta) [canonic: încă fără corespondent; GG-ISS-008 rămâne închisă pentru crash]',
  'Alex 10.12 (după S3): harta mică fără stratul de ploaie',
  'CAUZĂ PROBABILĂ (dovedită parțial din jurnal): K1e creează dalele ASTC (GG_WEATHER_ASTC texture fmt=212 → 70 512x512 type=2 storage=1, de 4 ori, pe MTLIGAccelDevice), deci datele radar ajung, dar nu apare nicio încărcare (upload/blit/upload_decode_failed): datele intră pe un drum pe care K1e nu-l prinde; textura RGBA8 rămâne goală. Alternativă neexclusă: cadrele radar nu se compun (composeFetchFrames)',
  'ÎN LUCRU 10.12 15:40: K1g (GG-LEGACY-METAL-ASTC r2: clasele reale, toate encoderele blit, texturi din buffer și heap, MTLIO jurnalizat, o linie path= pe drum — jurnalul deosebește cele două cauze); proba privată GG-VREME-R4-K1g.command de rulat',
  'GG-LEGACY-METAL-ASTC r2 (K1g-b, CANDIDAT, neinstalat)',
  'aceleași rapoarte ca GG-ISS-060; GG-VREME-R1/K1e/WeatherASTC.m d9f2ae0f'),
]
lines[66:66]=['    '+repr(x)+',' for x in iss]
t='\n'.join(lines)
mk='rec(id="GG-ADAPTER-NO-TLV"'
assert t.count(mk)==1
k1g='''rec(id="GG-LEGACY-METAL-TEXVIEW", rev="r1 (10.12 15:40: GG-VREME-R4/K1g/WeatherRamp.m 9bd04032; în K1g = K1f-ds4 a2a23150 + K1g-a + K1g-b + 1 rând KeplerHAO.m 5a062c14)", strat="MODUL HARDWARE", modul="gfx-legacy-metal (GT 650M + HD 4000, driverele cu UUID exact) — libGGKeplerFramebuffer.dylib", stare="CANDIDAT r1 — construit de GG-VREME-R4-K1g.command (b51825c1), proba privată pe MacBook de rulat; neinstalat", contabilizat=False,
    titlu="Vederile de textură cu 5 argumente (…slices:swizzle:) pentru toate formatele și tipurile, în toate procesele armate: swizzle identitate → vederea nativă cu 4 argumente (echivalent exact); neidentitate restrâns (nil) și jurnalizat",
    fisiere=[("/usr/lib/hao/libGGKeplerFramebuffer.dylib (K1g, la instalare)","—","K1f-ds4 a2a23150")],
    sursa="WeatherRamp.m: ggAdded5 (GeForce) și ggWrapped5 (Intel, după nil-ul driverului) → rampa K1d neschimbată, apoi identityRequest → genericView (s4, gardă de adâncime), altfel refuse cu jurnal complet (format, tip, niveluri, felii, swizzle, sursa); gg_hao_weather_ramp_install(2) = sistemic, chemat de gg_hao_kepler_arm; jurnal propriu gg_k1g_log (os_log, 48 de linii pe proces; stderr doar cu GG_DIAG_STDERR=1); export nou gg_hao_texview_stats",
    dependente=["K1f-ds4 a2a23150 (baza)", "GG-LEGACY-METAL-ASTC r2 (aceeași bibliotecă)"],
    dovezi="GG-ISS-060: GG_WEATHER_RAMP refused format=55 type=0 (×6) și format=115 în Vremea reală (P12, R2-P1)",
    aplicabilitate="SISTEMIC: orice proces armat (VFX/RealityKit/SwiftUI cu efecte), doar pe driverele GeForceMTLDriver 8eca20a6 și HD4000 d5ce0008",
    rollback="K1f-ds4 a2a23150 (un singur fișier)", inlocuieste="GG-LEGACY-METAL-WEATHER r2 (K1e) doar ca rampă: drumul ColorRamps rămâne identic",
    note="Lecția KGP Maps respectată: activare doar pe UUID-urile exacte; swizzle-ul neidentitate rămâne restrâns până la dovadă.")
rec(id="GG-LEGACY-METAL-ASTC", rev="r2 (10.12 15:40: GG-VREME-R4/K1g/WeatherASTC.m 83a279db, peste K1e d9f2ae0f)", strat="MODUL HARDWARE", modul="gfx-legacy-metal (GT 650M + HD 4000) — libGGKeplerFramebuffer.dylib", stare="CANDIDAT r2 — construit de GG-VREME-R4-K1g.command (b51825c1), proba privată (k1gtest 001272e8) de rulat; neinstalat", contabilizat=False,
    titlu="Emularea ASTC 8×8 pe toate drumurile și în toate procesele armate: clasele reale ale texturilor/vederilor, toate encoderele blit, texturi din MTLBuffer și MTLHeap, MTLIO jurnalizat; o linie path= pe drum",
    fisiere=[("/usr/lib/hao/libGGKeplerFramebuffer.dylib (K1g, la instalare)","—","K1f-ds4 a2a23150")],
    sursa="WeatherASTC.m: hookTextureReal (doar clasele cu implementare proprie), origEnter/origLeave (nivelul clasei pe fir: [super …] fără recursie), hookBlitClass (commandBuffer, fără reținere, cu descriptor; copyFromTexture și citirea înapoi jurnalizate), wBufTex (decodare la creare), wHeapTex (textură emulată în afara heap-ului), wNewIOQueue (jurnal); export nou gg_hao_k1g_astc_stats",
    dependente=["K1f-ds4 a2a23150 (baza; CPUGUARD rămâne în lanț)", "GG-LEGACY-METAL-TEXVIEW r1 (aceeași bibliotecă)"],
    dovezi="GG-ISS-061: 4 dale 212 create în Vremea reală, nicio încărcare jurnalizată (P12, R2-P1)",
    aplicabilitate="SISTEMIC: orice proces care primește ASTC pe GPU fără ASTC (Hărți, Vremea, widgeturi), aceeași activare pe UUID",
    rollback="K1f-ds4 a2a23150 (un singur fișier)", inlocuieste="emularea ASTC K1e (în GG-LEGACY-METAL-WEATHER r2)",
    note="Dacă după instalare nu apare niciun path= de încărcare în Vremea, cadrele nu se compun (urmează rețeaua/autorizarea WeatherKit, separat).")
'''
t=t.replace(mk,k1g+mk)
open(p,'w',encoding='utf-8').write(t)
