echo "=== parola sudo a MacBook-ului, pentru pasul 10 (testul ca root, GG-L9-XUS-Root r2); se cere o dată, acum, ca restul să meargă singur"
sleep 1; PW=""; XS=0
for n in 1 2 3; do printf '\a\n  Parola MacBook-ului (sudo; nu se afișează și nu se salvează): ' > /dev/tty; IFS= read -r -s PW < /dev/tty; echo > /dev/tty
  printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && { XS=1; break; }; echo "  sudo a refuzat parola (încercarea $n din 3)"; done
[ $XS = 1 ] || { PW=""; echo "STOP: sudo a refuzat parola de 3 ori; pe MacBook nu s-a pornit nimic"; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; rm -rf "$FB"; exit 1; }
echo "  parola acceptată (ținută doar în memorie, până la pasul 10); de aici merge singur, circa 30–60 de minute"
