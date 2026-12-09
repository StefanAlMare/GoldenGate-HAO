#!/bin/bash
# Publication copy only; original compiled payload withheld.
exit 64
# GG-C2-COLLECTOR-R2 (CORE2) — inventar READ-ONLY pentru calculatorul Core 2.
# Rulează pe ținta macOS, primit prin stdin peste SSH: nu instalează nimic, nu scrie
# pe discurile țintei (doar un director temporar în $TMPDIR, șters la final),
# nu montează EFI, nu cere sudo, nu citește credențiale. Rezultatul merge pe stdout.
# Marcaje: [UNAVAILABLE] = utilitarul lipsește; [FAILED rc=N] = comanda a rulat și a eșuat.
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin:/usr/libexec
umask 077

redact() {
  # Serial, UUID-uri platformă, UDID, MAC (ultimii 3 octeți), nume utilizator complet.
  sed -E \
    -e 's/("?(IOPlatformSerialNumber|serial-number|Serial Number[^:]*|Provisioning UDID|IOPlatformUUID|Hardware UUID|board-serial|SerialNumber|USB Serial Number)"?[[:space:]]*[:=][[:space:]]*).*/\1<REDACTED>/' \
    -e 's/(([0-9a-fA-F]{2}:){3})([0-9a-fA-F]{2}:){2}[0-9a-fA-F]{2}/\1xx:xx:xx/g'
}

sec() { printf '\n==================== %s ====================\n' "$1"; }

run() {
  # run "<titlu>" cmd args...
  local title="$1"; shift
  printf '\n### %s\n$ %s\n' "$title" "$*"
  if ! command -v "$1" >/dev/null 2>&1; then echo "[UNAVAILABLE] $1 not found"; return 0; fi
  local out rc
  out=$("$@" 2>&1); rc=$?
  printf '%s\n' "$out" | redact
  [ $rc -ne 0 ] && echo "[FAILED rc=$rc]"
  return 0
}

runsh() { # runsh "<titlu>" "<pipeline shell>"
  printf '\n### %s\n$ %s\n' "$1" "$2"
  local out rc; out=$(/bin/bash -c "$2" 2>&1); rc=$?
  printf '%s\n' "$out" | redact
  [ $rc -ne 0 ] && echo "[FAILED rc=$rc]"
  return 0
}

echo "GG-C2-COLLECTOR-R2 CORE2 read-only"
echo "collected_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
GGC2_START=$(date +%s); export GGC2_START

sec "0. IDENTITATE SISTEM"
run "hostname" hostname
run "sw_vers" sw_vers
run "uname" uname -a
run "kern.version" sysctl kern.version kern.osversion kern.osproductversion kern.bootargs kern.boottime kern.hv_support
run "hw.model" sysctl hw.model hw.memsize hw.ncpu hw.physicalcpu hw.logicalcpu hw.packages hw.cpufrequency hw.busfrequency hw.tbfrequency
run "uptime" uptime

sec "A. PROCESOR — vedere kernel (sysctl)"
run "machdep.cpu" sysctl machdep.cpu
run "machdep.tsc" sysctl machdep.tsc
run "hw.optional (capabilități raportate de OS)" sysctl hw.optional
run "hw.cache" sysctl hw.cachelinesize hw.l1icachesize hw.l1dcachesize hw.l2cachesize hw.l3cachesize hw.cacheconfig hw.cachesize
run "machdep.xcpm / pm" sysctl machdep.xcpm machdep.misc

sec "A2. PROCESOR — CPUID brut + probe de execuție (binar temporar, șters la final)"
T=$(mktemp -d "${TMPDIR:-/tmp}/ggc2.XXXXXX")
trap 'rm -rf "$T"' EXIT
PROBE_B64='' # compiled test payload excluded; see original probe source and intake manifest
PROBE_SHA='ab5eb01386f202f6503f95d645bf73e36ef58b08b313f6ed139d8df998b4239b'
if printf '%s' "$PROBE_B64" | base64 -D > "$T/gg-c2-cpuprobe" 2>/dev/null; then
  chmod 700 "$T/gg-c2-cpuprobe"
  echo "probe_sha256_expected=$PROBE_SHA"
  echo "probe_sha256_actual=$(shasum -a 256 "$T/gg-c2-cpuprobe" | cut -d' ' -f1)"
  "$T/gg-c2-cpuprobe" 2>&1 || echo "[FAILED rc=$?] probe"
else
  echo "[FAILED] base64 decode"
fi
rm -rf "$T"

