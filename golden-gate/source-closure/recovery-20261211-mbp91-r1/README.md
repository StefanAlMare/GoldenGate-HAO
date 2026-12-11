# MBP9,1 — source intake R1 (11 December 2026)

[Română](README.ro.md) · [Verified inventory](INTAKE.json) · [Central source closure](../SOURCE-CLOSURE.json)

**Archive:** `GG-MBP91-GITHUB-SURSE-R1.zip`, SHA-256 `d1af5bad0e5da831dbd96b60c310587a5c4d3ab47bb278eb57a976e4033e2fc5`. 122/122 checksum entries and all 120 material manifest rows verified. The three remaining archive files are the received README, manifest and checksum list. All 120 material rows have an explicit disposition: 100 public representations (existing exact blobs, new source/metadata, source deltas and verified redaction equivalents), 20 raw disk logs retained privately. The original source-closure inventory is not redistributed.

| Category | Reconciled material and limit |
|---|---|
| SRC-01 | All 68 historical framebuffer contents already exist by exact Git blob; [step10 metadata](SRC-01-lowerer-candidati/step10-build.json) identifies 898cab41, not installed 50d01dad. |
| SRC-03 | [Extracted launchd template](SRC-03-ntfs/com.goldengate.ntfsd.plist) and [compile contract](SRC-03-ntfs/compilare-gg-ntfsd.sh.txt); source already published. Live installed plist/port version remain distinct. |
| SRC-04 | Historical Swift Build and Build C evidence already represented, path redactions reconciled; Build C historical volume-group identity masked more strictly in current tree. Exact current installed 78bee270 lineage, full source/build inputs and missing Build C receipts remain open. |
| SRC-05 | [Login ABI R4 wrapper](SRC-05-cryptex-abi/GoldenGate-E-Login-ABI-R4.command.txt); nine embedded source extracts verified, four new files published and five reused. [R7R6 journal audit](SRC-05-cryptex-abi/R7R6-JOURNAL-AUDIT.json): 20/28 raw logs received, 28 recorded rc=0, upstream provenance gate rc=1, boot_ready=false. |
| SRC-07 | [RT4 through RT4.4 historical source replay](installer-rt4/REPLAY.json): one base + four deltas, all five output identities checked. Snapshot variants excluded by sender due to embedded personal data. Not universal installer or update admission. |
| SRC-08 | Historical WeatherKit source already public; received copy differs only by masked binary runtime UUID. Not an original unit generator. |

## Build/link contract recovered — Login ABI R4

The historical wrapper's `build_route` writes nine project-owned source literals, verifies the converter/profile, creates the WindowServer profile from the discovered local binary UUID, and uses xcrun clang/SDK with `-arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror`. The [stub source](SRC-05-cryptex-abi/Login-ABI-R4-surse/skylight_stub.c) is exactly `void SLXServer(void){}`. Build a link-only dylib with the original SkyLight install name, sign ad hoc and use it only as a linker input. Never deploy the stub. The wrapper links the ABI converter with `-lobjc`; the ingress with `gate4.c`, `trampoline.s`, the link-only stub, ABI converter, `-Wl,-not_for_dyld_shared_cache`, Metal and Foundation. The later cache/scheduler ingress source and build script already exist; see the inventory crosswalk. The common full input contract and original receipts are not thereby proven.

## Recover the historical RT4 source text

```sh
python3 golden-gate/source-closure/recovery-20261211-mbp91-r1/installer-rt4/replay_rt4.py "$HOME/GG-RT4-source-replay"
```

This reconstructs text files only; checks each digest and keeps the base shared once. The historical source contains build-specific placeholders and guards, not future hardware eligibility conditions. Do not execute it against a real system. No new macOS compilation or physical test was performed.

**Superseding intake:** [Expanded R1 review](../recovery-20261211-mbp91-r1-delta/README.md) identifies 78bee270 as a service binary digest prefix and verifies the five historical lowerer source files. The earlier recovery list is historical.
