# Source and publication status

Source transfer R3 contains the local HAO Penryn patch series, test source and templates, WindowServer scheduler reference/modified source, installer and diagnostic recipes and build-scoped EFI fragments. The upstream base is `lythka/hao-runtime@e0422273b6c78d35b065c903c2342cb3205b5286`; final local commit is `951851083a0c52d66b7d6a276ff25f599c45caaa`. Local commits are provenance, not publicly resolvable URLs until actually published.

Source review must retain upstream MIT notices and confirm rights for the project additions and other dependencies. P1/P2/P3/P5 diffs are development checkpoints that may overlap; inspect their base/indexes and reconstruct the intended chain before claiming a complete reproducible source release. Do not apply every cumulative diff blindly.

The R3 transfer lacks source clones, actual tested binaries, proprietary Apple components, disk image, EFI kexts, and private live diagnostics. The exact rebuild is not independently demonstrated. The inherited lowerer and other MBP9,1 source gaps remain to be reconciled. The installed WindowServer carrier uses a `dss_shim` with a load command; distinguish HAO code from the native carrier and audit the GG-ARCH-2.3 exception/provenance before claiming original macOS untouched. Boot arguments were owner-selected; do not describe the security policy as stock or recovery as fully qualified.

Only publish original project-owned source or legally redistributable upstream/third-party material. Do not redistribute Apple binaries, disk images, full EFI configurations, machine identities or private logs. Source-review files with privacy substitutions are historical review copies, not the exact executed artifacts. No automatic activation or general deployment is authorized.