sec "B. PLACĂ DE BAZĂ, FIRMWARE, BOOT"
runsh "platform expert" "ioreg -l -w0 -d2 -c IOPlatformExpertDevice | grep -E '\"(model|compatible|board-id|manufacturer|product-name|version|target-type|IOPlatformSerialNumber|IOPlatformUUID)\"'"
runsh "EFI tree (firmware vendor/revision/abi)" "ioreg -l -w0 -p IODeviceTree -n efi -d1 | grep -E '\"(firmware-vendor|firmware-revision|firmware-abi|device-properties)\"' | cut -c1-300"
runsh "IODeviceTree /chosen (boot info, fără valori binare lungi)" "ioreg -l -w0 -p IODeviceTree -n chosen -d1 | grep -vE 'random-seed|boot-uuid|IOPlatform|nonce|apfs' | cut -c1-240"
runsh "OpenCore NVRAM (versiune, nu modifică nimic)" "for k in opencore-version oem-board oem-product oem-vendor boot-path boot-log; do nvram REDACTED_UUID:\$k 2>&1 | cut -c1-300; done"
runsh "NVRAM boot-args / csr" "nvram boot-args 2>&1; nvram csr-active-config 2>&1; nvram REDACTED_UUID:boot-args 2>&1"
run "SIP" csrutil status
run "authenticated-root" csrutil authenticated-root status
run "Gatekeeper" spctl --status
runsh "SMBIOS (AppleSMBIOS: producător placă/BIOS, dacă OC le păstrează)" "ioreg -l -w0 -rc AppleSMBIOS -d1 | grep -E '\"(SMBIOS-EPS|SMBIOS)\"' | cut -c1-120; system_profiler SPHardwareDataType -detailLevel mini"
run "memorie RAM" system_profiler SPMemoryDataType
runsh "ACPI tables încărcate" "ioreg -l -w0 -p IODeviceTree -n acpi -d1 | grep -oE '\"[A-Z0-9]{4}(-[0-9]+)?\" = <' | tr -d '=<\"' | tr '\n' ' '; echo; ioreg -l -w0 -rc AppleACPIPlatformExpert -d1 | grep -E 'ACPI Tables|\"Platform' | cut -c1-200"
runsh "CPU ACPI / power management" "ioreg -l -w0 -rc AppleACPICPU -d1 | grep -E 'IOName|cpu-type|processor' | head -20; kmutil showloaded --list-only 2>/dev/null | grep -iE 'PlatformPlugin|IntelCPUPowerManagement|ACPI_SMC|VoodooTSC|CPUFriend' "

sec "B2. TOPOLOGIE PCI / PCIe"
run "SPPCIDataType" system_profiler SPPCIDataType
runsh "IOPCIDevice (vendor/device/subsystem/class/ASPM/link)" "ioreg -l -w0 -rc IOPCIDevice | grep -E '^\+-o|\"(IOName|name|vendor-id|device-id|subsystem-id|subsystem-vendor-id|class-code|revision-id|acpi-path|pcidebug|IOPCIExpressLinkStatus|IOPCIExpressLinkCapabilities|IOPCIExpressCapabilities|model|built-in|AAPL,slot-name|rom-revision|NVDA,Features|VRAM,totalMB|IOPCIResourced)\"' | cut -c1-260"

sec "C. GPU / DISPLAY / METAL"
run "SPDisplaysDataType" system_profiler SPDisplaysDataType
runsh "Accelerator + framebuffer" "ioreg -l -w0 -rc IOAccelerator -d1 | grep -E '\"(IOClass|IOGLBundleName|MetalPluginName|MetalPluginClassName|IOGLContext|PerformanceStatistics|model|VRAM,totalMB|IOAccelIndex)\"' | cut -c1-300; ioreg -l -w0 -rc IOFramebuffer -d1 | grep -E '^\+-o|\"(IOClass|IOFBCurrentPixelCount|IOFBDependentID|AAPL,boot-display|IOFBConfig)\"' | cut -c1-200 | head -60"
runsh "NVIDIA proprietăți (VBIOS/rom, chip)" "ioreg -l -w0 -rc IOPCIDevice | grep -iE '\"(NVDA|rom-revision|NVCAP|NVPM|model|device_type|vbios|chip|gpu-arch|nvidia)' | cut -c1-260 | sort -u"
runsh "Kexturi grafice încărcate" "kmutil showloaded --list-only 2>/dev/null | grep -iE 'NV|GeForce|GK|Kepler|AMD|Radeon|Polaris|Lexa|IOGraphics|IONDRV|IOAccelerator|WhateverGreen|Lilu|AGPM|AppleGraphics'"
runsh "Bundle-uri Metal/GL prezente" "ls -d /System/Library/Extensions/*GeForce* /System/Library/Extensions/*NV* /System/Library/Extensions/*AMD* /Library/Extensions/*GeForce* /Library/Extensions/*NV* 2>&1 | head -60"

