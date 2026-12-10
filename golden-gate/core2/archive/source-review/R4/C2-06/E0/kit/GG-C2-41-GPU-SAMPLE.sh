#!/bin/bash
# GG-C2-41 · CORE2 · în Golden ca USER, DOAR CITIRE (~60 s). GG-C2-40 (jurnal lizibil): Safari „GPUProcessProxy::didBecomeUnresponsive: GPUProcess
# became unresponsive, terminating it” la ~10 s după pornire, în buclă. Procesul GPU rulează prin HAO. Aici: eșantion (sample) al procesului GPU
# cât e viu (la 3 s și la 7 s după pornire) ca să văd unde stă: traducere HAO lentă sau blocaj.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; O=$HOME/GG-E0/gpu-sample; mkdir -p "$O"; rm -f "$O"/*
pkill -x Safari; sleep 2; open -a Safari https://www.google.com
n=0; seen=""
for i in $(seq 1 50); do sleep 1
  p=$(pgrep -f 'com.apple.WebKit.GPU' | tail -1); [ -z "$p" ] && continue
  e=$(ps -o etime= -p $p | tr -d ' :'); e=${e#0}
  if [[ " $seen " != *" $p-a "* && $e -ge 3 ]]; then sample $p 2 -file "$O/gpu-$p-3s.txt" >/dev/null 2>&1; seen="$seen $p-a"; n=$((n+1)); fi
  if [[ " $seen " != *" $p-b "* && $e -ge 7 ]]; then sample $p 2 -file "$O/gpu-$p-7s.txt" >/dev/null 2>&1; seen="$seen $p-b"; fi
  [ $n -ge 2 ] && [[ " $seen " == *"-b"* ]] && break
done
for f in "$O"/gpu-*.txt; do echo "===== $(basename $f) CPU: $(grep -m1 -E '^Physical footprint|^Analysis' $f)"
  awk '/^Call graph:/{f=1} /^Total number in stack/{f=0} f' "$f" | grep -E '^ +[0-9]+ ' | awk '{n=$1} n>=50' | head -60 | cut -c1-200; done
cd "$HOME/GG-E0" && tar czf gpu-sample.tgz gpu-sample && rm -rf "${O:?}"
echo GG_C2_41=GATA
