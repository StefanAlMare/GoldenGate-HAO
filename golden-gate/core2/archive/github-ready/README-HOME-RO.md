## O nouă etapă hardware — Intel Core 2 Quad (9 decembrie 2026)

**Golden Gate a ajuns la desktop, pe hardware real, pe ASUS P5Q cu Intel Core 2 Quad Q9300 și NVIDIA GeForce GTX 780 Ti.** Q9300 nu dispune nativ de AVX, SSE4.2 și POPCNT. Profilul Penryn extinde motorul comun HAO, fără o arhitectură separată de runtime.

| Platformă fizică | CPU și grafică | Etapă verificată |
|---|---|---|
| MacBookPro9,1 | Ivy Bridge / Intel HD 4000 + GeForce GT 650M | Referința fizică existentă, Build E R4 |
| ASUS P5Q | Core 2 Quad Q9300 / GTX 780 Ti | Pornire fizică, desktop, login, accelerare grafică și USB 2 recuperat, raportate la 9 decembrie 2026 |

**Dovezi de dezvoltare Core 2:** 58/58 verificări ale runtime-ului pe Q9300 fizic, sub Tahoe, în interpreter, JIT și AOT specific Penryn. Golden E0 utilizează **26B131 / Darwin 27.2.0**, donor Tahoe **25G342** și runtime-ul Golden Penryn local calificat **9518510**. Calificarea runtime-ului și bootul întregului sistem sunt etape distincte.

**Stare:** experimental, pornit fizic; nu este un installer calificat pentru uz general. Wi-Fi, JIT-ul nativ JavaScriptCore, Terminal, Safari Configurări, sistemele de fișiere externe, compatibilitatea aplicațiilor, execuția toolchain-ului și performanța rămân în dezvoltare.

[Profil hardware, cronologie, dovezi și implementare Core 2](golden-gate/core2/README.ro.md) · [English](golden-gate/core2/README.md)

**Credit:** lythka — HAO original; StefanAlMare — proprietar și validare fizică; ChatGPT — arhitectură și coordonare; Claude — implementarea profilului Core 2 și integrarea. OpenCore/OCLP și contribuțiile terților păstrează creditarea și licențele proprii.