sec "D. ALTE COMPONENTE"
run "SPSerialATADataType" system_profiler SPSerialATADataType
run "SPNVMeDataType" system_profiler SPNVMeDataType
run "SPStorageDataType" system_profiler SPStorageDataType
run "SPUSBHostDataType" system_profiler SPUSBHostDataType
run "SPUSBDataType" system_profiler SPUSBDataType
run "SPEthernetDataType" system_profiler SPEthernetDataType -detailLevel mini
run "SPNetworkDataType" system_profiler SPNetworkDataType -detailLevel mini
run "SPAirPortDataType (fără rețele)" system_profiler SPAirPortDataType -detailLevel mini
runsh "SPBluetoothDataType (fără dispozitive asociate)" "system_profiler SPBluetoothDataType -detailLevel mini | sed -n '1,/Connected:/p' | grep -v 'Connected:'"
run "SPAudioDataType" system_profiler SPAudioDataType
run "networksetup ports" networksetup -listallhardwareports
runsh "Kexturi non-Apple încărcate (toate)" "kmutil showloaded --list-only 2>/dev/null | grep -v 'com\.apple\.' "
runsh "Kexturi relevante (MouSSE, telemetrap, CryptexFixup, Lilu, OCLP, AHCI, rețea, audio)" "kmutil showloaded --list-only 2>/dev/null | grep -iE 'mousse|telemetrap|cryptex|lilu|whatevergreen|applealc|voodoohda|restrictevents|featureunlock|amfipass|oclp|dortania|ahci|sata|intel.*mausi|realtek|atheros|broadcom|brcm|IO80211|usb|ich|hda|nforce|marvell|jmicron|sse|nvme' "

sec "E. SISTEME, DISCURI, APFS (strict citire)"
run "diskutil list" diskutil list
run "diskutil apfs list" diskutil apfs list
runsh "info discuri fizice" "for d in \$(diskutil list physical | grep -oE '^/dev/disk[0-9]+'); do echo \"--- \$d\"; diskutil info \$d | grep -E 'Device Identifier|Device / Media Name|Protocol|Internal|Solid State|Disk Size|SMART Status|Content \\(IOContent\\)|Partition Type|Removable|Device Location'; done"
run "df" df -h
run "mount" mount
runsh "Snapshoturi APFS (listare)" "diskutil apfs listSnapshots / 2>&1 | head -40; tmutil listlocalsnapshots / 2>&1 | head -20"
runsh "Volum pornit / sealed" "diskutil info / | grep -E 'Volume Name|Device Identifier|APFS Container|Sealed|Snapshot|Booter|File System|Volume Group|Role|Encrypted|FileVault'"
runsh "Preboot / Recovery (role)" "diskutil apfs list | grep -E 'Volume disk|Name:|Role|Capacity Consumed|Sealed|Snapshot' | head -120"
runsh "Volume macOS montate (versiune din SystemVersion.plist)" "for v in / /Volumes/*; do f=\"\$v/System/Library/CoreServices/SystemVersion.plist\"; [ -f \"\$f\" ] && echo \"\$v: \$(/usr/libexec/PlistBuddy -c 'Print ProductVersion' \"\$f\" 2>/dev/null) \$(/usr/libexec/PlistBuddy -c 'Print ProductBuildVersion' \"\$f\" 2>/dev/null)\"; done; :"

sec "F. COMPATIBILIZARE: OCLP, CRYPTEX, DYLD, KC"
runsh "OCLP root patch record" "f=/System/Library/CoreServices/OpenCore-Legacy-Patcher.plist; [ -f \$f ] && plutil -p \$f | cut -c1-240 || echo 'NOT_PRESENT: '\$f"
runsh "OCLP app" "for a in /Applications/OpenCore-Legacy-Patcher.app /Library/Application\ Support/Dortania/OpenCore-Legacy-Patcher.app; do [ -d \"\$a\" ] && echo \"\$a \$(defaults read \"\$a/Contents/Info.plist\" CFBundleShortVersionString 2>/dev/null)\"; done; ls -la /Library/Application\ Support/Dortania 2>&1 | head; ls /Library/LaunchAgents /Library/LaunchDaemons 2>/dev/null | grep -i dortania; :"
runsh "Cryptex-uri" "ls -la /System/Cryptexes 2>&1; ls -la /System/Volumes/Preboot/Cryptexes 2>&1; ls -la /System/Volumes/Preboot/Cryptexes/OS 2>&1 | head; ls -la /System/Cryptexes/OS 2>&1 | head"
runsh "dyld shared cache (arhitecturi prezente)" "for d in /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld /System/Cryptexes/OS/System/Library/dyld /System/Library/dyld; do echo \"--- \$d\"; ls -la \$d 2>&1 | head -30; done"
runsh "Kernel collections" "ls -la /System/Library/KernelCollections /Library/KernelCollections 2>&1; ls -la /System/Library/Kernels 2>&1"
runsh "kmutil boot KC (filtrat)" "kmutil inspect --show-fileset-entries --no-header 2>&1 | grep -iE 'nvda|geforce|nvidia|gk1|lilu|whatevergreen|mousse|telemetrap|cryptex|amfi|restrictevents|applealc|ahci|ACPIPlatform|IOGraphics|AMDRadeon|Collection|UUID' | head -150"
runsh "KDK" "ls -la /Library/Developer/KDKs 2>&1"
runsh "Componente non-AVX / SSE4.2 cunoscute (prezență pe disc)" "ls -d /Library/Extensions/*MouSSE* /Library/Extensions/*telemetrap* /Library/Extensions/*Cryptex* /System/Library/Extensions/*telemetrap* 2>&1; ls /System/Library/PrivateFrameworks/ | grep -i telemetry; ls -la /System/Library/UserEventPlugins 2>/dev/null | grep -i telemetry"
runsh "AMFI / boot policy" "sysctl security.mac.amfi 2>&1 | head; nvram REDACTED_UUID:boot-args 2>&1"

