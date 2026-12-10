#!/bin/bash
# GG-C2-55 · CORE2 · ISS-054 · rulat ÎN GOLDEN cu sudo (prin GG-C2-55-PCQ-IMAC.sh). Instalează agentul de precompilare ro.goldengate.pcq
# (GG-C2-METAL-PRECOMPILE-R1, mecanismul sistemic, etapa 1): /usr/local/libexec/gg/pcq (gg_pcq, agent, intrările de bază Xgc+TimgXc) și
# /Library/LaunchAgents/ro.goldengate.pcq.plist. Nu atinge volumul System, EFI, Tahoe, WebKit, Safari, CoreAnimation, driverul, OCLP/PSP.
# Tranzacție: preflight SHA, scriere în director temporar, rename, citire înapoi. --revert scoate exact ce a instalat (după manifest).
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-OWNER}; UID_U=$(id -u "$U"); H=$(eval echo "~$U"); K=$H/GG-E0/c2-55; D=/usr/local/libexec/gg/pcq; P=/Library/LaunchAgents/ro.goldengate.pcq.plist
log(){ echo "[$(date +%H:%M:%S)] $*"; }; die(){ log "OPRIT: $*"; echo 'GG_C2_55=FAIL'; exit 1; }
[[ $(sw_vers -buildVersion) == 26B131 ]] || die 'nu e Golden.'
if [[ ${1:-} == --revert ]]; then
  launchctl bootout gui/$UID_U/ro.goldengate.pcq 2>/dev/null
  if [[ -f $D/MANIFEST.sha256 ]] && (cd "$D" && shasum -a 256 -c -s MANIFEST.sha256); then rm -rf "${D:?}"; log "scos $D"; else log "$D lipsește sau a fost schimbat: neatins"; fi
  [[ -f $P ]] && grep -q 'ro.goldengate.pcq' "$P" && rm -f "$P" && log "scos $P"
  rm -rf "$H/Library/Application Support/GoldenGate/pcq" "$H/Library/Logs/GoldenGate/pcq.log"*; log 'depozitul utilizatorului scos; cache-urile Metal rămân (regenerabile)'; echo 'GG_C2_55=REVERT'; exit 0; fi
# ---- preflight (nimic scris până aici)
(cd "$K/pcq" && shasum -a 256 -c -s MANIFEST.sha256) || die 'pachetul copiat nu corespunde manifestului.'
plutil -lint -s "$K/pcq/ro.goldengate.pcq.plist" || die 'plist invalid.'
[[ -e $D && ! -f $D/MANIFEST.sha256 ]] && die "$D există și nu e o instalare GG-C2-55."
# ---- tranzacție
mkdir -p /usr/local/libexec/gg; N=$(mktemp -d /usr/local/libexec/gg/.pcq.XXXXXX) || die 'temp.'
cp -R "$K/pcq/gg_pcq" "$K/pcq/gg-pcq-agent.sh" "$K/pcq/seed" "$K/pcq/MANIFEST.sha256" "$N/" && chown -R root:wheel "$N" && chmod -R u=rwX,go=rX "$N" && chmod 755 "$N/gg_pcq" "$N/gg-pcq-agent.sh" || { rm -rf "${N:?}"; die 'copiere.'; }
(cd "$N" && shasum -a 256 -c -s MANIFEST.sha256) || { rm -rf "${N:?}"; die 'citirea înapoi (temp) diferă.'; }
launchctl bootout gui/$UID_U/ro.goldengate.pcq 2>/dev/null
[[ -d $D ]] && { mv "$D" "$N.old" || die 'mutare veche.'; }
mv "$N" "$D" || { [[ -d $N.old ]] && mv "$N.old" "$D"; die 'rename.'; }; rm -rf "${N:?}.old"
(cd "$D" && shasum -a 256 -c -s MANIFEST.sha256) || die 'citirea înapoi diferă.'
TP=$(mktemp /Library/LaunchAgents/.pcq.XXXXXX) && cp "$K/pcq/ro.goldengate.pcq.plist" "$TP" && chown root:wheel "$TP" && chmod 644 "$TP" && mv "$TP" "$P" || die 'plist.'
cmp -s "$P" "$K/pcq/ro.goldengate.pcq.plist" || die 'plist citit înapoi diferă.'
log "instalat $D ($(cut -c1-12 "$D/MANIFEST.sha256" | tr '\n' ' ')) și $P"
launchctl bootstrap gui/$UID_U "$P" || die 'bootstrap.'; sleep 2; launchctl print gui/$UID_U/ro.goldengate.pcq 2>/dev/null | grep -E '^\s+(state|last exit code|runs) ' | head -3
echo 'GG_C2_55=PASS'
