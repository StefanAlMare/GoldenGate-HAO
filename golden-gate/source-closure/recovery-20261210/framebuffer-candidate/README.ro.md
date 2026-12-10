# Recuperare surse istorice framebuffer

[English](README.md) · [Manifest arhivă](ARCHIVE-MANIFEST.json) · [Corespondență surse](SOURCE-CROSSWALK.json)

Toate cele 68 de fișiere distincte din cele trei exemplare identice ale arhivei cu 204 membri sunt reprezentate prin obiecte Git concordante la commitul 54c4577ef6fcfe66f092d67a77e73e6c87f212e7. Corespondența indică exact căile deja existente, astfel încât cele 63 de conținuturi publicate anterior nu trebuie copiate din nou. Cele cinci diferențe recuperate sunt conservate în acest director. Arhiva este candidat istoric; nu dovedește ce intrări de compilare au produs lowererul instalat `50d01dad…`. Nu înlocui biblioteca instalată pe această bază.

Pentru refacerea arborelui istoric, obține repository-ul la commitul de referință sau un descendent care păstrează obiectele și citește pentru fiecare rând obiectul indicat cu `git cat-file blob <git_blob>`, în calea archive_path dintr-un workspace nou și gol. Verifică dimensiunea și SHA-256 din manifest înaintea folosirii [documentației de construire recuperate](patches/golden-gate-metal-framebuffer/build/README.md). Folosește dependențe obținute local și autorizate. Procedura reface numai sursele arhivate; comanda exactă inițială, contractul SDK/linking și reproducerea binarului lowerer rămân necalificate. Nu se adaugă payload Apple sau EFI.
