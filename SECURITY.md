# Golden Gate security policy

## Responsibility and private reporting

Golden Gate handles reports about its own patches, integration, installation and recovery procedures, and the way this repository verifies or distributes dependencies. For those reports, use an existing private channel with the [Golden Gate maintainer](https://github.com/StefanAlMare). GitHub private vulnerability reporting is currently disabled for this repository. If you have no private contact, open an issue asking only for the preferred security contact and keep the vulnerability details private. [GitHub reporting guidance](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-privately).

The upstream HAO maintainers handle defects in the original HAO code. Use [HAO's upstream security policy](https://github.com/lythka/hao/security/policy) and its [private reporting form](https://github.com/lythka/hao/security/advisories/new). Golden Gate remains responsible for investigating whether its own integration changes the impact. For defects specific to macOS, report to [Apple](https://security.apple.com). For OpenCore, OpenCore Legacy Patcher or their bundled components, use the relevant component maintainer's security channel.

Include the exact Golden Gate commit or upstream version, hardware model, operating system build, affected component and whether Golden Gate-specific changes are needed to reproduce the issue. Share any sensitive logs or reproducer only through the private reporting channel.
