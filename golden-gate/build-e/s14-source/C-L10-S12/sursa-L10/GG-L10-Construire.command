#!/bin/bash
# GG-L10-Construire r1 (13.12.2026; GG-ISS-068 AirDrop; regula proprietar „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Candidatul libhao L10 = L9 instalat în S11 (4195ee07 = L8 + 28 XPC-USERSESSION r2) + 29 GG-HAO-SWIFT-ACFUNCS r1
#   (GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch 4a50cf88) = c29c81e2. Reparația: țintele actorilor Swift distributed din cod oaspete
#   (__swift5_acfuncs) devin vizibile pentru runtime-ul Swift nativ: importul swift_findAccessibleFunction al lui libswiftDistributed
#   e legat la HAO (căutarea nativă întâi, apoi indexul oaspete). Pentru toate procesele traduse cu actori distributed (rapportd: PairVerify).
# Pași: 0 intrări (20 patch-uri fixate, fixture-ul ACFUNCS compilat pe iMac: oracol x86_64, oaspete arm64 -Onone/-O); 1 arborele + 26 + 27
#   + 28 r2 (= L9 4195ee07) + 29 (= c29c81e2), compilarea L10 + hao-r privat; 2 față de L9 instalat (exporturi identice); 3 ACFUNCS: martorul
#   pe HAO instalat (L9) trebuie să dea ExecuteDistributedTargetError, L10 (JIT, -O, interpretor, AOT) = oracolul; 4 ERRBOX, 5 GENRES și 07,
#   6 USDZ, 7 STACKWORDS, 8 jurnalul, 9 MAINSTACK (regresii, pe L10); 10 XPC-USERSESSION r2 în binar (codul lui 28 neschimbat față de L9).
# Rezultat: GG-ETAPA2/build/libhao-L10.dylib + GG-ETAPA2/build/L10-candidat.txt. Raport: GG-ETAPA2/rapoarte/L10-Construire-<ora>.txt.
# Linia finală: GG_L10_CONSTRUIRE=PASS|FAIL (ACFUNCS și regresiile PASS).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; L="$D/libhao"; U="$D/usdz"; AD="$G/GG-AIRDROP-R1"; GB="$AD/GENRES-BARE-r1"; EB="$AD/ERRBOX-XI-r1"; SF="$D/l4/fixture"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/build" "$D/l10"; OUT="$D/rapoarte/L10-Construire-$S.txt"; CP="/tmp/gg-l10-%C"; FB="$D/l10/fx-$S"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; PM="$U/r13/gg_usd_martor.cpp"; PL="$U/r13/gg_dlsym_libs.c"; CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib
PATCHES="06=$GB/06-GENRES-BARE-r1.patch=62e038eb 07=$GB/07-STUB-BINDER-QUIET-r1.patch=44704b34 08=$L/08-CXXSTR-VEC-r1.patch=14ca3a53 09=$L/09-CXX-TYPEINFO-r1.patch=d5cf2fdd 10=$L/10-USD-GUEST-r4.patch=1e4488cd 11=$L/11-SWIFT-LAYOUT-STATE-r1.patch=56a6c236 12=$L/12-OBJC-DATA-MASK-r1.patch=cedcc836 13=$L/13-DYLD-IMAGE-NOTIFY-r1.patch=4a451966 14=$L/14-OBJC-BATCH-PREPARE-r1.patch=063f1b6f 15=$L/15-DSC-TLV-TEMPLATE-r2.patch=f24f92db 16=$L/16-GUEST-DLOPEN-PLACEMENT-r2.patch=1d8d7acc 17=$EB/08-ERRBOX-XI-r1.patch=597a63fb 18=$L/18-GUEST-DLSYM-DEPENDENTS-r1.patch=e491740a 19=$L/19-DSC-A64-PAC-DECODE-r1.patch=62c550ec 20=$L/20-OBJC-SEL-BOUNDARY-r1.patch=01768c08 21=$L/21-OBJC-IMP-EMPTY-TYPES-r1.patch=f8466977 26=$L/26-HAO-STACKWORDS-L1-r1.patch=59b5d58f 27=$G/GG-S11/libhao/27-HAO-MAINSTACK-KEEP-r1.patch=b4b33ecd 28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d 29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88"
{
echo "GG_L10_CONSTRUIRE start $(date '+%F %T')"
echo "=== 0: intrări"
mkdir -p "$FB/in" "$FB/x86" "$FB/arm" "$FB/mc" "$FB/b" || { echo "STOP: $FB"; exit 1; }
for e in $PATCHES; do n=${e%%=*}; r=${e#*=}; f=${r%=*}; h=${r##*=}
  [ "$(shasum -a 256 "$f" 2>/dev/null | cut -c1-8)" = "$h" ] || { echo "STOP: $n ($f) lipsește sau nu are sha256 ${h}…"; exit 1; }
  cp "$f" "$FB/in/$n.patch" || { echo "STOP: copierea $n"; exit 1; }; done
echo "  20 patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY), 28 r1 (oprește procesul)"
cat > "$FB/dist.swift" <<'DISTEOF'
// GG-ACFUNCS fixture r1 (13.12.2026): un actor distributed apelat „de la distanță” printr-un sistem de actori care
// execută ținta cu executeDistributedTarget (libswiftDistributed nativ sub HAO) => swift_findAccessibleFunction pe
// recordurile __swift5_acfuncs ale acestui program. Liniile REZ sunt deterministe și se compară cu oracolul x86_64.
import Distributed
import Foundation

struct Adresa: Hashable, Sendable, Codable {
  let s: String
}

enum ErTest: Error, Codable {
  case lipsa, voita
}

final class SistemTur: DistributedActorSystem, @unchecked Sendable {
  typealias ActorID = Adresa
  typealias InvocationEncoder = Codificator
  typealias InvocationDecoder = Decodificator
  typealias SerializationRequirement = Codable
  typealias ResultHandler = Rezultat

  var activi: [Adresa: any DistributedActor] = [:]
  var urm = 0
  var ultimRez: Any? = nil
  var ultimaEr: Error? = nil

  init() {}

  func resolve<Act>(id: ActorID, as actorType: Act.Type) throws -> Act? where Act: DistributedActor {
    return nil   // mereu „la distanță”: apelurile trec prin remoteCall
  }

  func assignID<Act>(_ actorType: Act.Type) -> ActorID where Act: DistributedActor {
    urm += 1
    return Adresa(s: "a\(urm)")
  }

  func actorReady<Act>(_ actor: Act) where Act: DistributedActor, Act.ID == ActorID {
    activi[actor.id] = actor
  }

  func resignID(_ id: ActorID) {
    activi[id] = nil
  }

  func makeInvocationEncoder() -> InvocationEncoder {
    return Codificator()
  }

  private func executa(_ id: Adresa, _ target: RemoteCallTarget, _ inv: inout Codificator) async throws {
    guard let tinta = activi[id] as? Salutator else { throw ErTest.lipsa }
    var dec = inv.decodificator()
    ultimRez = nil
    ultimaEr = nil
    try await executeDistributedTarget(on: tinta, target: target, invocationDecoder: &dec, handler: Rezultat(sistem: self))
    if let e = ultimaEr { throw e }
  }

  func remoteCall<Act, Err, Res>(
    on actor: Act,
    target: RemoteCallTarget,
    invocation: inout InvocationEncoder,
    throwing errorType: Err.Type,
    returning returnType: Res.Type
  ) async throws -> Res
    where Act: DistributedActor,
          Act.ID == ActorID,
          Err: Error,
          Res: SerializationRequirement {
    try await executa(actor.id, target, &invocation)
    guard let v = ultimRez as? Res else { throw ErTest.lipsa }
    return v
  }

  func remoteCallVoid<Act, Err>(
    on actor: Act,
    target: RemoteCallTarget,
    invocation: inout InvocationEncoder,
    throwing errorType: Err.Type
  ) async throws
    where Act: DistributedActor,
          Act.ID == ActorID,
          Err: Error {
    try await executa(actor.id, target, &invocation)
  }
}

struct Codificator: DistributedTargetInvocationEncoder {
  typealias SerializationRequirement = Codable
  var argumente: [Any] = []

  init() {}

  mutating func recordGenericSubstitution<T>(_ type: T.Type) throws {}

  mutating func recordArgument<Value: SerializationRequirement>(_ argument: RemoteCallArgument<Value>) throws {
    argumente.append(argument.value)
  }

  mutating func recordErrorType<E: Error>(_ type: E.Type) throws {}

  mutating func recordReturnType<R: SerializationRequirement>(_ type: R.Type) throws {}

  mutating func doneRecording() throws {}

  func decodificator() -> Decodificator {
    return Decodificator(argumente)
  }
}

final class Decodificator: DistributedTargetInvocationDecoder {
  typealias SerializationRequirement = Codable
  var argumente: [Any]
  var i = 0

  init(_ a: [Any]) {
    argumente = a
  }

  func decodeGenericSubstitutions() throws -> [Any.Type] {
    return []
  }

  func decodeNextArgument<Argument: SerializationRequirement>() throws -> Argument {
    guard i < argumente.count, let v = argumente[i] as? Argument else { throw ErTest.lipsa }
    i += 1
    return v
  }

  func decodeErrorType() throws -> Any.Type? {
    return nil
  }

  func decodeReturnType() throws -> Any.Type? {
    return nil
  }
}

struct Rezultat: DistributedTargetInvocationResultHandler {
  typealias SerializationRequirement = Codable
  let sistem: SistemTur

  func onReturn<Success: SerializationRequirement>(value: Success) async throws {
    sistem.ultimRez = value
  }

  func onReturnVoid() async throws {
    sistem.ultimRez = ()
  }

  func onThrow<Err: Error>(error: Err) async throws {
    sistem.ultimaEr = error
  }
}

distributed actor Salutator {
  typealias ActorSystem = SistemTur
  var contor = 0

  distributed func saluta(_ nume: String, _ n: Int) -> String {
    return "salut \(nume) \(n)"
  }

  distributed func aduna(_ a: [Int]) -> Int {
    return a.reduce(0, +)
  }

  distributed func gol() {
    contor += 100
  }

  distributed func numara() -> Int {
    contor += 1
    return contor
  }

  // ca ținta rapportd startPairVerify(withSessionID: UUID, createEncryptionStream: Bool)
  distributed func verifica(_ id: UUID, _ flux: Bool) -> String {
    return "\(id.uuidString) \(flux)"
  }

  distributed func eroare() throws -> Int {
    throw ErTest.voita
  }
}

@main
struct Principal {
  static func main() async {
    let s = SistemTur()
    let local = Salutator(actorSystem: s)
    do {
      let r = try Salutator.resolve(id: local.id, using: s)
      print("REZ 1 " + (try await r.saluta("Golden", 7)))
      print("REZ 2 \(try await r.aduna([1, 2, 3, 4]))")
      try await r.gol()
      print("REZ 3 gol")
      print("REZ 4 \(try await r.numara()) \(try await r.numara())")
      let u = UUID(uuidString: "6F1B2C3D-0000-4000-8000-0123456789AB")!
      print("REZ 5 " + (try await r.verifica(u, true)))
      do {
        let x = try await r.eroare()
        print("REZ 6 FARA_EROARE \(x)")
      } catch {
        print("REZ 6 eroare \(error)")
      }
    } catch {
      print("REZ X \(type(of: error)): \(error)")
    }
    print("REZ gata SFARSIT \(local.id.s)")   // ține actorul local viu până la capăt
  }
}
DISTEOF
[ "$(shasum -a 256 "$FB/dist.swift" | cut -c1-8)" = 2f517776 ] || { echo "STOP: fixture-ul ACFUNCS (dist.swift) nu are sha256 2f517776"; exit 1; }
echo "  fixture-ul ACFUNCS: dist.swift 2f517776 (actor distributed + sistem de actori care execută ținta prin executeDistributedTarget)"
[ "$(shasum -a 256 "$PM" 2>/dev/null | cut -c1-8)" = 6fed174d ] || { echo "STOP: martorul r5 lipsește sau diferă"; exit 1; }
[ "$(shasum -a 256 "$PL" 2>/dev/null | cut -c1-8)" = 3bb44f68 ] || { echo "STOP: bibliotecile de test dlsym (r13/gg_dlsym_libs.c) lipsesc sau diferă"; exit 1; }
for f in "$GB/fixture/gg.swift" "$GB/fixture/c.swift" "$EB/fixture/errnil.swift"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; cp "$f" "$FB/"; done
[ "$(shasum -a 256 "$SF/stiva.swift" 2>/dev/null | cut -c1-8)" = 88266521 ] && [ "$(shasum -a 256 "$SF/stiva_c.swift" 2>/dev/null | cut -c1-8)" = a2e4bfee ] \
  && cp "$SF/stiva.swift" "$SF/stiva_c.swift" "$FB/" || { echo "STOP: fixture-ul STACKWORDS (l4/fixture/stiva.swift 88266521, stiva_c.swift a2e4bfee) lipsește sau diferă"; exit 1; }
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); RP=/Users/gg-user/Developer/GG-L10/t/lib
( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc") &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-arm64-Onone &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library errnil.swift -o e-arm64-O &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker "$RP" c.swift -o c-arm64 &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -O -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGStack.swiftmodule -module-name GGStack -Xlinker -install_name -Xlinker @rpath/libGGStack.dylib stiva.swift -o libGGStack.dylib &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGStack.swiftmodule -module-name GGStack -Xlinker -install_name -Xlinker @rpath/libGGStack.dylib stiva.swift -o arm/libGGStack.dylib &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -module-name GGStivaC -I x86 -L . -lGGStack -Xlinker -rpath -Xlinker "$RP" stiva_c.swift -o s-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -module-name GGStivaC -I arm -L arm -lGGStack -Xlinker -rpath -Xlinker "$RP" stiva_c.swift -o s-arm64-Onone &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -module-name GGStivaC -I arm -L arm -lGGStack -Xlinker -rpath -Xlinker "$RP" stiva_c.swift -o s-arm64-O &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library dist.swift -o d-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library dist.swift -o d-arm64-Onone &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library dist.swift -o d-arm64-O ) > "$FB/sw.log" 2>&1 \
  && echo "  fixture-uri Swift compilate pe iMac (ACFUNCS dist: x86_64 oracol, arm64 -Onone/-O; errnil, GENRES rev. 4, STACKWORDS: libGGStack nativ x86_64 -O, clientul x86_64 = oracol, arm64 -Onone/-O)" || { grep -m6 error "$FB/sw.log"; echo "STOP: fixture-urile nu s-au compilat"; exit 1; }
B="$FB/b"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile martorului"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a"; exit 1; }; done
for a in arm64 x86_64; do DL="$B/dl-$a"; mkdir -p "$DL"
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_B -install_name @loader_path/libggb.dylib -o "$DL/libggb.dylib" "$PL" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_A -install_name @loader_path/libgga.dylib -o "$DL/libgga.dylib" "$PL" "$DL/libggb.dylib" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_C -install_name @loader_path/libggc.dylib -o "$DL/libggc.dylib" "$PL" "$DL/libgga.dylib" 2>> "$B/g-dl.log" && \
  codesign -f -s - "$DL"/libgg?.dylib > /dev/null 2>&1 || { tail -6 "$B/g-dl.log"; echo "STOP: bibliotecile de test dlsym $a"; exit 1; }
  da=$(otool -L "$DL/libgga.dylib" | grep -c '@loader_path/libggb.dylib'); dc=$(otool -L "$DL/libggc.dylib" | grep -c '@loader_path/libgga.dylib'); dcb=$(otool -L "$DL/libggc.dylib" | grep -c 'libggb')
  [ "$da" = 1 ] && [ "$dc" = 1 ] && [ "$dcb" = 0 ] && [ "$(lipo -archs "$DL/libgga.dylib")" = $a ] || { echo "STOP: bibliotecile de test dlsym $a nu au forma cerută"; exit 1; }
done
echo "  martorul OpenUSD r5 compilat (arm64 oaspete, x86_64 nativ) + bibliotecile de test dlsym (libgga → libggb, libggc → libgga)"
for f in "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" 2>"$B/g-win.log" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 || { tail -4 "$B/g-win.log"; echo "STOP: gg-win"; exit 1; }
cp "$CUB" "$B/gg-cub.usdz" || { echo "STOP: cubul"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
echo "  fără sudo: L10 nu schimbă codul XPC al lui 28 r2 (testat ca root pe L9: L9-XUS-Root PASS 27/27); de aici merge singur, circa 30–60 de minute"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L10"; mkdir -p "${HOME:?}/Developer/GG-L10/in/fx"' && \
"${SCP[@]}" "$FB/in/"*.patch "$TARGET:Developer/GG-L10/in/" && \
"${SCP[@]}" "$FB/d-x86_64" "$FB/d-arm64-Onone" "$FB/d-arm64-O" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$FB/libGGStack.dylib" "$FB/s-x86_64" "$FB/s-arm64-Onone" "$FB/s-arm64-O" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-L10/in/fx/" && \
"${SCP[@]}" -r "$B/dl-arm64" "$B/dl-x86_64" "$B/gg-win" "$B/gg-cub.usdz" "$TARGET:Developer/GG-L10/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 7200; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-L10"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; PVT="$M/privt"; W="$M/t"; HL=/usr/lib/hao; KP="$M/keep"
PB=/System/Applications/Preview.app/Contents/MacOS/Preview; DR="$HOME/Library/Logs/DiagnosticReports"
# un binar semnat se înlocuiește doar ca fișier NOU (inode nou): copiat peste un fișier deja încărcat, nucleul păstrează semnătura veche (R15)
nou(){ rm -f "$2.nou" && cp "$1" "$2.nou" && mv -f "$2.nou" "$2"; }
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO  $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){ pkill -f "$M/t/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  echo; echo "REZULTAT L10: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "GG_L10_VERDICT=$([ $FAIL = 0 ] && [ $PASS -gt 0 ] && echo PASS || echo FAIL)"; echo GG_L10_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
L0=$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1)
[ "$L0" = 666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f ] && ok "instalat = libhao L9 666f6f2a (S11; referința exporturilor și martorul defectului)" || stop "libhao instalat ${L0:0:16} nu e L9 666f6f2a"
echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (= L6 9c35a9bb) + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "baza = R3 full c8fca352" || stop "digestul bazei R3 diferă"
for n in 06 07 08 09 10 11 12 13 14 15 16 17; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig)" = 6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a ] && ok "arborele L1 = digestul verificat offline 6db41e1f (12 patch-uri, fără fuzz)" || stop "digestul arborelui L1 diferă de cel verificat offline"
[ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 34d9e99f ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = c70d9469 ] && [ "$(shasum -a 256 src/swiftvalue/Recipe.c | cut -c1-8)" = f9f5b2e1 ] && ok "runtime.c 34d9e99f (= D din R12 − T), dsc.c c70d9469 (= D), Recipe.c f9f5b2e1 (+ 17)" || stop "sha-urile fișierelor diferă"
for n in 18 19 20 21; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ $n = 18 ] && { [ "$(dig | cut -c1-8)" = e333f4da ] && ok "+ 18 = e333f4da (arborele C din R15, E din R13)" || stop "digestul după 18 diferă"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = c3c11435 ] && ok "arborele final = c3c11435 (= F din R15)" || stop "digestul final diferă de c3c11435"
[ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = 5d667f51 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4fd9b169 ] && [ "$(shasum -a 256 src/objc.c | cut -c1-8)" = 13226a71 ] && [ "$(shasum -a 256 src/abi.c | cut -c1-8)" = 478bbea8 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = c4cfeab0 ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = da9bf45f ] \
  && ok "dsc.c 5d667f51, runtime.c 4fd9b169, objc.c 13226a71, abi.c 478bbea8, bridge.c c4cfeab0, runtime.h da9bf45f (verificate în container și VM)" || stop "sha-urile fișierelor finale diferă"
