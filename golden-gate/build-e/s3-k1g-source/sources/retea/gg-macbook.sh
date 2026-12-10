# shellcheck shell=bash
# shellcheck disable=SC2034
# GG-RETEA/gg-macbook.sh  r4 — sursa comună prin care scripturile de pe iMac găsesc MacBook-ul Build E (MacBookPro9,1)
# în rețea, fără IP fix. Routerul dă adresele prin DHCP, deci la o pornire nouă MacBook-ul poate primi altă adresă.
#
# Folosire (pe iMac, bash 3.2):
#   . "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || exit 1
#   gg_mb_gaseste "<user@gazdă opțional>" || exit 1      → GG_MB_TINTA="<user>@…" și GG_MB_SSHID=(opțiuni ssh)
#   SSH=(ssh <opțiunile scriptului> "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
#   după primul SSH reușit:  gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
#
# Ordinea căutării: adresa dată ca argument → numele Bonjour învățat (<LocalHostName>.local) → ultima adresă bună
#   → <lan-ip> (adresa istorică) → căutare Bonjour a serviciilor SSH din rețeaua locală (câteva secunde)
#   → r3: dacă Bonjour nu-l vede, toate adresele din subrețeaua /24 a iMac-ului cu portul 22 deschis (~2 s), fiecare
#   verificată după cheia SSH, ca mai jos (10.12: după S3 MacBook-ul a primit .141 și Bonjour nu l-a anunțat).
# r4 (10.12 15:50): la .141 portul SSH era deschis și login-ul manual mergea, dar ssh-keyscan -T 3 nu a primit cheia la timp
#   (sshd-ul MacBook-ului răspunde lent sub HAO sau amână conexiunile fără autentificare) → „nu răspunde nimic”. Acum: ssh-keyscan
#   cu 12 s și o a doua încercare după o pauză; dacă tot nu dă cheia, verificarea se face prin ssh însuși (BatchMode, fără parolă,
#   StrictHostKeyChecking=yes, HostKeyAlias=cheia cunoscută): cheia gazdei se verifică ÎNAINTE de autentificare, deci
#   „Permission denied” = cheia e a MacBook-ului, „Host key verification failed” = altă mașină. known_hosts nu se modifică.
#   Fiecare eșec spune și dacă portul 22 e deschis și ce a răspuns ssh (diagnostic în raport).
# Identitatea: un candidat e acceptat doar dacă cheia lui SSH de gazdă (citită fără autentificare, cu ssh-keyscan)
#   este cheia MacBook-ului deja cunoscută în ~/.ssh/known_hosts sub numele istoric <lan-ip>. Nu se acceptă
#   automat nicio cheie nouă. Conexiunile de după verifică tot cheia aceea (HostKeyAlias), deci la un IP nou nu mai
#   apare întrebarea yes/no, iar o altă mașină de la aceeași adresă e refuzată.
# Starea: GG-RETEA/macbook.txt (nume=, ultima=, data=), scrisă doar pe iMac. Pe MacBook nu se scrie nimic.

GG_MB_DIR="$HOME/Desktop/Golden/GG-RETEA"; GG_MB_STARE="$GG_MB_DIR/macbook.txt"
GG_MB_ALIAS="<lan-ip>"; GG_MB_USER="<user>"
GG_MB_TINTA=""; GG_MB_SSHID=(-o ConnectionAttempts=1); GG_MB_CUNOSCUT=""; GG_MB_DIAG=""
GG_MB_NL='
'

gg_mb_log() { if [ "${GG_MB_ORA:-1}" = 1 ]; then echo "[$(date +%T)] $*"; else echo "$*"; fi >&2; }   # GG_MB_ORA=0 când scriptul pune deja ora
gg_mb_val() { [ -f "$GG_MB_STARE" ] && sed -n "s/^$1=//p" "$GG_MB_STARE" | tail -1; }
gg_mb_chei() { awk '!/^[#@]/ && NF>=3 {print $2" "$3}'; }   # „tip cheie” din known_hosts / ssh-keyscan

gg_mb_salveaza() {  # $1 = cheie (nume|ultima), $2 = valoare
  [ -n "${2:-}" ] || return 0
  mkdir -p "$GG_MB_DIR" || return 0
  local t="$GG_MB_STARE.tmp.$$"
  { [ -f "$GG_MB_STARE" ] && grep -v -e "^$1=" -e '^data=' "$GG_MB_STARE"; echo "$1=$2"; echo "data=$(date '+%F %T')"; } > "$t" \
    && mv -f "$t" "$GG_MB_STARE"
}

gg_mb_scan() {  # $1 = gazdă, $2 = secunde → cheile („tip cheie”) trimise de gazdă, fără autentificare
  ssh-keyscan -T "$2" "$1" 2>/dev/null | gg_mb_chei
}

