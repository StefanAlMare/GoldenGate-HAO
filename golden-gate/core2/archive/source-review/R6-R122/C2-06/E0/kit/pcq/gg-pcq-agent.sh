#!/bin/bash
# GG-C2 PRECOMPILARE r3 · CORE2 · ISS-054 · agentul ro.goldengate.pcq (LaunchAgent, rulează ca utilizatorul, la login și la 5 min).
# 1. Colectează intrările scrise de libGGKeplerFramebuffer r3 în cache-ul fiecărui client ($DARWIN_USER_CACHE_DIR[<sufix>/]ro.goldengate.pcq)
#    și pe cele de bază (seed: Xgc și TimgXc din GG-C2-50) în depozitul persistent ~/Library/Application Support/GoldenGate/pcq/store.
# 2. Pentru fiecare intrare și fiecare spațiu de cache al aceleiași identități (<bundle>+* și al clientului), compilează pipeline-ul cu
#    gg_pcq (fără watchdog, prioritate redusă). Marcajul ok-<sufix> ține data creării cache-ului Metal: după un update care golește
#    cache-ul, marcajul nu mai corespunde și pipeline-ul se recompilează singur. Nu atinge procesele clienților și nu le dă rezultate.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
H=${GG_PCQ_HOME:-/usr/local/libexec/gg/pcq}; S=${GG_PCQ_STORE:-$HOME/Library/Application Support/GoldenGate/pcq}
LOGD=$HOME/Library/Logs/GoldenGate; LOG=$LOGD/pcq.log; LIM=${GG_PCQ_LIMIT:-3600}
mkdir -p "$S/store" "$S/apps" "$LOGD" || exit 1
[[ -f $LOG && $(stat -f %z "$LOG") -gt 1048576 ]] && mv -f "$LOG" "$LOG.1"
log(){ echo "[$(date '+%F %T')] $*" >> "$LOG"; }
mkdir "$S/.lucru" 2>/dev/null || exit 0; trap 'rmdir "$S/.lucru"' EXIT
C=$(getconf DARWIN_USER_CACHE_DIR); [[ -n $C ]] || exit 1
shopt -s nullglob
for e in "$C"ro.goldengate.pcq/[0-9a-f]* "$C"*/ro.goldengate.pcq/[0-9a-f]* "$H"/seed/[0-9a-f]*; do
  [[ -f $e/desc.plist && -f $e/v.air && -f $e/f.air ]] || continue; k=${e##*/}
  if [[ ! -d $S/store/$k ]]; then cp -R "$e" "$S/store/.$k" && mv "$S/store/.$k" "$S/store/$k" && log "intrare nouă $k ($(plutil -extract fragment raw "$e/desc.plist" 2>/dev/null)) din ${e%/*}"; fi
  [[ $e == "$H"/seed/* ]] || rm -rf "${e:?}"
done
for e in "$S"/store/[0-9a-f]*; do
  b=$(plutil -extract bundle raw "$e/desc.plist" 2>/dev/null); fr=$(plutil -extract fragment raw "$e/desc.plist" 2>/dev/null); [[ -n $b ]] || continue
  [[ $b =~ ^[A-Za-z0-9.+_-]+$ ]] || { log "identitate invalidă în $e"; continue; }
  app=$S/apps/$b.app; x=$app/Contents/MacOS/gg_pcq
  if ! cmp -s "$H/gg_pcq" "$x"; then rm -rf "${app:?}"; mkdir -p "$app/Contents/MacOS" && cp "$H/gg_pcq" "$x" &&
    plutil -create xml1 "$app/Contents/Info.plist" && plutil -insert CFBundleIdentifier -string "$b" "$app/Contents/Info.plist" &&
    plutil -insert CFBundleExecutable -string gg_pcq "$app/Contents/Info.plist" && plutil -insert CFBundlePackageType -string APPL "$app/Contents/Info.plist" &&
    codesign -f -s - "$app" >/dev/null 2>&1 || { log "nu pot pregăti $app"; continue; }; fi
  cdir=$(plutil -extract cacheDir raw "$e/desc.plist" 2>/dev/null); own=; [[ -n $cdir && ${cdir%/} != "${C%/}" ]] && own=${cdir%/}; own=${own##*/}
  T=(); for d in "$C$b+"*/; do d=${d%/}; T+=("${d##*/}"); done; [[ -n $own && ! " ${T[*]} " == *" $own "* ]] && T+=("$own")
  [[ -z $cdir || ${cdir%/} == "${C%/}" ]] && T+=("")
  for t in "${T[@]}"; do
    ns="$C${t:+$t/}$b/com.apple.metal"; mk="$e/ok-${t:-fara-sufix}"; cur=$(stat -f %B "$ns" 2>/dev/null)
    [[ -n $cur && -f $mk && $(cat "$mk") == "$cur" ]] && continue
    t0=$(date +%s); out=$(GG_PCQ_HELPER=1 GG_DIR_SUFFIX="$t" nice -n 10 "$x" "$e" "$LIM" 2>&1 | grep -E '^GG_PCQ (END|library|intrare|identitate|funcții|device)' | tail -1)
    log "$fr → ${t:-(fără sufix)}/$b: ${out:-fără ieșire} ($(( $(date +%s)-t0 )) s)"
    [[ $out == "GG_PCQ END ok"* ]] && stat -f %B "$ns" > "$mk" 2>/dev/null
  done
done