patch -p1 --fuzz=0 --dry-run < "$M/in/26.patch" > "$M/p-26.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/26.patch" >> "$M/p-26.log" 2>&1 || { cat "$M/p-26.log"; stop "26 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 26 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 9c35a9bb ] && ok "+ 26 STACKWORDS-L1 r1 = 9c35a9bb (verificat în container)" || stop "digestul după 26 diferă de 9c35a9bb"
[ "$(shasum -a 256 include/hao/bridge.h | cut -c1-8)" = 2902d0ed ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = 24ac4f0a ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 022d47fc ] && [ "$(shasum -a 256 src/swiftcc.c | cut -c1-8)" = 211609f1 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = fbfb4832 ] \
  && ok "bridge.h 2902d0ed, runtime.h 24ac4f0a, runtime.c 022d47fc, swiftcc.c 211609f1 (= L4), bridge.c fbfb4832" || stop "sha-urile fișierelor după 26 diferă"
patch -p1 --fuzz=0 --dry-run < "$M/in/27.patch" > "$M/p-27.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/27.patch" >> "$M/p-27.log" 2>&1 || { cat "$M/p-27.log"; stop "27 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 27 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 42612d45 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 82878103 ] && ok "+ 27 MAINSTACK-KEEP r1 = 42612d45, runtime.c 82878103 (verificat în container)" || stop "digestul după 27 diferă de 42612d45"
patch -p1 --fuzz=0 --dry-run < "$M/in/28.patch" > "$M/p-28.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/28.patch" >> "$M/p-28.log" 2>&1 || { cat "$M/p-28.log"; stop "28 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 28 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 4195ee07 ] && [ "$(shasum -a 256 src/xpc_session.c | cut -c1-8)" = a239f9c0 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = 052a2e58 ] && [ "$(shasum -a 256 Makefile | cut -c1-8)" = e1e872c8 ] && ok "+ 28 XPC-USERSESSION r2 = 4195ee07, xpc_session.c a239f9c0, bridge.c 052a2e58, Makefile e1e872c8 (verificat în container)" || stop "digestul după 28 diferă de 4195ee07"
patch -p1 --fuzz=0 --dry-run < "$M/in/29.patch" > "$M/p-29.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/29.patch" >> "$M/p-29.log" 2>&1 || { cat "$M/p-29.log"; stop "29 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 29 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = c29c81e2 ] && [ "$(shasum -a 256 src/swift.c | cut -c1-8)" = d87a09ca ] && ok "+ 29 SWIFT-ACFUNCS r1 = c29c81e2, swift.c d87a09ca (verificat în VM pe arborele reconstruit)" || stop "digestul după 29 diferă de c29c81e2"
cat > "$M/spi.c" <<'XSPI'
#include <xpc/xpc.h>
#include <sys/types.h>
extern void xpc_connection_set_target_uid(xpc_connection_t, uid_t);
extern void xpc_connection_set_privileged(xpc_connection_t);
int main(int argc, char **argv) {
    if (argc > 9) {
        xpc_connection_t c = xpc_connection_create_mach_service(argv[1], NULL, 0);
        xpc_connection_set_target_uid(c, 501); xpc_connection_set_privileged(c);
        xpc_connection_suspend(c); xpc_connection_resume(c); xpc_connection_activate(c); xpc_connection_cancel(c);
        return xpc_connection_get_name(c) != NULL;
    }
    return 0;
}
XSPI
$CC -arch x86_64 -mmacosx-version-min=27.0 "$M/spi.c" -o "$M/spi" < /dev/null > "$M/spi.log" 2>&1 && nm -u "$M/spi" | grep -q -x '_xpc_connection_set_target_uid' && nm -u "$M/spi" | grep -q -x '_xpc_connection_set_privileged' \
  && ok "SDK-ul leagă funcțiile libxpc ale lui 28 r2 (xpc_connection_set_target_uid, xpc_connection_set_privileged), verificat înainte de compilare" || { head -5 "$M/spi.log"; stop "SDK-ul nu leagă funcțiile libxpc ale lui 28 r2 (nimic compilat)"; }
rm -f "$M/spi" "$M/spi.c" "$M/spi.log"
[ -z "$(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include)" ] && ok "sursa nu mai conține garda PLANWORD și nici LOWLIMIT" || stop "au rămas urme PLANWORD/LOWLIMIT: $(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include | tr '\n' ' ')"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao L10" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-L10.log" 2>&1 || { grep -E 'error' "$M/make-L10.log" | head -8; stop "libhao L10 nu se compilează"; }
nw=$(grep -c -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L10.log"); nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift)\.c:[0-9]+:[0-9]+: warning' "$M/make-L10.log")
[ "$nj" = 0 ] && ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c fără avertismente (fișierele schimbate de 26, 27, 28 și 29)" || ko "avertismente în fișierele schimbate: $(grep -m2 -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift)\.c:[0-9]+:[0-9]+: warning' "$M/make-L10.log" | cut -c1-140 | tr '\n' ' ')"
[ "$nw" = 0 ] || inf "avertismente la compilare: $nw ($(grep -m2 -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L10.log" | cut -c1-120 | tr '\n' ' '))"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
cp build/libhao.dylib "$M/libhao-L10.dylib" || stop "copierea L10"
echo "=== 2: față de libhao L9 instalat 666f6f2a"
N="$M/libhao-L10.dylib"; SN=$(shasum -a 256 "$N" | cut -d' ' -f1); UN=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}'); U0=$(otool -l "$HL/libhao.dylib" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "  candidat L10: sha256 $SN, $(stat -f %z "$N") B, UUID $UN (instalat: $U0)"
[ -n "$UN" ] && [ -n "$U0" ] && [ "$UN" != "$U0" ] && ok "LC_UUID nou (cache-urile AOT ale L9 devin învechite și se refac)" || ko "LC_UUID lipsă sau egal cu cel instalat"
d0=$(otool -L "$HL/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu L9 instalat" || ko "dependențe diferite: [$d1] față de [$d0]"
nm -gU "$HL/libhao.dylib" | awk '{print $3}' | sort > "$M/ex0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/ex1.txt"
rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' '); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' ')
echo "  exporturi scoase: ${rem:-niciunul}"; echo "  exporturi noi (L_ADD pentru tranzacție): ${add:-niciunul}"
[ -z "${rem// /}" ] && [ -z "${add// /}" ] && ok "exporturi identice cu L9 instalat ($(comm -12 "$M/ex0.txt" "$M/ex1.txt" | wc -l | tr -d ' '))" || ko "exporturi diferite: scoase [$rem], noi [$add]"
nm -gU "$N" | grep -q -E '_hao_find_accessible|_acf_' && ko "funcțiile lui 29 sunt exportate (trebuie să fie statice)" || ok "funcțiile lui 29 (hao_find_accessible, acf_*) nu sunt exportate"
[ "$(strings -a "$N" | grep -c 'swift acfuncs: %s')" -ge 1 ] && ok "mesajul de diagnostic al lui 29 e în binar" || ko "mesajul de diagnostic al lui 29 lipsește din binar"
{ echo "GG_L10_LIBHAO_SHA256=$SN"; echo "GG_L10_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_L10_LIBHAO_UUID=$UN"; echo "GG_L10_L_ADD=$(printf '%s' "$add" | sed 's/ *$//')"; echo "GG_L10_L_REM=$(printf '%s' "$rem" | sed 's/ *$//')"
  echo "GG_L10_TREE=L9 4195ee07 (L8 42612d45 + 28 XPC-USERSESSION r2 c801dd0d) + 29 SWIFT-ACFUNCS r1 4a50cf88 = c29c81e2"; } > "$M/L10-candidat.txt"
echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu L9), apoi doar libhao.dylib = L10"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (cu libhao L9)" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; H="$M/hao-r"
rm -rf "$W"; mkdir -p "$W/lib" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/"* . && mv libGGGen.dylib libGGStack.dylib lib/ && codesign -s - -f lib/libGGGen.dylib lib/libGGStack.dylib c-x86_64 c-arm64 e-x86_64 e-arm64-Onone e-arm64-O s-x86_64 s-arm64-Onone s-arm64-O martor-arm64 martor-x86_64 >/dev/null 2>&1 && chmod +x martor-arm64 martor-x86_64 && cp -Rp "$M/in/dl-arm64" "$M/in/dl-x86_64" "$W/" || stop "fixture"
SC="ints strs mix cerere"
sw(){ local w=$1 k=$2; shift 2; local cmd=() lim=180
  case $w in oracol) cmd=(./s-x86_64);; l3) lim=90; cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-Onone");; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-Onone");;
    candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/s-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aots" "$H" -- "$W/s-arm64-O");; esac
  t $lim "${cmd[@]}" "$@" < /dev/null > s-$w-$k.raw 2>&1; echo $? > s-$w-$k.rc; grep '^REZ' s-$w-$k.raw > s-$w-$k.txt; }