gg_mb_prin_ssh() {  # r4: $1 = gazdă; verifică cheia gazdei prin ssh (fără parolă, fără a scrie în known_hosts)
                    # 0 = cheia e a MacBook-ului, 1 = altă cheie, 2 = nu răspunde / nedeterminat (GG_MB_DIAG = motivul)
  local e rc
  e=$(ssh -o BatchMode=yes -o ConnectTimeout=20 -o ConnectionAttempts=1 -o StrictHostKeyChecking=yes -o UpdateHostKeys=no \
        -o HostKeyAlias="$GG_MB_ALIAS" -o PasswordAuthentication=no -o KbdInteractiveAuthentication=no \
        -o ControlMaster=no -o ControlPath=none -o LogLevel=ERROR "$GG_MB_USER@$1" true 2>&1 </dev/null); rc=$?
  [ $rc = 0 ] && return 0                                   # autentificare cu cheie reușită: cheia gazdei a trecut deja
  case "$e" in
    *"Permission denied"*) return 0;;                       # cheia gazdei verificată, apoi autentificarea refuzată (normal fără parolă)
    *"Host key verification failed"*|*"IDENTIFICATION HAS CHANGED"*|*"host key for"*"has changed"*) return 1;;
  esac
  GG_MB_DIAG=$(printf '%s' "$e" | tr '\n' ' ' | cut -c1-160); return 2
}

gg_mb_potriveste() {  # $1 = gazdă; 0 = e MacBook-ul (aceeași cheie), 1 = altă cheie, 2 = nu răspunde
  local scan k t
  GG_MB_DIAG=""
  for t in 12 20; do
    scan=$(gg_mb_scan "$1" "$t")
    [ -n "$scan" ] && break
    gg_mb_port22 "$1" || { GG_MB_DIAG="portul 22 închis sau gazda nu există"; return 2; }
    [ "$t" = 12 ] && { gg_mb_log "$1: portul SSH e deschis, dar cheia nu a venit în 12 s; mai încerc o dată după 5 s"; sleep 5; }
  done
  if [ -z "$scan" ]; then
    gg_mb_log "$1: ssh-keyscan nu a primit cheia; verific cheia prin ssh (fără parolă)"
    gg_mb_prin_ssh "$1"; return $?
  fi
  while IFS= read -r k; do
    [ -n "$k" ] || continue
    case "$GG_MB_NL$scan$GG_MB_NL" in *"$GG_MB_NL$k$GG_MB_NL"*) return 0;; esac
  done <<< "$GG_MB_CUNOSCUT"
  return 1
}

gg_mb_port22() { nc -z -G 3 "$1" 22 >/dev/null 2>&1 || nc -z -w 3 "$1" 22 >/dev/null 2>&1; }

gg_mb_bonjour() {  # tipărește numele .local ale mașinilor care oferă SSH în rețeaua locală
  command -v dns-sd >/dev/null 2>&1 || return 0
  local f g n p
  f=$(mktemp "${TMPDIR:-/tmp}/ggmb.XXXXXX") || return 0
  dns-sd -B _ssh._tcp local. > "$f" 2>/dev/null & p=$!; sleep 3; kill "$p" 2>/dev/null; wait "$p" 2>/dev/null
  awk '/ Add /{ s=index($0,"_ssh._tcp."); if (s) { n=substr($0,s+10); sub(/^ +/,"",n); if (n!="") print n } }' "$f" | sort -u |
  while IFS= read -r n; do
    g=$(mktemp "${TMPDIR:-/tmp}/ggmb.XXXXXX") || continue
    dns-sd -L "$n" _ssh._tcp local. > "$g" 2>/dev/null & p=$!; sleep 2; kill "$p" 2>/dev/null; wait "$p" 2>/dev/null
    sed -n 's/.* can be reached at \([^ ]*\):[0-9][0-9]*.*/\1/p' "$g" | sed 's/\.$//' | head -1
    rm -f "$g"
  done
  rm -f "$f"
}

gg_mb_subretea() {  # r3: tipărește adresele din /24-ul iMac-ului (interfața rutei implicite) cu portul 22 deschis
  local ifc ip pre f i=1
  ifc=$(route -n get default 2>/dev/null | awk '/interface:/{print $2; exit}')
  [ -n "$ifc" ] || return 0
  ip=$(ipconfig getifaddr "$ifc" 2>/dev/null)
  case "$ip" in [0-9]*.[0-9]*.[0-9]*.[0-9]*) ;; *) return 0;; esac
  pre=${ip%.*}
  f=$(mktemp "${TMPDIR:-/tmp}/ggmb.XXXXXX") || return 0
  while [ $i -le 254 ]; do
    [ "$pre.$i" = "$ip" ] || { nc -z -G 1 "$pre.$i" 22 >/dev/null 2>&1 && echo "$pre.$i" >> "$f"; } &
    i=$((i+1))
  done
  wait
  sort -u -t. -k4,4n "$f"; rm -f "$f"
}

