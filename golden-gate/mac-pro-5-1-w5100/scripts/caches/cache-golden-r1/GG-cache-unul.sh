#!/bin/bash
# HAO STARE PROGRAM: cache-ul mapat al unui program, semnat ad hoc org.hao.aot.<nume>, cu amprenta SHA-256 (32 de octeti). Scrie gata/<cheie> cu numele lui.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; H="$1"; ST="$2"; P="$3"; D="$ST/aot"; K="$ST/gata/$(printf '%s' "$P" | shasum | cut -c1-40)"
[ ! -e "$K" ] || { n=$(cat "$K"); [ -z "$n" ] || { [ -s "$D/$n" ] && [ -s "$D/$n.sha256" ]; } && exit 0; rm -f "$K"; }
o=$("$H" --aot --mapped-input --cache "$D" -- "$P" 2>&1 </dev/null); r=$?
n=$(printf '%s\n' "$o" | sed -nE 's/.* -> .*\/([0-9a-f]{32}(-[0-9a-f]{16})?)\.aot9\.unsigned$/\1/p' | tail -1)
[ $r = 0 ] && [ -n "$n" ] && [ -s "$D/$n.aot9.unsigned" ] || { echo "REFUZAT $P: cod $r $(printf '%s\n' "$o" | tail -1 | cut -c1-160)"; : > "$K"; exit 0; }
f="$D/$n.aot9"
mv -f "$f.unsigned" "$f" && codesign -f -s - -i "org.hao.aot.$n" "$f" >/dev/null 2>&1 && codesign --verify --strict "$f" >/dev/null 2>&1 \
  && perl -MDigest::SHA -e '$d=Digest::SHA->new(256); $d->addfile($ARGV[0],"b"); open(O,">",$ARGV[1]) or exit 1; binmode O; print O $d->digest; close O or exit 1' "$f" "$f.sha256" \
  && chown 0:0 "$f" "$f.sha256" && chmod 644 "$f" "$f.sha256" && printf '%s' "$n.aot9" > "$K" || { rm -f "$f" "$f.sha256"; echo "RAU $P: semnarea lui $n"; }
exit 0