sst(){ local r; r=$(cat s-$1-$2.rc); if [ "$r" = 0 ] && cmp -s s-oracol-$2.txt s-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), $(diff s-oracol-$2.txt s-$1-$2.txt | grep -c '^<') linii ale oracolului lipsă sau diferite, prima: $(diff s-oracol-$2.txt s-$1-$2.txt | grep -m1 '^>' | cut -c3-100)"; fi; }
echo "=== mediul privat: libhao.dylib = L10"
nou "$N" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)" = "$SN" ] || stop "libhao L10 în priv"
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (fără libhao.dylib), libhao.dylib = L10" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; sleep 1
T3=$(date "+%Y-%m-%d %H:%M:%S")
echo "=== 3: ACFUNCS (GG-ISS-068): actor distributed oaspete executat prin executeDistributedTarget nativ, față de oracolul nativ x86_64"
chmod +x d-x86_64 d-arm64-Onone d-arm64-O 2>/dev/null; codesign -s - -f d-x86_64 d-arm64-Onone d-arm64-O > /dev/null 2>&1
dr(){ local w=$1; local cmd=()
  case $w in oracol) cmd=(./d-x86_64);; inst) cmd=(env HAO_NO_AOT=1 /usr/libexec/hao -- "$W/d-arm64-Onone");; cand) cmd=(env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/d-arm64-Onone");;
    candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/d-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/d-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aotd" "$H" -- "$W/d-arm64-O");; esac
  t 120 "${cmd[@]}" < /dev/null > d-$w.raw 2> d-$w.err; echo $? > d-$w.rc; grep '^REZ' d-$w.raw > d-$w.txt; }
