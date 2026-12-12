# MBP9,1 S11 · instalat, neacceptat

[English](STATUS.md) · [Compilare și revenire](BUILD.ro.md) · [Probe](CLAIM-EVIDENCE.json) · [Manifest](INSTALLED-MANIFEST.json)

S11 a pornit din snapshotul `41290CA7`, cu L9 `666f6f2a`, K1n `a9e66d03` și r5i `68cacc08`. Instalarea are bon PASS. S10 `84C69357` rămâne referința acceptată.

| Dovadă | Rezultat și limită |
| --- | --- |
| Calificare izolată L9 | Regresii 56/0/5 INFO. Proba root 27/0/20 INFO. |
| Bonul fizic original | **74 PASS / 5 FAIL / 0 NOT_VERIFIED**, verdict FAIL. |
| Corectura separată, 18:50 | Fișierul MacBook → iMac a ajuns sub alt nume. Verificarea numelui exact a dat un fals negativ. Celelalte patru eșecuri țin de GG-ISS-068. |
| GG-ISS-071 | PASS fizic delimitat. `log stream` a produs 5.671 de linii în 12 secunde și s-a oprit la expirarea temporizatorului. După restart, proba a produs 1.807 mesaje cu dată și zero rapoarte de cădere pentru log. Proba s-a încheiat la temporizator. |
| [Bonul separat după restart](RESTART-READBACK.json) | **19 PASS / 1 FAIL / 0 NOT_VERIFIED**, verdict FAIL. Ambele transferuri au avut SHA-256 concordant. Pentru GG-ISS-057, toate cele 452 de mesaje ale adaptorului s-au decodat, iar jurnalul general a avut 551 mesaje ilizibile din 269.970. |
| GG-ISS-068 | Deschis. Dublura a reapărut. `bluetoothd` rulează nativ, în afara libhao, iar interpunerea 28 r2 nu ajunge la el. |
| GG-ISS-053 | 8 terminări Find My după AOT și 39 de la pornire. Inventarul alocărilor rămâne deschis. |

[Registrul existent și fișele celor 73 de poziții](../s10-source/REGISTRY.json) consemnează 54 de patch-uri active contabilizate. 27 și 28 r2 sunt candidați instalați. Proveniența generatorului consemnează cinci candidați în versiunea de la 18:50.
