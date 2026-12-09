#!/bin/bash
# gg_root_install.sh apply|rollback — GG-HAO-ARM64-LS-SLICE r2b, stratul ROOT (09.12.2026). Rulează ca root pe MacBook (sudo prin ssh -t).
# Aplicațiile doar-arm64 de pe volumul Data care aparțin sistemului (proprietar root): fișierele cu felia x86_64 sunt pregătite
# de utilizator în ~/Developer/GG-LSSLICE/root-stage (hao-embed -o, plan.tsv: țintă, fișier pregătit, sha înainte, sha după).
# Aici doar: rezerva originalului, scrierea printr-un fișier nou cu metadatele originalului (cp -p: proprietar, mod, atribute) mutat
# peste țintă (inode nou: un serviciu care rulează păstrează vechiul program până la repornire, nimic nu i se schimbă sub picioare), verificarea sha,
# proba CLT python3 (dacă Python.app e în plan) și revenirea automată a fișierului care nu trece. Fișierele cu SIP (restricted) nu se ating.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
U=$(stat -f %Su "$(dirname "$0")"); H=$(dscl . -read "/Users/$U" NFSHomeDirectory 2>/dev/null | awk '{print $2}')
B="$H/Developer/GG-LSSLICE"; ST="$B/root-stage"; BK="$B/rezerva-r2-root"
[ "$(id -u)" = 0 ] || { echo "FAIL  nu rulez ca root"; exit 1; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
pachet(){ case "$1" in */Contents/MacOS/*) echo "${1%%/Contents/MacOS/*}";; *) dirname "$1";; esac; }
readu(){ local t=$1 h=$2; cp -p "$BK/f$t" "$t.gg-old" && mv -f "$t.gg-old" "$t" && [ "$(sha "$t")" = "$h" ]; }
scrie(){ local t=$1 f=$2; rm -f "$t.gg-new"; cp -p "$t" "$t.gg-new" && cat "$f" > "$t.gg-new" && mv -f "$t.gg-new" "$t"; }
case "${1:-}" in
apply)
  [ -f "$BK/manifest.tsv" ] && { echo "FAIL  stratul root e deja aplicat ($BK); --rollback-root întâi"; exit 1; }
  [ -s "$ST/plan.tsv" ] || { echo "INFO  nimic de aplicat ca root"; exit 0; }
  PYINAINTE=$(sudo -u "$U" -H /usr/bin/python3 -c 'import json, heapq, sqlite3; print("gg-ok")' 2>&1 | tail -1)
  mkdir -p "$BK/f"; : > "$BK/manifest.tsv"; n=0; r=0
  while IFS=$'\t' read -r t s h0 h1; do
    if ls -lO "$t" 2>/dev/null | grep -q restricted; then echo "FAIL  protejat de SIP (restricted), neatins: $t"; r=$((r+1)); continue; fi
    [ "$(sha "$t")" = "$h0" ] || { echo "FAIL  originalul s-a schimbat de la pregătire, neatins: $t"; r=$((r+1)); continue; }
    [ "$(sha "$ST/$s")" = "$h1" ] || { echo "FAIL  fișierul pregătit diferă de plan, neatins: $t"; r=$((r+1)); continue; }
    d="$BK/f$(dirname "$t")"; mkdir -p "$d" && cp -p "$t" "$d/" && [ "$(sha "$d/$(basename "$t")")" = "$h0" ] || { echo "FAIL  rezerva: $t"; r=$((r+1)); continue; }
    printf '%s\t%s\n' "$t" "$h0" >> "$BK/manifest.tsv"
    if scrie "$t" "$ST/$s" 2>/dev/null && [ "$(sha "$t")" = "$h1" ] && lipo -archs "$t" 2>/dev/null | grep -q x86_64; then
      n=$((n+1)); touch "$(pachet "$t")"; echo "PASS  felie x86_64 (root): $(pachet "$t")"
    else rm -f "$t.gg-new"; readu "$t" "$h0" && echo "FAIL  scrierea nu a reușit, originalul readus: $t" || echo "FAIL  scrierea și readucerea: $t (rezerva în $BK)"; r=$((r+1)); fi
  done < "$ST/plan.tsv"
  if [ "$PYINAINTE" != gg-ok ]; then echo "INFO  python3 CLT nu pornea nici înainte ($PYINAINTE); proba python sărită"
  elif grep -q '/Python3.framework/.*/Python.app/' "$BK/manifest.tsv"; then
    o=$(sudo -u "$U" -H /usr/bin/python3 -c 'import json, heapq, sqlite3; print("gg-ok")' 2>&1 | tail -1)
    if [ "$o" = gg-ok ]; then echo "PASS  python3 din Command Line Tools pornește (import json, heapq, sqlite3)"
    else echo "FAIL  python3 din Command Line Tools nu mai pornește ($o) ⇒ readuc Python.app"
      grep '/Python.app/' "$BK/manifest.tsv" | while IFS=$'\t' read -r t h; do readu "$t" "$h" && echo "INFO  readus: $t"; done; r=$((r+1)); fi
  fi
  echo "ROOT_REZULTAT aplicate=$n probleme=$r"
  [ "$r" = 0 ] ;;
rollback)
  [ -f "$BK/manifest.tsv" ] || { echo "INFO  nu există strat root ($BK)"; exit 0; }
  n=0; r=0; while IFS=$'\t' read -r t h; do n=$((n+1)); readu "$t" "$h" && touch "$(pachet "$t")" || { r=$((r+1)); echo "FAIL  readus greșit: $t"; }; done < "$BK/manifest.tsv"
  mv "$BK" "$B/rezerva-r2-root-folosita-$(date +%Y%m%d-%H%M%S)"
  [ "$r" = 0 ] && echo "PASS  revenire root: $n fișiere readuse (sha verificat)" || echo "FAIL  revenire root: $r din $n"
  [ "$r" = 0 ] ;;
*) echo "folosire: $0 apply|rollback"; exit 2;;
esac