dst(){ local r; r=$(cat d-$1.rc); if [ "$r" = 0 ] && cmp -s d-oracol.txt d-$1.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 d-$1.txt | cut -c5-120)"; fi; }
dr oracol; sed 's/^/    oracol /' d-oracol.txt
[ "$(grep -c . d-oracol.txt)" = 7 ] && grep -q '^REZ 1 salut Golden 7$' d-oracol.txt && grep -q '^REZ 6 eroare voita$' d-oracol.txt && grep -q '^REZ gata SFARSIT a1$' d-oracol.txt \
  && ok "oracolul nativ x86_64 ACFUNCS: 7 linii REZ, încheiat curat" || stop "oracolul nativ ACFUNCS nu s-a încheiat curat ($(sig "$(cat d-oracol.rc)"), $(head -2 d-oracol.txt | tr '\n' ' ' | cut -c1-160))"
dr inst; sed 's/^/    L9 instalat /' d-inst.txt | head -4
if grep -q 'ExecuteDistributedTargetError' d-inst.txt d-inst.raw d-inst.err 2>/dev/null; then ok "martorul: HAO instalat (L9) reproduce defectul ISS-068 (ExecuteDistributedTargetError)"
elif [ "$(dst inst)" = "=" ]; then ko "martorul NU reproduce: HAO instalat (L9) dă deja rezultatul oracolului (proba nu exercită defectul)"
else inf "martorul pe L9: altă eroare decât cea așteptată: $(dst inst); stderr: $(head -2 d-inst.err | tr '\n' ' ' | cut -c1-160)"; fi
AF=0
for m in cand candO interp; do dr $m; e=$(dst $m); [ "$e" = "=" ] && ok "ACFUNCS $m = oracolul (7 linii REZ)" || { AF=1; ko "ACFUNCS $m: $e"; diff d-oracol.txt d-$m.txt | head -6 | cut -c1-160 | sed 's/^/    /'; head -3 d-$m.err | cut -c1-200 | sed 's/^/    stderr: /'; }; done
grep -q "swift acfuncs: bound libswiftDistributed's swift_findAccessibleFunction import (1 slot" d-cand.err && ok "L10 a legat importul swift_findAccessibleFunction al lui libswiftDistributed (1 slot)" || { AF=1; ko "L10 nu a raportat legarea: $(grep -m1 'swift acfuncs' d-cand.err | cut -c1-200)"; }
mkdir -m 700 aotd; lung 900 "AOT privat ACFUNCS" "$H" --aot --cache "$W/aotd" "$W/d-arm64-O" > aotd.log 2>&1; na=$(find aotd -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then dr aot; e=$(dst aot); [ "$e" = "=" ] && ok "ACFUNCS AOT privat ($na fișiere) = oracolul" || { AF=1; ko "ACFUNCS AOT privat: $e"; }; else inf "AOT privat ACFUNCS fără cache: $(tail -1 aotd.log | cut -c1-120)"; fi
echo "GG_L10_ACF=$([ $AF = 0 ] && echo PASS || echo FAIL)"
echo "=== 4: ERRBOX (AirDrop), pe L10: (any Error)?? făcut de cod generic nativ, față de oracolul nativ x86_64"
er(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./e-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-Onone");; candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-O");;
    interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/e-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aote" "$H" -- "$W/e-arm64-O");; esac
  t 180 "${cmd[@]}" "$@" < /dev/null > e-$w-$k.raw 2>&1; echo $? > e-$w-$k.rc; grep '^REZ' e-$w-$k.raw > e-$w-$k.txt; }
