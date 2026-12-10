#!/bin/bash
# GG-C2-44 · CORE2 · în Golden ca USER, DOAR CITIRE (~1 min). GG-C2-43: atașarea refuzată (EPERM, binar Apple protejat), cale abandonată.
# Lecția MBP91 ISS-045: compilarea de minute = cadrele aleg GPU-ul „low power” (HD 4000, compilator Intel libIGIL pătratic) în loc de
# NVIDIA/Kepler (~1 s). Procesul GPU de pe P5Q încarcă driverul MTL HD4000. Aici: ce GPU-uri vede Metal și în ce compilator stă MTLCompilerService.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
T=$HOME/GG-E0; mkdir -p "$T"
echo "-- acceleratoare IOKit:"; ioreg -r -c IOAccelerator -d1 2>/dev/null | grep -E '^\+-o|"IOClass"|MetalPluginName|MetalPluginClassName' | cut -c1-160
echo "-- system_profiler:"; system_profiler SPDisplaysDataType 2>/dev/null | grep -E 'Chipset|Metal|Vendor|Displays:' | head
pkill -x Safari; sleep 2; open -a Safari https://www.google.com; sleep 20
G=$(pgrep -f com.apple.WebKit.GPU | tail -1); echo "-- imagini MTL în GPU $G:"; vmmap -w $G 2>/dev/null | grep -o -E '/[^ ]*(MTLDriver|IGIL|GPUCompiler|libLLVM|Kepler)[^ ]*' | sort -u
for M in $(pgrep -f MTLCompilerService); do [ "$(ps -o %cpu= -p $M | tr -d " ,0")" ] || continue; echo "-- MTLCompilerService $M (cpu $(ps -o %cpu= -p $M)): imagini cu cele mai multe eșantioane:"
  sample $M 3 -file "$T/gg-mtlc.$M" 2>&1 | tail -2; echo "   libhao încărcat: $(vmmap -w $M 2>/dev/null | grep -c libhao)"
  grep -o -E '\(in [^)]+\)' "$T/gg-mtlc.$M" | sort | uniq -c | sort -rn | head -8
  awk '/^Sort by top of stack/{f=1;next} f&&NF' "$T/gg-mtlc.$M" | head -8 | cut -c1-150; rm -f "$T/gg-mtlc.$M"; done
pkill -x Safari; echo GG_C2_44=GATA
