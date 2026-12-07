# R3 source availability and provenance

[Română](README.ro.md) · [JSON inventory](SOURCE-INVENTORY.json) · [Checkpoint](../CHECKPOINT-20261207-R3.md)

**Partial publication; NOT an installable package.** Upstream base: [e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286). The R3 handover identifies the 16 active local interventions, but the complete original patch series and module sources could not be recovered from accessible storage. Do not invent artifacts or promote an incomplete set.

Available: [03-AGGSPI-ORDER-r1.reference.patch](03-AGGSPI-ORDER-r1.reference.patch), a one-line delta reconstructed from the exact row documented in the handover and the inspected public upstream source. This is not the original series file and was not independently compiled or tested in this publication. The intent is ABI argument ordering, not changing authorization. Preserve the repository's upstream MIT notice. Do not deploy without contract qualification and native/negative tests.

| Recipe | Revision | Artifact | Reported digest prefix | Series / lineage | Availability |
|---|---|---|---|---|---|
| GG-CORE-XCRUN-MAIN | r1 | libhao.dylib | d8a7b8c5 | 01 (with DYLD-IMAGE-VERSIONS) | source export pending |
| GG-CORE-DYLD-IMAGE-VERSIONS | r2 | libhao.dylib | d8a7b8c5 | 01 (with XCRUN-MAIN) | source export pending |
| GG-CORE-ROUTED-DYLD | r2 | libhao.dylib + retained identity | d8a7b8c5 / 0c8c395f | 02 MODA R1+R2 | source and policy review pending |
| GG-CORE-AGGSPI-ORDER | r1 | libhao.dylib | d8a7b8c5 | 03 | reference delta available; original export pending |
| GG-CORE-UNRESOLVED-DATA | r1 | libhao.dylib | d8a7b8c5 | 04 | source export pending |
| GG-CORE-SPAWN-ARMPREF | r1 | libhao.dylib | d8a7b8c5 | 05 | source and policy review pending |
| GG-CORE-IF-SWIFTUI-CC | r1 | 7 interface units + swift.thunks | 9 total if files including WeatherKit | B retained | generator and artifact export pending |
| GG-CORE-IF-WEATHERKIT-STACKPACK | r1 | WeatherKit interface unit | c1d7ccf9 | C retained | generator and artifact export pending |
| GG-I01-HAO-DEFINITIONS | r3 | 26B131-3.haodefs (Data) | 9560842e | includes merged CPS | generator and artifact export pending |
| GG-LEGACY-METAL-ARCHIVE-GUARD | r3 | libhao_identity.dylib | 0c8c395f | retained | source export pending |
| GG-METAL-ABI-INGRESS | scheduler/ingress | libGGMetalABIIngress.dylib | 97dc51c765677741 | with WSG | source export pending |
| GG-WS-CA-DISPLAY-GUARD | r2 | libGGMetalABIIngress.dylib | 97dc51c765677741 | WSG r2 | source export pending |
| GG-KEPLER-ACTIVATION | r1 | libhao_identity.dylib | 0c8c395f | retained | source export pending |
| GG-GFX-FB-LOWERER | r1 | libmetal-framebuffer.dylib | 50d01dad | retained | exact source provenance pending |
| GG-LEGACY-METAL-WEATHER | r2 | libGGKeplerFramebuffer.dylib | c3d4a1cd | K1e, includes framebuffer K1c lineage | source export pending |
| GG-TOOLCHAIN-DATA | r1 | Xcode launcher/managed toolchain (Data) | not independently verified | auxiliary adaptation | source and redistribution review pending |

## Required export for complete publication

Recover the original R3-sursa/SERIES and its five exact patches; K1e, WSG r2, ingress, identity and lowerer sources; interface/definition generators; source fixtures, build instructions, licenses, sanitized receipts and rollback contracts. Verify exactness and rights before admission. Do not include Apple components, disk images, private data, EFI or secrets. U/X97/G5 are uninstalled candidates. Prefixes are historical evidence, not eligibility gates.