est(){ local r; r=$(cat e-$1-$2.rc); if [ "$r" = 0 ] && cmp -s e-oracol-$2.txt e-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 e-$1-$2.txt | cut -c5-90)"; fi; }
er oracol m; grep -q 'REZ gata viu=.* SFARSIT' e-oracol-m.txt || stop "oracolul nativ errnil nu s-a încheiat curat"
grep -q 'INF raw next(): first=0 end=2' e-oracol-m.raw && ok "nativ x86_64: next() la sfârșit scrie nil-ul exterior 2" || inf "nativ raw: $(grep 'INF raw' e-oracol-m.raw)"
for m in cand candO interp; do er $m m; [ "$(est $m m)" = "=" ] && ok "errnil $m = nativ ($(grep -c . e-oracol-m.txt) linii REZ)" || { ko "errnil $m: $(est $m m)"; diff e-oracol-m.txt e-$m-m.txt | head -6 | sed 's/^/    /'; }; done
grep -q 'INF raw next(): first=0 end=1' e-cand-m.raw && ok "candidat: nil-ul exterior ajunge la codul arm64 ca 1" || ko "candidat raw: $(grep 'INF raw' e-cand-m.raw)"
mkdir -m 700 aote; lung 900 "AOT privat errnil" "$H" --aot --cache "$W/aote" "$W/e-arm64-O" > aote.log 2>&1; na=$(find aote -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then er aot m; [ "$(est aot m)" = "=" ] && ok "errnil AOT privat ($na fișiere) = nativ" || ko "errnil AOT privat: $(est aot m)"; else inf "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi
echo "=== 5: GENRES rev. 4 și 07, pe L10"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");; esac
  t 600 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC
grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul nativ GENRES nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "GENRES $1/$2 = nativ ($(grep -c . o-oracol-$2.txt) linii)" || ko "GENRES $1/$2: $(st $1 $2)"; done
mkdir -m 700 aot; lung 900 "AOT privat GENRES" "$H" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ" || ko "GENRES AOT privat: $(st aot all)"; else inf "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > sb.c
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > sl.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains sl.c -o sl-arm < /dev/null > cc1.log 2>&1
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn sb.c -o sb-arm < /dev/null > cc2.log 2>&1
codesign -s - -f sl-arm sb-arm 2>/dev/null
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl.out 2> sl.err; echo $? > sl.rc
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sb-arm" < /dev/null > sb.out 2> sb.err
[ "$(cat sl.out)" = GG-C-OK ] && [ "$(cat sl.rc)" = 0 ] && ! grep -q 'dyld_stub_binder' sl.err && ok "07: fără linia dyld_stub_binder, programul rulează" || ko "07: rc $(cat sl.rc), stderr: $(head -2 sl.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb.err && [ "$(cat sb.out)" = GG-C-OK ] && ok "07: un import cu adevărat lipsă e în continuare raportat" || inf "07 import lipsă: [$(head -1 sb.err | cut -c1-100)]"
echo "=== 6: USDZ, pe L10: martorul r4, testele alias și dlopen (ca D din R12)"
for tst in alias dlopen; do
  t 180 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?
  r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}'); dup=$(grep -c 'USD world: NATIVE copy of' m-$tst.err)
  grep -E '^GG_M (alias rezumat|dlopen copia|dlopen modul)' m-$tst.out | cut -c1-200 | sed 's/^/    /'
  [ "$r" = PASS ] && [ "$dup" = 0 ] && ok "martor $tst: PASS, 0 copii native după decizie ($(sig $rc))" || ko "martor $tst: ${r:-fără rezultat} ($(sig $rc)), copii native $dup"; done
