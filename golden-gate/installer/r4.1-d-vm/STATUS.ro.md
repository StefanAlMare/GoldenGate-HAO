# Installer R4.1-D / R3 — calificare virtuală delimitată

[English](STATUS.md) · [Sursa publică R4.1 și compilarea](../r4.1-source/BUILD.ro.md) · [Dovezi și lacune](EVIDENCE.json)

**SOURCE PASS DELIMITAT · VM PASS DELIMITAT · USB AUTONOM NEEXECUTAT · CALIFICARE FIZICĂ NEEXECUTATĂ.**

Sinteza autorizată a proiectantului șef consemnează PASS delimitat pentru `build-image` pe ramura Git `gg-installer-vm-qual`, cu profilul de construcție `vm-qual-26B131`. Cele 144.798 din 144.798 de blocuri și 18 firmlinks au fost conforme cu bonul. Secvența verificată a fost build-image pe gazdă → scriere disc virtual → finalizare în Recovery → Setup Assistant → desktop → restart → Recovery → autentificare. Rezultatul acoperă traseul virtual raportat. ISS-027 și ISS-042 rămân deschise.

Checkpointul public R4.1 are audit și contract proprii de reconstrucție a sursei. Am verificat bundle-ul local, cele 36 de digesturi ale patch-urilor și aplicarea lor ordonată. Arborele rezultat corespunde vârfului din bundle. Pentru reproducerea publică rămân de autorizat seria eligibilă, producătorii, intrările și testele. Legătura prin digest dintre executabilul calificat și compilarea arborelui verificat rămâne deschisă. Release-ul privat și predarea D originală rămân la sursa autorizată. USB autonom și instalarea fizică rămân în afara domeniului calificat. Calificarea fizică nu a fost autorizată.

[Cele patru commituri publice R4.1](../r4.1-source/INTAKE.json) corespund primelor patru intrări din seria D de 36 de commituri. Aplicarea în memorie a patch-ului public a reprodus arborele R4.1 `95f91269…`, cu 37 de căi modificate. Celelalte 32 de commituri lipsesc din acel patch. Reproducerea arborelui D `1557f13a…` și stabilirea legăturii dintre compilare și executabilul folosit în VM cer materiale autorizate suplimentare.
