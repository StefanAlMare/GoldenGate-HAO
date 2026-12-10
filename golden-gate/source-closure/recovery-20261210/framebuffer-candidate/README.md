# Historical framebuffer source recovery

[Română](README.ro.md) · [Archive manifest](ARCHIVE-MANIFEST.json) · [Source crosswalk](SOURCE-CROSSWALK.json)

All 68 distinct files from the three byte-identical copies in the 204-member archive are represented by matching Git blobs at commit 54c4577ef6fcfe66f092d67a77e73e6c87f212e7. The crosswalk gives the exact existing repository paths so the 63 already published contents need not be copied again. Five recovered differences are preserved in this directory. The archive is a historical candidate; it does not prove which compiler inputs produced installed lowerer `50d01dad…`. Do not replace the installed library on this basis.

To reconstruct the historical source tree, obtain the repository at the reference commit or a descendant retaining the objects, and for each row in the crosswalk read the indicated blob via `git cat-file blob <git_blob>` into its archive_path under a new empty workspace. Verify bytes and SHA-256 against the manifest before using the recovered [build documentation](patches/golden-gate-metal-framebuffer/build/README.md). Use locally obtained, authorized dependencies. The procedure reconstructs the archived source set only; the precise original lowerer build command, SDK/link contract and binary reproduction remain unqualified. No Apple payload or EFI is added here.