gg_mb_gaseste() {  # $1 = user@gazdă opțional; setează GG_MB_TINTA și GG_MB_SSHID
  local arg="${1:-}" u="$GG_MB_USER" h r vazut="$GG_MB_NL" lista="" dat=""
  case "$arg" in "") ;; *@*) u="${arg%@*}"; dat="${arg#*@}";; *) dat="$arg";; esac
  GG_MB_CUNOSCUT=$(ssh-keygen -F "$GG_MB_ALIAS" 2>/dev/null | gg_mb_chei)
  for h in "$dat" "$(gg_mb_val nume)" "$(gg_mb_val ultima)" "$GG_MB_ALIAS"; do
    [ -n "$h" ] || continue
    case "$vazut" in *"$GG_MB_NL$h$GG_MB_NL"*) continue;; esac
    vazut="$vazut$h$GG_MB_NL"; lista="$lista$h$GG_MB_NL"
  done
  if [ -z "$GG_MB_CUNOSCUT" ]; then
    gg_mb_log "ATENȚIE: cheia MacBook-ului nu e în known_hosts sub $GG_MB_ALIAS; identitatea nu se poate verifica automat"
    while IFS= read -r h; do
      [ -n "$h" ] || continue
      gg_mb_port22 "$h" && { GG_MB_TINTA="$u@$h"; gg_mb_log "folosesc $GG_MB_TINTA (port SSH deschis; ssh poate cere confirmarea cheii)"; return 0; }
    done <<< "$lista"
    gg_mb_log "STOP: MacBook-ul nu răspunde la: $(printf '%s' "$lista" | tr '\n' ' ')"; return 1
  fi
  while IFS= read -r h; do
    [ -n "$h" ] || continue
    gg_mb_potriveste "$h"; r=$?
    if [ $r = 0 ]; then break; fi
    if [ $r = 1 ] && [ "$h" = "$dat" ]; then
      gg_mb_log "STOP: la $h răspunde altă mașină (cheia SSH nu e a MacBook-ului); nu mă conectez"; return 1
    fi
    [ $r = 1 ] && gg_mb_log "la $h răspunde altă mașină; o sar"
    [ $r = 2 ] && gg_mb_log "la $h nu răspunde nimic${GG_MB_DIAG:+ ($GG_MB_DIAG)}"
    h=""
  done <<< "$lista"
  if [ -z "$h" ]; then
    gg_mb_log "caut MacBook-ul în rețeaua locală (Bonjour, câteva secunde)"
    while IFS= read -r h; do
      [ -n "$h" ] || continue
      case "$vazut" in *"$GG_MB_NL$h$GG_MB_NL"*) h=""; continue;; esac
      gg_mb_potriveste "$h" && break
      h=""
    done <<< "$(gg_mb_bonjour)"
  fi
  if [ -z "$h" ]; then
    gg_mb_log "caut MacBook-ul în subrețeaua iMac-ului (portul SSH, apoi cheia cunoscută; câteva secunde)"
    while IFS= read -r h; do
      [ -n "$h" ] || continue
      case "$vazut" in *"$GG_MB_NL$h$GG_MB_NL"*) h=""; continue;; esac
      gg_mb_potriveste "$h" && break
      h=""
    done <<< "$(gg_mb_subretea)"
  fi
  if [ -z "$h" ]; then
    gg_mb_log "STOP: MacBook-ul nu e găsit în rețea. Verifică dacă a terminat pornirea, dacă are rețea și dacă e activ Partajare → Login la distanță."
    return 1
  fi
  GG_MB_TINTA="$u@$h"; GG_MB_SSHID=(-o HostKeyAlias="$GG_MB_ALIAS")
  case "$h" in *[!0-9.]*) gg_mb_salveaza nume "$h";; *) gg_mb_salveaza ultima "$h";; esac
  gg_mb_log "MacBook găsit: $GG_MB_TINTA (cheia SSH verificată ca a MacBook-ului)"
  return 0
}

gg_mb_noteaza() {  # $1 = LocalHostName raportat de MacBook; îl ține minte ca <nume>.local
  local n="${1:-}"
  case "$n" in ""|*[!A-Za-z0-9-]*) return 0;; esac
  gg_mb_salveaza nume "$n.local"
  case "${GG_MB_TINTA#*@}" in *[!0-9.]*) ;; *) gg_mb_salveaza ultima "${GG_MB_TINTA#*@}";; esac
}

gg_mb_cunoaste() {  # r2: pune în known_hosts cheia MacBook-ului, DEJA VERIFICATĂ, sub gazda găsită, ca scripturile care
                    # folosesc ssh simplu (fără HostKeyAlias) să nu mai întrebe yes/no la un IP nou; nu adaugă nicio altă cheie
  local h="${GG_MB_TINTA#*@}" kh="$HOME/.ssh/known_hosts" n t k
  [ -n "$h" ] && [ -n "$GG_MB_CUNOSCUT" ] || return 0
  [ -n "$(ssh-keygen -F "$h" 2>/dev/null | gg_mb_chei)" ] && return 0
  gg_mb_potriveste "$h" || return 1
  ssh-keyscan -T 3 "$h" 2>/dev/null | awk '!/^[#@]/ && NF>=3' | while read -r n t k; do
    case "$GG_MB_NL$GG_MB_CUNOSCUT$GG_MB_NL" in *"$GG_MB_NL$t $k$GG_MB_NL"*) echo "$h $t $k";; esac
  done >> "$kh" && gg_mb_log "cheia MacBook-ului (verificată) e acum cunoscută și sub $h"
}
