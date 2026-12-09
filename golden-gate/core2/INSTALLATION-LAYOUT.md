# Partition-scoped Golden Gate installation — Core 2

[Română](INSTALLATION-LAYOUT.ro.md) · [Dossier](README.md) · [Visual evidence](evidence/README.md)

**One drive. One OpenCore. Multiple operating systems.** Golden Gate was installed on the dedicated former Backup partition, creating its own APFS container alongside the existing macOS Tahoe installation on the same physical drive — not by erasing or restoring the whole drive. The existing partitions were reported preserved by the installation checks. The owner confirms that both macOS installations boot through the same OpenCore. This is a physical partition-scoped milestone; installing a separate System/Data group inside an already shared APFS container is still a distinct installer objective.

## Evidence scope

- The R3 handover records installation at 03:28 only on the former Backup partition and checks that other partitions were unchanged. Discover the actual destination dynamically; do not reuse historical disk identifiers.
- The owner subsequently explicitly confirms that Golden Gate and the other macOS installations on this disk use the same OpenCore boot environment.
- The 18:52:59 screenshot shows Golden Gate running and the OpenCore version reported by utilities. It does not show the GPT/APFS map or the picker.
- We do not claim independent boot tests of every other system, full rollback, or support for a new group within the same existing APFS container.

[Original R3 handover](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Historical installation script — review only](archive/source-review/R3/C2-06/E0/kit/GG-C2-06-E0-INSTALL.sh) · [Reconciled profile](PROFILE.json) · [Screenshot provenance](evidence/SCREENSHOT-20261209-185259.json).
