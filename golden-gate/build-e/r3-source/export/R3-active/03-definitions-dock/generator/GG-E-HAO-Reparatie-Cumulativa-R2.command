#!/bin/bash
# PUBLIC HISTORICAL REFERENCE: embedded binaries removed; use decoded-cumulative-source for review.
echo "Source-only historical reference; not runnable." >&2
exit 2
set -eu
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
mode=${1:---apply}
[[ $# -le 1 ]] || exit 2
case "$mode" in
  --install|--update|--repair) mode=--apply;;
  --self-test|--plan|--verify|--apply|--rollback) ;;
  *) echo 'Opțiuni: --plan, --apply, --verify, --rollback, --self-test.'; exit 2;;
esac
# This is the owner’s current Build E trial. Supply GG_E_VOLUME_GROUP when
# selecting a new target for a later trial.
group=${GG_E_VOLUME_GROUP:-6EE3990C-0000-0000-0000-000000000000}
[[ $group =~ ^[0-9A-Fa-f]{8}(-[0-9A-Fa-f]{4}){3}-[0-9A-Fa-f]{12}$ ]] || { echo 'Grup APFS invalid.'; exit 2; }
boot='REDACTED_SOURCE_ONLY'
wire='REDACTED_SOURCE_ONLY'
digest='47667f39e598ec735394f4130395f14b285a1750276751802e0ccce4061530c1'
if [[ $mode == --self-test ]]; then
  exec /usr/bin/ruby --disable-gems -e 'eval(ARGV.shift.unpack1(%q{m0}))' "$boot" "$boot" "$mode" "$wire" "$digest" "$group"
fi
target=${GG_SSH_TARGET:-gg-user@192.0.2.10}
[[ $target != -* && $target =~ ^[A-Za-z0-9._@:-]+$ ]] || { echo 'Destinația SSH este invalidă.'; exit 2; }
# Payload, bootstrap, mode and digest are restricted to generated base64, hex
# and fixed enum values. The remote shell receives no path chosen by the user.
remote="/usr/bin/env LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin /usr/bin/ruby --disable-gems -e 'eval(ARGV.shift.unpack1(%q{m0}))' '$boot' '$boot' '$mode' '$wire' '$digest' '$group'"
mkdir -p "$HOME/Desktop/Golden"
report=$(/usr/bin/mktemp "$HOME/Desktop/Golden/GG-E-HAO-Cumulativ-R2.XXXXXXXX")
echo "Raport pe iMac: $report"
echo 'Pe MacBook, lasă butoanele mouse-ului și tasta Opțiune eliberate în timpul martorilor.'
set +e
/usr/bin/ssh -tt -o ConnectTimeout=12 -o ServerAliveInterval=20 -o ServerAliveCountMax=3 -o ForwardAgent=no -o ForwardX11=no -o ClearAllForwardings=yes -- "$target" "$remote" | /usr/bin/tee "$report"
status=( "${PIPESTATUS[@]}" )
set -e
printf 'GG_E_TRANSPORT remote=%s capture=%s\n' "${status[0]}" "${status[1]}" | /usr/bin/tee -a "$report"
[[ ${status[0]} == 0 && ${status[1]} == 0 ]]
