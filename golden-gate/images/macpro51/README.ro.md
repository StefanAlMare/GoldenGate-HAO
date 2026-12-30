# Mac Pro 5,1 · 5 capturi de ecran

[Prima pagină](../../../README.ro.md#mp51) · [Mac Pro 5,1](../../mac-pro-5-1-w5100/README.ro.md) · [Instalare de pe USB](../../mac-pro-5-1-w5100/INSTALL.ro.md) · [English](README.md)

**30 decembrie 2026 · macOS Golden Gate 27.3 (26C62)**

Acesta este primul Mac original și al doilea calculator pe care am instalat Golden Gate de pe stickul USB al proiectului. Instalarea a necesitat câțiva pași manuali în Recovery. Capturile arată sistemul după instalare.

Selectați o imagine pentru a vedea PNG-ul la dimensiunea originală. Am mascat datele personale. Am păstrat pixelii vizibili fără redimensionare.

## 01 · Mac Pro · Golden Gate 27.3

În Configurări sistem se văd cele două procesoare Xeon cu câte șase nuclee, 16 GB DDR3 la 1333 MHz și placa video cu 4 GB de memorie. Sistemul rulează pe SSD-ul intern Apple de 121 GB.

[![Mac Pro · Golden Gate 27.3](01-MacPro51-Golden-Gate.png)](01-MacPro51-Golden-Gate.png)

## 02 · Două procesoare Xeon fără AVX

Terminalul identifică modelul `MacPro5,1`, buildul `26C62` și cele două procesoare Intel Xeon E5645 la 2,40 GHz. În total sunt 12 nuclee fizice și 24 de fire de execuție. Lista de instrucțiuni raportată de sistem nu include AVX.

[![Două procesoare Xeon fără AVX](02-MacPro51-Xeon.png)](02-MacPro51-Xeon.png)

## 03 · FirePro W5100 · Metal

Informații sistem indică suport Metal, 4 GB de memorie video și un afișaj la 1920 × 1080 și 144 Hz. Pentru această placă, OpenCore prezintă identificatorul `1002:665c`. Identificatorul fizic este `1002:6649`.

[![FirePro W5100 · Metal](03-MacPro51-FirePro-Metal.png)](03-MacPro51-FirePro-Metal.png)

## 04 · Vremea · 144 Hz

Harta vântului apare în aplicația Vremea. Alături, configurările monitorului arată 1080p la 144 Hz. [Reparația MP-3](../../mac-pro-5-1-w5100/REPAIRS.ro.md) explică modul de afișare a texturilor hărții.

[![Vremea · 144 Hz](04-MacPro51-Weather-144Hz.png)](04-MacPro51-Weather-144Hz.png)

## 05 · Xcode 27.2 · Proiect Swift

Xcode 27.2 (27B52) este selectat pentru instrumentele din linia de comandă. Proprietarul confirmă compilarea proiectului și semnalează o problemă separată la depanare. Captura este decupată deasupra consolei. [Rezultatul comenzii `swift test` după repornire](../../mac-pro-5-1-w5100/EVIDENCE.json) este documentat separat.

[![Xcode 27.2 · Proiect Swift](05-MacPro51-Xcode.png)](05-MacPro51-Xcode.png)