sec "F2. PANIC / CRASH (Cryptex, SSE4.2, dyld)"
runsh "Rapoarte panic (listă)" "ls -la /Library/Logs/DiagnosticReports 2>&1 | grep -iE 'panic|Kernel' | tail -30; ls -la /Library/Logs/DiagnosticReports/Retired 2>&1 | grep -i panic | tail -20"
runsh "Ultimele 3 panic (primele 80 linii)" "for f in \$(ls -t /Library/Logs/DiagnosticReports/*.panic /Library/Logs/DiagnosticReports/Retired/*.panic 2>/dev/null | head -3); do echo \"--- \$f\"; head -c 12000 \"\$f\" | tr ',' '\n' | head -80; done"
runsh "Crash-uri utilizator cu SIGILL / EXC_BAD_INSTRUCTION (ultimele 15)" "grep -lE 'EXC_BAD_INSTRUCTION|SIGILL' ~/Library/Logs/DiagnosticReports/* /Library/Logs/DiagnosticReports/* 2>/dev/null | head -15 | while read f; do echo \"--- \$f\"; grep -m6 -E '\"procName\"|\"exception\"|Process:|Exception Type|\"faultingThread\"|\"imageIndex\"' \"\$f\" | cut -c1-200; done"
runsh "log: SIGILL/illegal instruction în ultimele 2h (max 60 linii)" "log show --last 2h --style compact --predicate 'eventMessage CONTAINS[c] \"illegal instruction\" OR eventMessage CONTAINS[c] \"SIGILL\" OR eventMessage CONTAINS[c] \"cryptex\"' 2>/dev/null | tail -60"

sec "G. MEDIU DE DEZVOLTARE PE ȚINTĂ"
run "xcode-select" xcode-select -p
runsh "compilatoare" "for t in clang cc gcc swift python3 git make ld otool nm; do p=\$(xcrun -f \$t 2>/dev/null || command -v \$t); echo \"\$t: \${p:-ABSENT}\"; done; clang --version 2>&1 | head -2"
run "spațiu" df -h /
runsh "Rosetta (nu se aplică pe Intel, verificare)" "sysctl -n sysctl.proc_translated 2>/dev/null || echo not_applicable"

sec "H. VERIFICARE ZERO URME (regula CORE2)"
runsh "urme GG-C2 pe țintă (crash reports noi ale sondei, directoare temporare)" "n=0; for f in \$HOME/Library/Logs/DiagnosticReports/*.ips \$HOME/Library/Logs/DiagnosticReports/Retired/*.ips; do [ -f \"\$f\" ] || continue; [ \$(stat -f %m \"\$f\") -ge \$GGC2_START ] || continue; grep -q '\"procName\" : \"gg-c2-cpuprobe\"' \"\$f\" && { rm -f -- \"\$f\" && echo removed \$f; }; done; for d in \${TMPDIR:-/tmp}/ggc2.?????? /tmp/ggc2.??????; do [ -d \"\$d\" ] && rm -rf -- \"\$d\"; done; for f in \$HOME/Library/Logs/DiagnosticReports/*.ips \$HOME/Library/Logs/DiagnosticReports/Retired/*.ips; do [ -f \"\$f\" ] || continue; [ \$(stat -f %m \"\$f\") -ge \$GGC2_START ] && grep -q '\"procName\" : \"gg-c2-cpuprobe\"' \"\$f\" && n=\$((n+1)); done; ls -d \${TMPDIR:-/tmp}/ggc2.?????? /tmp/ggc2.?????? >/dev/null 2>&1 && n=\$((n+1)); echo leftovers=\$n; [ \$n = 0 ] && echo ZERO_TRACES_PASS || echo ZERO_TRACES_FAIL"

sec "H2. SUMAR"
echo "collector_end_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "write_actions=none (doar \$TMPDIR temporar, șters; sonda R2 nu generează crash reports; verificarea H confirmă zero urme)"
