# Installer R4.1-D / R3 — scoped virtual qualification

[Română](STATUS.ro.md) · [Public R4.1 source and build](../r4.1-source/BUILD.md) · [Evidence and gaps](EVIDENCE.json)

**SOURCE PASS DELIMITED · VM PASS DELIMITED · AUTONOMOUS USB NOT EXECUTED · PHYSICAL NOT EXECUTED.**

The Chief Architect's authorized summary records scoped PASS for `build-image` on Git branch `gg-installer-vm-qual` with build profile `vm-qual-26B131`. All 144,798 of 144,798 blocks and 18 firmlinks matched the receipt. The observed sequence was host build-image → virtual disk write → finalization in Recovery → Setup Assistant → desktop → restart → Recovery → login. This covers the reported virtual path. ISS-027 and ISS-042 remain open.

The public R4.1 source checkpoint has its own source audit and reconstruction contract. The retained bundle, all 36 patch digests and their ordered application were verified locally. The result matches the bundle tip tree. Public reproduction still needs the authorized source series, producers, inputs and tests. The qualified executable still needs a digest link to a replayable build of that tree. The private release and original D handover remain at the authorized source. Autonomous USB and physical installation remain outside the qualified scope. Physical qualification was not authorized.

The [four public R4.1 commits](../r4.1-source/INTAKE.json) match the first four entries in the 36-commit D series. Applying the public patch in memory reproduced the R4.1 tree `95f91269…` across 37 changed paths. The other 32 commits lie outside that patch. Reproducing the D tree `1557f13a…` and linking its build to the VM executable require additional authorized material.