[ "$(grep -c 'aceeași copie: da' m-alias.out)" -ge 6 ] && [ "$(grep -c 'aceeași copie: NU' m-alias.out)" = 0 ] && ok "alias: aceeași copie pe toate cele 6 căi (ModelIO, SceneKit, CoreUSDEdit × forma scurtă, Versions/Current)" || ko "alias: $(grep -c 'aceeași copie: da' m-alias.out) da / $(grep -c 'aceeași copie: NU' m-alias.out) NU"
for tst in dlsym-dep dlsym-real; do x=""; xn=""; [ $tst = dlsym-dep ] && { x="$W/dl-arm64"; xn="$W/dl-x86_64"; }
  t 120 "$W/martor-x86_64" $tst ${xn:+"$xn"} < /dev/null > n-$tst.out 2> n-$tst.err; rn=$(grep -m1 -o '^GG_M END .*' n-$tst.out | awk '{print $4}')
  t 180 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/martor-arm64" $tst ${x:+"$x"} < /dev/null > m-$tst.out 2> m-$tst.err; rc=$?
  r=$(grep -m1 -o '^GG_M END .*' m-$tst.out | awk '{print $4}')
  grep -E '^GG_M (dlsym|dep|real)' m-$tst.out | head -4 | cut -c1-200 | sed 's/^/    /'
  [ "$r" = PASS ] && [ "$rn" = PASS ] && ok "martor $tst: PASS ca nativul ($(sig $rc); patch-ul 18)" || ko "martor $tst: oaspete ${r:-fără rezultat} ($(sig $rc)), nativ ${rn:-fără rezultat}"; done
