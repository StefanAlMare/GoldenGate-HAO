# MBP9,1 S11 · build, verification and rollback

[S11 status](STATUS.md)

## Build L9

Start from [installed L6](../s8-source/artifacts/libhao-L6.dylib) and the [L6 build contract](../s10-source/BUILD.md). Apply [27 MAINSTACK-KEEP r1](../s10-source/candidate-s11/27-HAO-MAINSTACK-KEEP-r1.patch), then [28 XPC-USERSESSION r2](src/28-HAO-XPC-USERSESSION-r2.patch). The [ordered delta](DELTA-L9.md) records the source trees through L9. See the [build contract](build-contract/GG-L9-Construire.command) and [root probe](build-contract/GG-L9-XUS-Root.command) for historical inputs and thresholds. The published L9 artifact passed strict signature verification.

## Generation and integration

With original S10 scripts under `GG-S10/tranzactie/` and the Python generators in a subdirectory of `GG-S11/`, run only `mk11.py` and `mk_dupa11.py` in a temporary directory. For `mk_l9.py`, preserve the original layout and adapt the container path in the working copy. Exact build-contract replay requires the original L8 base with digest prefix `f0522bd9`. The public redacted base has a separate digest. The [intake and 4/4 replay record](INTAKE.json) preserves both identities.

The [transaction scripts](transactions) describe integration and post-boot verification. Adapt paths for the authorized environment and inspect preflight output before applying. This archive documents an executed installation with S11 acceptance still open.

## MBP9,1 Swift Build

The [17 historical invocations](swift-build-invocations) cover build, matrix, validation and SwiftPM diagnostics. The [previously published Cmd+B invocation](../r3-source/export/R3-active/07-toolchain-data/GG-BUILD-GUI-CmdB-E-R1.sh) remains a reference. Set `GG_MBP91_SSH_TARGET` to the authorized SSH destination in your environment. The original producer tree and inputs remain open. MBP9,1 digest `78bee270` identifies a separate binary from Core 2.

## Planned rollback

The chain is S11 `41290CA7` → S10 `84C69357` → S9 `C717523B` → S8 `77A5E856`. For S11→S10 in the authorized environment, use the `--revenire` route from the [installer script](transactions/GG-S11-Instalare.command) with the retained transaction. The engine uses locally generated approval after preflight. This procedure restores L6 `1758a308` into a new snapshot. Verify volumes, hashes, boot and Data state separately. **Physical rollback has not been executed.**
