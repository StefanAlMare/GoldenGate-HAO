# MacBookPro9,1 S10 technical status

[Română](STATUS.ro.md) · [Build, verification and use](BUILD.md) · [Evidence matrix](CLAIM-EVIDENCE.json) · [Installed manifest](INSTALLED-MANIFEST.json) · [Recipe registry](REGISTRY.json) · [Hardware profile](HARDWARE-PROFILE.json)

The original 11 December post-boot receipt records **68 PASS / 0 FAIL / 0 NOT_VERIFIED** on **S10 84C69357**, Golden 27.2.1 / 26B131, with **K1n `a9e66d03`**, **L6 `1758a308`** and **r5i `68cacc08`**. This acceptance covers the recorded MacBookPro9,1 and test window.

| Issue or function | S10 finding | Remaining work |
| --- | --- | --- |
| AIR-I16 · GG-ISS-069 | GT 650M: 41 processes armed, 6 functions legalized, 0 refusals. The archived K1n build includes the isolated two-GPU checks. | Independent identical binary rebuild awaits S9 sources and the toolchain. |
| Finder menus · GG-ISS-070 | One MenuGuard intervention and zero menu-action failures in the original S10 observation window. | Broader regression qualification follows the scoped pass. |
| AirDrop transfers | Both directions passed with matching SHA-256 at the receiver. | Duplicate discovery is tracked separately below. |
| AirDrop duplicate · GG-ISS-068 | Same account confirmed; `rapportd` reported one entry. Everyone showed **2 entries / 5 pairable events**. Contacts Only showed **1 / 0** after a `sharingd` restart. | The restarts differed and no last count was taken after restoring Everyone. Run matched A/B/A with the same restart and interval. The duplication mechanism remains unresolved. |
| Find My · GG-ISS-053 | 29 `findmylocateagent` terminations after AOT. | Open. |
| `modelmanagerd` | On the test system the daemon was persistently disabled, followed by 0 memory terminations in the observation window. | Operational workaround. A systemic cause and repair remain unvalidated. |
| `log stream` · GG-ISS-071 | S11/L8 is uninstalled. The isolated test produced 484 lines in 12 seconds. The original L8 verdict is **FAIL** (48 PASS / 1 FAIL / 5 INFO). | The sender attributed the failure to its warning filter. Revision r2 awaits a rerun. |
| Recovery | S10 has a recorded rollback plan to S9 `C717523B`. | Physical rollback is unverified. Read back the daemon's state on Data separately after restoration. |

The S10 registry entries count **73 issues, 72 recipes and 54 counted recipes**, with FAT-KEXT-MOUNT and NTFS-DA-GUARD listed separately. The public projection corrects the stale source header and preserves the source identity.

S10 supplies its own original post-boot evidence. The separate original S9 package remains pending. R-DINAMIC-1 and Core 2 PATCH-031 are cross-references awaiting their separate Core 2 evidence. The MBP handover supplies no separate authority or qualification for Core 2, EFI or Kernel Collections.

[Download K1n](artifacts/libGGKeplerFramebuffer-K1n.dylib) · [SHA-256 and provenance](artifacts/INDEX.json) · [Prior S9 evidence](../s9-source/STATUS.md) · [Core 2](../../core2/README.md)
