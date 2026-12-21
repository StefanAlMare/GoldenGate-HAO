# MacBookPro9,1 · Golden Gate Build E · S26

[English / Română](README.md) · [GitHub](../../../README.ro.md#mbp) · [JSON](EVIDENCE.json)

Pe 21 decembrie 2026, proprietarul a acceptat S26 și a încheiat investigația pe MacBook Pro de 15″ din 2012. Calculatorul folosește un Core i7-3615QM, Intel HD 4000, NVIDIA GeForce GT 650M și GMUX. Instalarea de pe SATA intern provine din sistemul de dezvoltare mutat de pe USB.

**Domeniul rezultatului.** Testele fizice raportate privesc un singur calculator. AMFI a rămas dezactivat global, SIP redus și Authenticated Root dezactivat. Instalarea curată, actualizarea și revenirea fizică au nevoie de teste separate. [Instalatorul USB](../../installer/e2-source/STATUS.ro.md) are propria calificare.

## Ce s-a schimbat după S24

S25 a restaurat serviciile Apple pentru Spotlight și apelurile video. La 20 decembrie, Cryptex S5 a preluat cele trei intervenții de compatibilitate. CoreWiFi a revenit la exemplarul original Build E. Cele patru servicii urmărite au fost raportate cu semnătură Apple. Aceste verificări nu certifică fiecare fișier din macOS.

La S26, L18 tratează doar argumentele de tip selector la apelurile Objective-C și separă cache-urile celor două copii VoiceOver Utility. logd_reporter a trecut șase moduri de test. Proprietarul a confirmat FaceTime și VoiceOver Utility.

| Verificare raportată | Reușite | Eșecuri | Neverificate |
|---|---:|---:|---:|
| S25 | 24 | 0 | 0 |
| Cryptex S5 · 20.12 | 26 | 0 | 0 |
| S26 · după pornire | 42 | 0 | 0 |
| S26 · închidere | 41 | 0 | 0 |

Seriile se suprapun. Nu le aduna. [Dovezile](EVIDENCE.json) separă rezultatele raportate de verificările surselor. Jurnalele fizice brute rămân private. [Istoricul](HISTORY.ro.md) păstrează cele 86 de fișe anterioare, observațiile 086 și 087, încercările respinse și limitele acceptate.

## Versiuni și proveniență

Din cele 69 de intervenții, 55 țin de HAO, 11 de Cryptex și 3 de Data. Cele două variante ale protecției arhivelor Metal au consumatori diferiți. Cele 69 de înregistrări au 68 de identificatori. Nu sunt 69 de instalări independente.

[lythka / hao-runtime](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286) · [OCLP · 3.0.0](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/opencore_legacy_patcher/constants.py) · [PatcherSupportPkg 2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) · [HAO MIT](../r3-source/export/LICENSES/hao-runtime-e0422273.LICENSE) · [NOTICE](../../../NOTICE.md)

Versiunile OCLP și PSP corespund codului sursă declarat pentru Build E. EFI rămâne la proprietar. StefanAlMare a condus proiectul și testarea fizică. Implementarea MBP9,1 a fost dezvoltată cu Claude. Auditul surselor și documentația au fost pregătite cu ChatGPT. Licențele componentelor terțe se păstrează.

## MacBook Pro de 15″ din 2012 · Investigație încheiată

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

### 69 de patch-uri active

[Istoric complet](HISTORY.ro.md) · [Compilare și verificare](BUILD.ro.md) · [Surse și dovezi](PATCHES.ro.md)

<details>
<summary><strong>01–24 · Pornirea utilitarelor Xcode → Adaptarea funcțiilor Metal</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p01">Pornirea utilitarelor Xcode</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite lansarea uneltelor Xcode prin xcrun pe Intel.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p02">Versiunile bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Oferă aplicațiilor versiunile bibliotecilor încărcate de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p03">Variabilele de mediu DYLD</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Aplică proceselor traduse aceleași reguli DYLD pe care le folosesc uneltele native de compilare.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p04">Meniul Partajează</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corectează ordinea argumentelor pentru ca meniul contextual să afișeze opțiunile de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p05">Clase opționale absente</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Tratează clasele indisponibile pe Intel ca valori nule, inclusiv la descărcările în fundal.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p06">Lansarea programelor ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Trimite cererile de pornire ARM către HAO pentru programe precum Python și instrumentele de diagnostic.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p07">Camera în FaceTime și Photo Booth</a></strong><br/><sub>HAO · intrare Metal</sub><br/><br/>Protejează WindowServer la pornirea camerei, astfel încât imaginea de pe ecran să rămână stabilă.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p08">Arhive Metal pentru alte plăci grafice</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Dock și Safari să refuze o arhivă precompilată pentru altă placă fără să se închidă.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p09">Centru de control</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Adaugă descrierile necesare pentru glisoare și tastele funcționale.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p10">Pornirea aplicației Vremea</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Descrie formatul datelor WeatherKit de care aplicația are nevoie la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p11">Orientarea interfeței</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Corectează direcția glisoarelor și poziția pictogramelor din bara de meniu.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p12">Rezultate asincrone în Swift</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Convertește rezultatele generice folosite de AirDrop și de serviciul de partajare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p13">Erori Swift fără valoare</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Păstrează valoarea nulă între ARM și Intel când AirDrop verifică dacă a apărut o eroare.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p14">Definiții de interfață pentru Dock</a></strong><br/><sub>HAO · definiții pe volumul Data</sub><br/><br/>Leagă interfețele Dock și SkyLight de definițiile pregătite pentru această versiune de macOS.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p15">Intrarea apelurilor Metal</a></strong><br/><sub>HAO · intrare Metal</sub><br/><br/>Adaptează cererile grafice ale aplicațiilor traduse pentru driverele Intel HD 4000 și NVIDIA GT 650M.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p16">Fundalul animat din Vremea</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Pregătește texturile și efectele meteo pentru cele două plăci grafice ale MacBook-ului.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p17">Crearea texturilor</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează cererile pentru texturi pe care driverele vechi nu le pot crea în forma solicitată.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p18">Driverele OpenGL și OpenCL</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Împiedică apelarea funcțiilor de curățare ale driverului grafic după ce acesta a fost scos din memorie.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p19">Adâncime și șablon grafic</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Combină două formate de randare pentru ca placa să poată desena harta din Vremea.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p20">Accesul procesorului la texturi</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Folosește placa grafică pentru citire și scriere când procesorul nu poate accesa direct textura.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p21">Căutarea Spotlight</a></strong><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Permite absența unei valori Objective-C din versiunea Intel și evită repornirile repetate ale serviciului.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p22">Sincronizarea memoriei grafice</a></strong><br/><sub>HAO · K1 și intrare Metal</sub><br/><br/>Menține aceleași date în memoria procesorului și în cea a plăcii grafice dedicate.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p23">Accelerarea NVIDIA în aplicațiile traduse</a></strong><br/><sub>HAO · identitate și K1</sub><br/><br/>Permite proceselor care rulează prin HAO să folosească Metal pe GT 650M.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p24">Adaptarea funcțiilor Metal</a></strong><br/><sub>HAO · conversie Metal</sub><br/><br/>Transformă operațiile Metal recente în operații pe care le înțeleg driverele vechi.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · Aplicații Xcode disponibile numai pentru ARM → Texturi comprimate ASTC</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p25">Aplicații Xcode disponibile numai pentru ARM</a></strong><br/><sub>Data · aplicații Xcode</sub><br/><br/>Adaugă o componentă de lansare Intel pentru ca Finder să poată deschide aplicațiile vizate.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p26">Montarea FAT32 și exFAT</a></strong><br/><sub>Data · configurare de montare</sub><br/><br/>Selectează driverul de sistem compatibil pentru stickuri și partiții FAT și exFAT.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p27">Volume NTFS și BOOTCAMP</a></strong><br/><sub>Data · serviciul NTFS și ntfs-3g</sub><br/><br/>Folosește ntfs-3g și păstrează accesul doar pentru citire când Windows a lăsat date în cache.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p28">Metal în programele Intel native</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Expune funcțiile prin care Safari și alte aplicații Intel detectează plăcile grafice.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p29">NVIDIA în procesele native</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite Safari și serviciilor de autentificare să folosească GT 650M direct.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p30">Jurnalul importurilor opționale</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Elimină mesajele repetitive despre simboluri care pot lipsi prin proiectare.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p31">Șiruri și vectori C++</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Convertește șirurile și vectorii când aplicațiile ARM apelează biblioteci Intel.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p32">Identitatea tipurilor C++</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite excepțiilor și conversiilor dinamice să recunoască același tip în biblioteci diferite.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p33">Structuri Swift la pornire</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corectează inițializarea tipurilor Swift pentru a evita blocarea aplicației.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p34">Previzualizarea modelelor 3D</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Ține componentele OpenUSD în același mediu HAO. Unele fișiere USDZ rămân incompatibile.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p35">Citirea claselor Objective-C</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Folosește masca de adrese stabilită de mediul de execuție pentru datele claselor.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p36">Notificări la încărcarea bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Anunță o singură dată încărcarea fiecărei biblioteci ARM urmărite prin dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p37">Ordinea claselor Objective-C</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Pregătește clasele dintr-un grup de biblioteci în ordinea așteptată de macOS.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p38">Variabile proprii fiecărui fir</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Inițializează pentru fiecare fir de execuție datele locale ale bibliotecilor ARM.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p39">Încărcarea dinamică a bibliotecilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Așază bibliotecile cerute de codul ARM în poziția așteptată de dyld.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p40">Căutarea simbolurilor</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Extinde căutarea în bibliotecile de care depinde aplicația, în ordinea folosită de dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p41">Citirea instrucțiunilor ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Recunoaște instrucțiunile de autentificare a pointerilor la procesarea selectorilor din cache.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p42">Selectori Objective-C între ARM și Intel</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Traduce numai argumentele de tip selector. Astfel, logd_reporter își păstrează valorile numerice.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p43">Metode Objective-C fără tipuri declarate</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preia tipurile metodei existente atunci când o aplicație adaugă o metodă fără descriere.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p44">Compilatorul Metal</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Permite aplicației să primească o eroare de compilare și să continue să ruleze.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p45">Serviciile de sistem ale adaptorului</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Folosește firele și datele inițializate de procesul care a încărcat adaptorul grafic.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p46">Mesajele adaptorului Metal</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Trimite diagnosticul în jurnal și lasă liberă ieșirea programelor din Terminal.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p47">Vizualizări de textură</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează varianta cu cinci argumente pentru plăcile grafice mai vechi.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p48">Texturi comprimate ASTC</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Decomprimă texturile ASTC pentru plăcile care nu acceptă formatul direct.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Meniurile Finder → Compatibilitatea Wi-Fi</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p49">Meniurile Finder</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Închide un meniu rămas fără fereastră, astfel încât Finder să poată primi din nou comenzi.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p50">Coordonate grafice pe NVIDIA</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Adaptează programele grafice care folosesc coordonate de 16 biți pentru GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p51">Argumente transmise prin stivă</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Transferă între ARM și Intel argumentele care nu încap în registrele procesorului.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p52">Stiva firului principal</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Păstrează stiva pentru programele care continuă după funcția principală, precum log stream.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p53">Servicii din sesiunea utilizatorului</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Permite proceselor de sistem să găsească serviciile AirDrop și Rapport ale utilizatorului conectat.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p54">Actori distribuiți în Swift</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Expune funcțiile Swift folosite la asocierea dispozitivelor și la transferurile AirDrop.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p55">Negocierea video în FaceTime</a></strong><br/><sub>Cryptex S5 · AVConference în cache-ul dyld</sub><br/><br/>Permite continuarea apelului când unul dintre fluxurile video propuse nu poate fi decodat.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p56">Efecte vizuale în Vremea</a></strong><br/><sub>Cryptex · adaptor Metal în cache-ul dyld</sub><br/><br/>Adaptează efectele care folosesc amplificarea grafică pentru Intel HD 4000 și GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p57">Verificarea codului pregătit în avans</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Verifică blocul de cod AOT la prima execuție, evitând verificarea lui la fiecare copiere.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p58">Memoria pentru codul tradus</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Limitează memoria rezervată codului tradus în procesele cu un buget redus.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p59">Gestionarea excepțiilor protejate</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Adaptează transmiterea excepțiilor către mecanismele native de tratare a erorilor.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p60">Indexul codului precompilat</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Salvează indexul în fișierul AOT pentru a evita reconstruirea lui la pornire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p61">Memoria folosită de OpenUSD</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Eliberează tabelele temporare după ce biblioteca 3D a terminat de lucrat cu ele.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p62">Cache separat pentru fiecare program</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Cele două copii VoiceOver Utility primesc fișiere AOT distincte, chiar dacă au același identificator.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p63">Încărcarea cache-ului AOT</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Folosește costul real de memorie pentru a decide dacă un cache poate fi încărcat.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p64">Deblocarea cu Apple Watch</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Adaptează comunicarea cu AppleKeyStore pentru deblocarea Mac-ului de la ceas.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p65">Numele și calea aplicației</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Permite aplicațiilor lansate prin HAO să își identifice propriul nume și dosar în CoreFoundation.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p66">Scrierea paginilor de cod</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Completează și verifică pagina înainte de execuție pentru a evita căderile serviciului Găsire.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p67">Tabelele cache-ului ARM</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reduce memoria ocupată de tabelele bibliotecilor ARM în fiecare proces tradus.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.ro.md#p68">Arhive Metal în modulul grafic</a></strong><br/><sub>HAO · modul grafic K1</sub><br/><br/>Permite modulului K1 să semnaleze o arhivă incompatibilă fără să oprească procesul care o deschide.</td>
</tr>
<tr>
<td colspan="2" valign="top"><strong><a href="PATCHES.ro.md#p69">Compatibilitatea Wi-Fi</a></strong><br/><sub>Cryptex S5 · cache dyld</sub><br/><br/>Tratează o funcție absentă pe Intel pentru ca serviciul de rețea și configurările Wi-Fi să funcționeze.</td>
</tr>
</table>

</details>

<a name="mbp-next"></a>

**Pasul următor** · După finalizarea instalatorului, vom testa actualizarea la următoarea versiune de macOS.