echo "=== 7: STACKWORDS pe L10: aceleași apeluri = oracolul nativ x86_64 (reparația L4 rămâne)"
sw oracol all; for k in $SC; do sw oracol $k $k; done
grep -q 'REZ gata SFARSIT' s-oracol-all.txt && grep -q 'REZ ints a39=2443' s-oracol-all.txt && [ "$(grep -c . s-oracol-all.txt)" = 71 ] || stop "oracolul nativ STACKWORDS nu s-a încheiat curat ($(grep -c . s-oracol-all.txt) linii REZ, $(sig "$(cat s-oracol-all.rc)"))"
ok "oracolul nativ x86_64 STACKWORDS: 71 linii REZ, încheiat curat"
for k in $SC; do sw cand $k $k; e=$(sst cand $k); [ "$e" = "=" ] && ok "STACKWORDS $k (Onone) = nativ ($(grep -c . s-oracol-$k.txt) linii REZ)" || { ko "STACKWORDS $k (Onone): $e"; diff s-oracol-$k.txt s-cand-$k.txt | head -4 | cut -c1-140 | sed 's/^/    /'
  t 90 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/s-arm64-Onone" $k < /dev/null 2>&1 | grep -E 'call-site layout|packed stack arguments' | grep -v -E 'callee (read|not readable), 0 slots' | head -6 | cut -c1-220 | sed 's/^/    diag: /'; }; done
for m in candO interp; do sw $m all; e=$(sst $m all); [ "$e" = "=" ] && ok "STACKWORDS $m, toate 4 cazurile = nativ (71 linii REZ)" || { ko "STACKWORDS $m: $e"; diff s-oracol-all.txt s-$m-all.txt | head -4 | cut -c1-140 | sed 's/^/    /'; }; done
mkdir -m 700 aots; lung 900 "AOT privat STACKWORDS" "$H" --aot --cache "$W/aots" "$W/s-arm64-O" > aots.log 2>&1; na=$(find aots -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then sw aot all; e=$(sst aot all); [ "$e" = "=" ] && ok "STACKWORDS AOT privat ($na fișiere) = nativ" || ko "STACKWORDS AOT privat: $e"; else inf "AOT privat STACKWORDS fără cache: $(tail -1 aots.log | cut -c1-120)"; fi
echo "=== 8: jurnalul unificat, de la trecerea pe L10 (pasul 3)"
sleep 2; JS="$M/stackwords.txt"
log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_STACKWORDS"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -E 'GG_HAO_STACKWORDS r5 site=' > "$JS"
nsw=$(grep -c 'site=s-arm64-O' "$JS"); nal=$(grep -c . "$JS")
nOn=$(grep 'site=s-arm64-Onone+' "$JS" | grep -c -F 'native=$s7GGStack'); nO=$(grep 'site=s-arm64-O+' "$JS" | grep -c -F 'native=$s7GGStack')
[ "$nOn" -ge 1 ] && [ "$nO" -ge 1 ] && ok "GG_HAO_STACKWORDS r5 pe funcțiile GGStack: $nOn linii din clientul -Onone, $nO din clientul -O (copia lărgită peste 16 cuvinte)" || ko "GG_HAO_STACKWORDS r5 pe funcțiile GGStack: $nOn linii -Onone, $nO linii -O (trebuie cel puțin una în fiecare)"
grep -F 'native=$s7GGStack' "$JS" | head -6 | sed -E 's/.*(GG_HAO_STACKWORDS)/\1/' | cut -c1-240 | sed 's/^/    /'
[ $((nal-nsw)) = 0 ] || { inf "alte $((nal-nsw)) linii GG_HAO_STACKWORDS în probele de regresie (lărgiri în ERRBOX/GENRES/USDZ):"; grep -v 'site=s-arm64-O' "$JS" | head -4 | sed -E 's/.*(GG_HAO_STACKWORDS)/\1/' | cut -c1-240 | sed 's/^/    /'; }
nf=$(log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c -E 'GG_HAO_PLANWORD (r2 )?site=')
[ "$nf" = 0 ] && ok "GG_HAO_PLANWORD: 0 linii pe L10 (garda nu mai există) (ERRBOX, GENRES, 07, USDZ, STACKWORDS)" || { ko "GG_HAO_PLANWORD: $nf alarme în probe"; log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -E 'GG_HAO_PLANWORD (r2 )?site=' | head -4 | cut -c1-260 | sed 's/^/    /'; }
nm -gU "$N" | grep -q ' _hao_swift_stack_words$' && ok "STACKWORDS e în binar (_hao_swift_stack_words)" || ko "_hao_swift_stack_words lipsește din L10"
[ -z "$(strings -a "$N" | grep -E 'GG_HAO_PLANWORD|GG_HAO_LOWLIMIT')" ] && ok "binarul L10 nu mai conține GG_HAO_PLANWORD și GG_HAO_LOWLIMIT (fără resturi)" || ko "au rămas marcaje în binar: $(strings -a "$N" | grep -o -E 'GG_HAO_(PLANWORD|LOWLIMIT)[^ ]*' | sort -u | tr '\n' ' ')"
echo "=== 9: GG-ISS-071 MAINSTACK — un bloc citește stiva lui main după dispatch_main"
printf '%s\n' '#include <dispatch/dispatch.h>' '#include <stdio.h>' '#include <stdlib.h>' \
 'int main(void){ volatile long loc[64]; for (int i = 0; i < 64; i++) loc[i] = 1000 + i; volatile long *p = loc;' \
 '  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500 * NSEC_PER_MSEC), dispatch_get_global_queue(0, 0), ^{' \
 '    long s = 0; for (int i = 0; i < 64; i++) s += p[i]; printf("GG-MSTACK sum=%ld %s\n", s, s == 66016 ? "OK" : "BAD"); fflush(stdout); exit(s == 66016 ? 0 : 3); });' \
 '  dispatch_main(); }' > ms.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 ms.c -o ms-arm < /dev/null > ms1.log 2>&1 && t 120 $CC -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=11.0 ms.c -o ms-x86 < /dev/null >> ms1.log 2>&1 && codesign -s - -f ms-arm ms-x86 > /dev/null 2>&1 || { head -4 ms1.log; stop "programul MAINSTACK nu se compilează"; }
t 30 ./ms-x86 < /dev/null > ms-n.out 2>&1; rn=$?
t 30 env HAO_NO_AOT=1 /usr/libexec/hao -- "$W/ms-arm" < /dev/null > ms-i.out 2>&1; ri=$?
t 30 env HAO_NO_AOT=1 "$H" -- "$W/ms-arm" < /dev/null > ms-c.out 2>&1; rc=$?
t 30 env HAO_NO_AOT=1 "$H" --interp -- "$W/ms-arm" < /dev/null > ms-p.out 2>&1; rp=$?
grep -q 'GG-MSTACK sum=66016 OK' ms-n.out && [ $rn = 0 ] && ok "oracol nativ x86_64: GG-MSTACK OK" || stop "oracolul nativ MAINSTACK: $(sig $rn) $(head -1 ms-n.out)"
grep -q 'GG-MSTACK sum=66016 OK' ms-i.out && [ $ri = 0 ] && inf "HAO instalat (L9): tot OK — martorul NU reproduce ($(sig $ri))" || inf "HAO instalat (L9) = martorul defectului: $(sig $ri), $(grep -m1 -E 'host fault|GG-MSTACK' ms-i.out | cut -c1-160)"
grep -q 'GG-MSTACK sum=66016 OK' ms-c.out && [ $rc = 0 ] && ok "L10 (JIT): GG-MSTACK OK, stiva lui main citită după dispatch_main" || ko "L10 (JIT): $(sig $rc), $(grep -m1 -E 'host fault|GG-MSTACK' ms-c.out | cut -c1-160)"
grep -q 'GG-MSTACK sum=66016 OK' ms-p.out && [ $rp = 0 ] && ok "L10 (interpretor): GG-MSTACK OK" || ko "L10 (interpretor): $(sig $rp), $(grep -m1 -E 'host fault|GG-MSTACK' ms-p.out | cut -c1-160)"
t 12 env HAO_NO_AOT=1 "$H" -- /usr/bin/log stream --style compact --predicate 'process == "kernel"' < /dev/null > ls-c.out 2> ls-c.err; rl=$?
if grep -q 'host fault' ls-c.err; then ko "log stream pe L10 cade tot: $(grep -m1 'host fault' ls-c.err | cut -c1-160)"; else inf "log stream pe L10 (hao-r privat, 12 s): $(sig $rl), $(grep -c . ls-c.out) linii, fără host fault; stderr: $(head -1 ls-c.err | cut -c1-120)"; fi
echo "=== 10: GG-HAO-XPC-USERSESSION r2 în binar (codul lui 28 neschimbat; comportamentul ca root dovedit pe L9: L9-XUS-Root PASS 27/27)"
[ "$(otool -l "$N" | grep -c 'sectname __interpose')" -ge 1 ] && ok "L10 are secțiunea __interpose (interpunerea la nivelul procesului)" || ko "L10 nu are secțiunea __interpose"
mi=""; for s in xpc_connection_create_mach_service xpc_connection_activate xpc_connection_resume xpc_connection_suspend xpc_connection_cancel xpc_connection_set_privileged xpc_connection_set_target_uid xpc_connection_get_name xpc_retain xpc_release bootstrap_look_up; do nm -u "$N" | grep -q -x "_$s" || mi="$mi $s"; done
[ -z "$mi" ] && ok "L10 importă cele 11 funcții libxpc/bootstrap ale lui 28 r2 (din libSystem, fără dependențe noi)" || ko "L10: importuri lipsă:$mi"
nm -u "$N" | grep -q -x '_xpc_connection_set_target_user_session_uid' && ko "L10 importă xpc_connection_set_target_user_session_uid (r1: oprește procesul pe macOS)" || ok "L10 nu folosește xpc_connection_set_target_user_session_uid (funcția care oprea procesele în r1)"
[ "$(strings -a "$N" | grep -c 'GG-HAO-XPC-USERSESSION')" -ge 1 ] && ok "marcajul de jurnal GG-HAO-XPC-USERSESSION e în L10" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește"
nm -gU "$N" | grep -q '_hao_xpc_us_' && ko "funcții hao_xpc_us_* exportate (trebuie ascunse)" || ok "funcțiile hao_xpc_us_* nu sunt exportate"
cp "$M/L10-candidat.txt" "$M/L10-candidat.keep" 2>/dev/null
fin
REMOTE
LB="$D/build/libhao-L10.dylib"; LOK=0
if "${SCP[@]}" "$TARGET:Developer/GG-L10/libhao-L10.dylib" "$LB" 2>/dev/null && "${SCP[@]}" "$TARGET:Developer/GG-L10/L10-candidat.txt" "$D/build/L10-candidat.txt" 2>/dev/null; then
  LOK=1
  echo "libhao L10 pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) (+ build/L10-candidat.txt)"
  "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L10"; [ -e "$HOME/Developer/GG-L10" ] && echo "ATENȚIE: a rămas GG-L10" || echo "ZERO LEFTOVERS pe MacBook"'
elif "${SSH[@]}" '[ -f "$HOME/Developer/GG-L10/libhao-L10.dylib" ]'; then echo "INFO libhao L10 nu a venit pe iMac (copierea a eșuat); rămâne pe MacBook în ~/Developer/GG-L10"
else echo "INFO compilarea nu a produs libhao L10 (vezi pașii de mai sus)"; "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L10"; [ -e "$HOME/Developer/GG-L10" ] && echo "ATENȚIE: a rămas GG-L10" || echo "ZERO LEFTOVERS pe MacBook"'; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -rf "$FB"
echo "GG_L10_CONSTRUIRE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
V=$(grep -m1 -o 'GG_L10_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2); A=$(grep -m1 -o 'GG_L10_ACF=[A-Z]*' "$OUT" | cut -d= -f2)
F=FAIL; [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && F=PASS
echo; echo "Raport: $OUT"; echo "Probă privată (ACFUNCS + regresii): ${V:-FAIL}; ACFUNCS: ${A:-FAIL}"; echo "GG_L10_CONSTRUIRE=$F"
