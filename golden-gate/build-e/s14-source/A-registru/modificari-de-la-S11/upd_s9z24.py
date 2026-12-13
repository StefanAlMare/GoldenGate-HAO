# upd_s9z24.py — 12.12 21:20: GG-S11-Diferential r1 405cc272 (doar citire, MacBook S11 față de iMac nativ): ISS-068 localizat în WirelessProximity din bluetoothd; ISS-057: cele ~650 mesaje ilizibile vin toate din kernel; volumul jurnalului normal, fără legătură cu 28.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
R = 'GG-S11-Diferential r1 405cc272 (21:00–21:08, rapoarte/Diferential-20261212-210054.txt + dosar; doar citire, fără sudo; MacBook S11 41290CA7 a doua pornire 19:41:40, libhao L9 666f6f2a, macOS 27.2.1 26B131; iMac 26.7.3 25G342 nativ; PASS 9 / FAIL 0)'
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('12.12 21:20 ' + R + ': LOCALIZAT în bluetoothd (nativ, pid 173): componenta WirelessProximity eșuează „RPIdentity: fetch failed” (19:44:43 înainte de login, 19:46:07 ×2, 20:00:14), deci la fiecare rotație a adresei BLE (~12 min, 7× de la pornire) „cannot update auth tag (identitySelf=no)”; în ACELAȘI proces componenta CBDaemonServer primește identitățile („Identities get completed: 240 total”, „Self identity … Created”). Deci rapportd și identitățile există; cade doar drumul de citire al WirelessProximity. '
    'rapportd de sistem: MacBook nepornit (runs 0; 3 servicii: AutoUnlock…, aps.servicediscovery, ApplicationService.ServiceDiscovery), iMac pornit doar pentru AutoUnlock (singurul lui serviciu) → nu e sursa identităților, nu e cauza. bluetoothd are pe ambele dreptul com.apple.rapport.Client și lookup com.apple.rapport. iMac (26.7) nu scrie deloc acest drum în ultima oră: comparația e limitată de versiunea diferită. Fără patch; pasul următor: numele exact al serviciului căutat (refuzurile launchd pentru bluetoothd) și drumul de succes pe iMac de la pornirea bluetoothd.'))
upd('GG-ISS-057', P('12.12 21:20 ' + R + ': ATRIBUIT: 650 din 656 mesaje ilizibile din ultimele 10 min (490 174 linii, 0,13%) și toate 410 din fereastra S11 20:01–20:11 (193 155 linii) vin din KERNEL: processID 0, imaginea procesului 037E7B86-0AC8-3C67-AFB8-7C2C86435E9A, fără imagine expeditor, fără formatString, ACELAȘI traceID 0x125c700080004 (un singur punct de jurnalizare), ~1/s, pe 340 de fire kernel. iMac: 0 cu această semnătură (2 mesaje ScreenTimeAgent ilizibile din 570 844). '
    'Concluzie: NU vin din libhao/27/28 (rulează în userspace) și nu din cache-ul Cryptex (72C64D87 decodat); sursa e colecția kernel Build E (șirurile „precomposed” ale kernelului lipsesc). Fereastra S10 nu mai e în jurnal (rotită). Rămâne DESCHIS: identificarea punctului kernel (UUID kernel, uuidtext, mesajele lizibile vecine pe aceleași fire), doar citire.'))
upd('GG-ISS-063', P('12.12 21:20 ' + R + ' (informativ, întrebarea lui proprietar 18:29): volumul jurnalului MacBook e normal: 490 174 linii/10 min față de 570 844 pe iMac-ul nativ; cei mai mari producători MacBook: searchpartyuseragent 84 811, Weather 49 480, kernel 45 434, trustd 42 251, airportd 41 650; patch-ul 28 a scris 6 linii de la pornire. Miile de mesaje NU vin din 28.'))
open(p, 'w', encoding='utf-8').write('\n'.join(lines)); print('ok')
