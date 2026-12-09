# libhao/ramura-usdz/ — reparațiile USDZ (ISS-032), doar în probe

Contextul complet și rezultatele probelor r1–r7 sunt în `docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md` §5.

- **08 CXXSTR-VEC:** rolul „V” al punții std::string, pentru `std::vector<std::string>` prin referință const sau prin valoare.
- **09 CXX-TYPEINFO:** la legarea oricărei imagini oaspete, type_info-urile arm64 cu bitul 63 primesc pointerul unic al procesului.
- **10 USD-GUEST r4:** OpenUSD și cadrele care îl aduc rulează ca oaspete pentru codul oaspete, cu o singură copie. O pază raportează copiile native încărcate după decizie. Riscul e descris în handover §5.3.
- **11 SWIFT-LAYOUT-STATE:** așezarea structurilor Swift cere metadatele doar la starea de așezare, ca la codul generat de compilator.
- **12 OBJC-DATA-MASK:** citirea datelor clasei ObjC cu FAST_DATA_MASK 0x00007ffffffffff8, în toate cele 8 citiri.
- **13 DYLD-IMAGE-NOTIFY:** apelurile `_dyld_register_func_for_add_image` și înrudite primesc și imaginile oaspete.
- **14 OBJC-BATCH-PREPARE:** pregătirea claselor pe tot lotul, înainte de orice realizare, ca `map_images`.

## Fișiere
| Fișier | Mărime (B) | sha256 (12) |
|---|---|---|
| `08-CXXSTR-VEC-r1.patch` | 6849 | 14ca3a53b111 |
| `09-CXX-TYPEINFO-r1.patch` | 13514 | d5cf2fddaa60 |
| `10-USD-GUEST-r4.patch` | 31732 | 1e4488cd78ba |
| `11-SWIFT-LAYOUT-STATE-r1.patch` | 7153 | 56a6c23677ed |
| `12-OBJC-DATA-MASK-r1.patch` | 6316 | cedcc8363844 |
| `13-DYLD-IMAGE-NOTIFY-r1.patch` | 9431 | 4a4519664afc |
| `14-OBJC-BATCH-PREPARE-r1.patch` | 8070 | 063f1b6f20ec |
