#!/bin/bash
# GG-L13-Construire r1 (15.12.2026; GG-ISS-053, GG-ISS-080; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Derivată din GG-L12-Construire r1 (f1facb68, PASS 120/0 la 14.12 23:49) prin mk-L13.py: aceleași regresii, aceeași construcție, baza mutată
#   cu o treaptă (candidatul L13, referința instalată L12 din S17).
# CANDIDATUL libhao L13 = L12 instalat în S17 (ddf1cae9; arborele adfdfbc4) + patru reparații HAO, pentru toate procesele:
#   34 GG-HAO-CODE-BUDGET r1 (8662d157; GG-ISS-053): sub o limită de memorie, când amprenta ajunge la o rezervă de limită (1/8, cel puțin
#      1,5 MB), codul nou se oprește ca la cache plin și restul rulează prin interpretor; fără limită nu se schimbă nimic.
#   35 GG-HAO-AOT-GUEST-INDEX r2 (4aedf287; GG-ISS-053): formatul AOT v11 aduce indexul blocurilor în ordinea adreselor oaspete în fișier,
#      verificat la încărcare; cache-ul leneș nu mai alocă și nu mai sortează indexul în fiecare proces. r2 = r1 + patru unelte HAO lăsate pe v10.
#   36 GG-HAO-USD-TABLES-RELEASE r1 (b0aabacd; GG-ISS-053): tabelele închiderii USD stau în memorie anonimă și se eliberează după decizie.
#   37 GG-HAO-AOT-NAME-GUESTID r1 (7167ac8e; GG-ISS-080): un program care are LC_UUID-ul altui program, cu alte comenzi de încărcare
#      (VoiceOver Utility și copia din VoiceOverUtilityCacheBuilder), primește <uuid>-<guest_id>.aot; numele se alege sub blocarea dosarului.
#   W^X, verificările cache-ului și modelul de securitate AOT nu se schimbă (PATCH-30 MAPPED-ADMIT rămâne neaprobat și în afara lui L13).
# Pași: 0 intrări (27 de patch-uri fixate; fixture-urile compilate pe iMac, plus NUME: două programe cu același LC_UUID);
#   1 arborele (= L12 adfdfbc4) + 34 + 35 r2 + 36 + 37, compilarea L13, hao-r privat (protejat), hao-o (L13) și hao-o12 (L12) deschise;
#   2 față de L12 instalat (exporturi identice, mesajele lui 34, 35, 37 în binar); T modul lansatoarelor; 3–10 regresiile pe L13;
#   11 AOTBURST pe L13 (cache v11); 12 DSC (= L12, închiderea USD neschimbată); 13 MEMORIA fără regres (36);
#   13b MEMLAZY: același program cu cache AOT leneș pe L12 și pe L13 (v10 față de v11), amprenta din vmmap, de două ori fiecare;
#   13c NUME (37): fixture-ul pe L12 (martor: coliziunea există) și pe L13 (ambele cache-uri valabile, în ambele ordini și în paralel),
#       apoi VoiceOver Utility real, cele două copii generate în paralel într-un dosar privat;
#   14 REFUZURI (31 și 33) și BUGET (34), în construcția de test TEST_SWITCHES (HAO_AOT_LIMIT_KB ține locul limitei; nu se livrează).
# Pe MacBook uneltele de dezvoltare pot fi shim-uri: comanda nu pornește acolo otool, nm sau strings (cititorul Mach-O e mo.pl, în perl).
# Rezultat: GG-ETAPA2/build/libhao-L13.dylib + GG-ETAPA2/build/L13-candidat.txt. Raport: GG-ETAPA2/rapoarte/L13-Construire-<ora>.txt.
# Nimic nu se instalează: L13 intră în sistem doar printr-o tranzacție S18 separată (cu cache-urile AOT refăcute), cu acordul proprietarului.
# Linia finală: GG_L13=PASS|FAIL (regresii, ACFUNCS, WX, DSC, MEMLAZY, NUME și BUGET PASS).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; L="$D/libhao"; U="$D/usdz"; AD="$G/GG-AIRDROP-R1"; GB="$AD/GENRES-BARE-r1"; EB="$AD/ERRBOX-XI-r1"; SF="$D/l4/fixture"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/build" "$D/l13" "$D/_to_delete"; OUT="$D/rapoarte/L13-Construire-$S.txt"; CP="/tmp/gg-l13-%C"; FB="$D/l13/fx-$S"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; PM="$U/r13/gg_usd_martor.cpp"; PL="$U/r13/gg_dlsym_libs.c"; CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib
PATCHES="06=$GB/06-GENRES-BARE-r1.patch=62e038eb 07=$GB/07-STUB-BINDER-QUIET-r1.patch=44704b34 08=$L/08-CXXSTR-VEC-r1.patch=14ca3a53 09=$L/09-CXX-TYPEINFO-r1.patch=d5cf2fdd 10=$L/10-USD-GUEST-r4.patch=1e4488cd 11=$L/11-SWIFT-LAYOUT-STATE-r1.patch=56a6c236 12=$L/12-OBJC-DATA-MASK-r1.patch=cedcc836 13=$L/13-DYLD-IMAGE-NOTIFY-r1.patch=4a451966 14=$L/14-OBJC-BATCH-PREPARE-r1.patch=063f1b6f 15=$L/15-DSC-TLV-TEMPLATE-r2.patch=f24f92db 16=$L/16-GUEST-DLOPEN-PLACEMENT-r2.patch=1d8d7acc 17=$EB/08-ERRBOX-XI-r1.patch=597a63fb 18=$L/18-GUEST-DLSYM-DEPENDENTS-r1.patch=e491740a 19=$L/19-DSC-A64-PAC-DECODE-r1.patch=62c550ec 20=$L/20-OBJC-SEL-BOUNDARY-r1.patch=01768c08 21=$L/21-OBJC-IMP-EMPTY-TYPES-r1.patch=f8466977 26=$L/26-HAO-STACKWORDS-L1-r1.patch=59b5d58f 27=$G/GG-S11/libhao/27-HAO-MAINSTACK-KEEP-r1.patch=b4b33ecd 28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d 29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88 31=$G/GG-S16/libhao/31-HAO-WX-PAGEONCE-r1.patch=ead91ab7 32=$G/GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch=b3771928 33=$G/GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch=bc16e356 34=$G/GG-S18/libhao/34-GG-HAO-CODE-BUDGET-r1.patch=8662d157 35=$G/GG-S18/libhao/35-GG-HAO-AOT-GUEST-INDEX-r2.patch=4aedf287 36=$G/GG-S18/libhao/36-GG-HAO-USD-TABLES-RELEASE-r1.patch=b0aabacd 37=$G/GG-S18/libhao/37-GG-HAO-AOT-NAME-GUESTID-r1.patch=7167ac8e"
pgrep -f "GG-L12-(Construire|AOT)\.command" > /dev/null && { echo "STOP: o comandă GG-L12 încă rulează pe iMac; pornește GG-L13-Construire după ce se termină"; exit 1; }
{
echo "GG_L13_CONSTRUIRE start $(date '+%F %T')"
echo "=== 0: intrări"
mkdir -p "$FB/in" "$FB/x86" "$FB/arm" "$FB/mc" "$FB/b" || { echo "STOP: $FB"; exit 1; }
for e in $PATCHES; do n=${e%%=*}; r=${e#*=}; f=${r%=*}; h=${r##*=}
  [ "$(shasum -a 256 "$f" 2>/dev/null | cut -c1-8)" = "$h" ] || { echo "STOP: $n ($f) lipsește sau nu are sha256 ${h}…"; exit 1; }
  cp "$f" "$FB/in/$n.patch" || { echo "STOP: copierea $n"; exit 1; }; done
echo "  27 de patch-uri fixate (06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21 26 27 28r2 29 31 32 33 34 35r2 36 37); scoase rămân: 22, 23 (PLANWORD-GUARD), 24 (înlocuit de 26), 25 (LOWLIMIT-LAZY), 28 r1 (oprește procesul); 30 (MAPPED-ADMIT r1) nu intră în L13 (neaprobat); 35 r1 înlocuit de r2"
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
cat > "$FB/mem.swift" <<'MEMEOF'
// GG-MEM fixture r1 (14.12.2026): un program oaspete mic, viu ~40 s, pentru măsurarea memoriei HAO (heap, vmmap)
// pe libhao L10 instalat și pe L11 privat, în aceleași condiții (HAO_NO_AOT=1).
import Foundation

@main
struct Mem {
  static func main() {
    let d = Date()
    let s = (0..<64).map { "e\($0)" }.joined(separator: ",")
    print("GG-MEM pornit \(s.count)")
    fflush(stdout)
    Thread.sleep(forTimeInterval: 40)
    print("GG-MEM gata \(Int(Date().timeIntervalSince(d)))")
  }
}
MEMEOF
[ "$(shasum -a 256 "$FB/mem.swift" | cut -c1-8)" = 56215314 ] || { echo "STOP: fixture-ul MEM (mem.swift) nu are sha256 56215314"; exit 1; }
cat > "$FB/burst.pl" <<'BURSTEOF'
# GG-AOTBURST generator r2 (14.12.2026): aceleași programe ca tests/guest/aotburst.sh din hao-runtime (copy, chain, threads),
# scrise cu perl (python3 nu se folosește). perl burst.pl IEȘIRE.c N MOD [PAS]  → IEȘIRE.c + IEȘIRE.S; tipărește suma așteptată.
# r2 (GG-HAO-WX-VERIFY-ON-ENTRY, patch 33): modul sparse = N funcții ca în copy, din care se apelează doar fiecare a PAS-a
#   (implicit 400, cam una la 64 KB de cod tradus); cu un argument S programul scrie „GG-SPARSE pornit” și stă S secunde
#   (pentru vmmap), apoi „GG-SPARSE gata”. copy, chain și threads sunt neschimbate față de r1.
use strict; use warnings;
my ($out,$n,$mode,$step)=@ARGV; $step||=400; (my $asm=$out)=~s/\.c$/.S/;
open(my $A,'>',$asm) or die "$asm\n"; print $A ".text\n";
open(my $C,'>',$out) or die "$out\n";
if($mode eq 'chain' || $mode eq 'threads'){
  for my $k (0..$n-1){ print $A ".p2align 2\n.globl _f$k\n_f$k:\ncbz w0, 1f\nb _t$k\n1: ret\n" }
  for my $k (0..$n-1){ printf $A ".p2align 2\n.globl _t%d\n_t%d:\nadd w0, w0, #%d\nret\n",$k,$k,$k%4096 }
  print $C "#include <stdio.h>\n#include <pthread.h>\n#include <stdint.h>\n";
  print $C "unsigned f$_(unsigned), t$_(unsigned);\n" for 0..$n-1;
  for my $nm ('f','t'){ printf $C "unsigned (*const %sns[%d])(unsigned) = {%s};\n",$nm,$n,join(', ',map{"$nm$_"} 0..$n-1) }
  printf $C "static void *run(void *arg) { uintptr_t s=0; for (int k=0;k<%d;k++) s += fns[k](1); return (void *)s; }\n",$n if $mode eq 'threads';
  printf $C "int main(void) { unsigned s = 0; for (int k=0;k<%d;k++) s += fns[k](0); for (int k=0;k<%d;k++) s += tns[k](1); ",$n,$n;
  if($mode eq 'threads'){ print $C "pthread_t threads[4]; for (int j=0;j<4;j++) if (pthread_create(&threads[j],0,run,0)) return 2; for (int j=0;j<4;j++) { void *v; if (pthread_join(threads[j],&v)) return 3; s += (uintptr_t)v; } " }
  else { printf $C "for (int k=0;k<%d;k++) s += fns[k](1); ",$n }
  print $C "printf(\"sum=%u\\n\",s); return 0; }\n";
  my $s1=0; $s1+=1+$_%4096 for 0..$n-1;
  printf "sum=%u\n", (($mode eq 'threads') ? 5*$s1 : 2*$s1) & 0xffffffff;
} elsif($mode eq 'copy') {
  print $C "#include <stdio.h>\n";
  printf $C "__attribute__((noinline)) unsigned f%d(unsigned x) { return (x * %du) ^ (x >> %d); }\n",$_,2*$_+3,$_%13+1 for 0..$n-1;
  printf $C "unsigned (*const fns[%d])(unsigned) = {%s};\n",$n,join(', ',map{"f$_"} 0..$n-1);
  printf $C "int main(void) { unsigned s = 1; for (int k = 0; k < %d; k++) s = s * 31 + (unsigned)fns[k](s); printf(\"sum=%%u\\n\", s); return 0; }\n",$n;
  my $s=1; for my $k (0..$n-1){ my $f=(($s*(2*$k+3)) & 0xffffffff) ^ ($s >> ($k%13+1)); $s=(($s*31)+$f) & 0xffffffff } print "sum=$s\n";
} elsif($mode eq 'sparse') {
  print $C "#include <stdio.h>\n#include <stdlib.h>\n#include <unistd.h>\n";
  printf $C "__attribute__((noinline)) unsigned f%d(unsigned x) { return (x * %du) ^ (x >> %d); }\n",$_,2*$_+3,$_%13+1 for 0..$n-1;
  printf $C "unsigned (*const fns[%d])(unsigned) = {%s};\n",$n,join(', ',map{"f$_"} 0..$n-1);
  printf $C "int main(int argc, char **argv) { unsigned s = 1; for (int k = 0; k < %d; k += %d) s = s * 31 + (unsigned)fns[k](s); printf(\"sum=%%u\\n\", s); fflush(stdout);\n",$n,$step;
  print $C "  if (argc > 1) { printf(\"GG-SPARSE pornit\\n\"); fflush(stdout); sleep((unsigned)atoi(argv[1])); printf(\"GG-SPARSE gata\\n\"); fflush(stdout); }\n  return 0; }\n";
  my $s=1; for(my $k=0;$k<$n;$k+=$step){ my $f=(($s*(2*$k+3)) & 0xffffffff) ^ ($s >> ($k%13+1)); $s=(($s*31)+$f) & 0xffffffff } print "sum=$s\n";
} else { die "mod necunoscut $mode\n" }
BURSTEOF
[ "$(shasum -a 256 "$FB/burst.pl" | cut -c1-8)" = 1df3781b ] || { echo "STOP: generatorul AOTBURST (burst.pl r2) nu are sha256 1df3781b"; exit 1; }
echo "  fixture-ul MEM: mem.swift 56215314 (program oaspete viu ~40 s, pentru heap/vmmap); generatorul AOTBURST: burst.pl r2 1df3781b (copy, chain, threads ca r1 034405d0, verificat; nou: sparse)"
[ "$(shasum -a 256 "$PM" 2>/dev/null | cut -c1-8)" = 6fed174d ] || { echo "STOP: martorul r5 lipsește sau diferă"; exit 1; }
[ "$(shasum -a 256 "$PL" 2>/dev/null | cut -c1-8)" = 3bb44f68 ] || { echo "STOP: bibliotecile de test dlsym (r13/gg_dlsym_libs.c) lipsesc sau diferă"; exit 1; }
for f in "$GB/fixture/gg.swift" "$GB/fixture/c.swift" "$EB/fixture/errnil.swift"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; cp "$f" "$FB/"; done
[ "$(shasum -a 256 "$SF/stiva.swift" 2>/dev/null | cut -c1-8)" = 88266521 ] && [ "$(shasum -a 256 "$SF/stiva_c.swift" 2>/dev/null | cut -c1-8)" = a2e4bfee ] \
  && cp "$SF/stiva.swift" "$SF/stiva_c.swift" "$FB/" || { echo "STOP: fixture-ul STACKWORDS (l4/fixture/stiva.swift 88266521, stiva_c.swift a2e4bfee) lipsește sau diferă"; exit 1; }
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); RP=/Users/gg-user/Developer/GG-L13/t/lib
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
( cd "$FB" && for m in copy chain threads; do perl burst.pl "bu-$m.c" 2000 $m > "burst-$m.exp" || exit 1
    xcrun clang -arch arm64e -O1 -o "burst-$m.arm64e" "bu-$m.c" "bu-$m.S" || exit 1; done
  xcrun clang -arch x86_64 -O1 -o burst-copy.x86_64 bu-copy.c bu-copy.S && \
  "$SWI" -target arm64-apple-macos14.0 -sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc" -O -parse-as-library mem.swift -o mem-arm64 ) > "$FB/bu.log" 2>&1 \
  || { tail -6 "$FB/bu.log"; echo "STOP: fixture-urile AOTBURST/MEM nu s-au compilat"; exit 1; }
BO=$("$FB/burst-copy.x86_64" 2>&1 | head -1)
[ "$BO" = "$(cat "$FB/burst-copy.exp")" ] && [ "$BO" = sum=3783155484 ] && [ "$(cat "$FB/burst-chain.exp")" = sum=4002000 ] && [ "$(cat "$FB/burst-threads.exp")" = sum=10005000 ] \
  && echo "  AOTBURST compilat (copy, chain, threads; N=2000; arm64e -O1): oracolul copy x86_64 rulat pe iMac = suma calculată ($BO); chain și threads: sume calculate; MEM compilat (arm64 -O)" \
  || { echo "STOP: sumele AOTBURST diferă (oracolul copy: $BO; așteptat $(cat "$FB/burst-copy.exp"))"; exit 1; }
( cd "$FB" && perl burst.pl bu-sparse.c 24000 sparse 400 > burst-sparse.exp && xcrun clang -arch arm64e -O1 -o burst-sparse.arm64e bu-sparse.c bu-sparse.S \
  && xcrun clang -arch x86_64 -O1 -o burst-sparse.x86_64 bu-sparse.c bu-sparse.S ) > "$FB/bs.log" 2>&1 || { tail -6 "$FB/bs.log"; echo "STOP: fixture-ul SPARSE nu s-a compilat"; exit 1; }
BS=$("$FB/burst-sparse.x86_64" 2>&1 | head -1)
[ "$BS" = "$(cat "$FB/burst-sparse.exp")" ] && [ "$BS" = sum=392570472 ] && echo "  SPARSE compilat (24000 de funcții, apelată una din 400; arm64e -O1): oracolul x86_64 rulat pe iMac = suma calculată ($BS)" \
  || { echo "STOP: suma SPARSE diferă (oracolul: $BS; așteptat $(cat "$FB/burst-sparse.exp"), sum=392570472)"; exit 1; }
( cd "$FB" && xcrun clang -arch arm64e -O1 -Wl,-headerpad,0x1000 -o uu-a.arm64e bu-chain.c bu-chain.S && cp uu-a.arm64e uu-b.arm64e \
  && xcrun install_name_tool -add_rpath /usr/lib/gg-l13-nume uu-b.arm64e && codesign -f -s - uu-a.arm64e uu-b.arm64e ) > "$FB/uu.log" 2>&1 \
  || { tail -6 "$FB/uu.log"; echo "STOP: fixture-ul NUME nu s-a construit"; exit 1; }
uuo(){ otool -l "$1" | awk '$1 == "cmd" && $2 == "LC_UUID" {f=1} f && $1 == "uuid" {print $2; exit}'; }
UA=$(uuo "$FB/uu-a.arm64e"); UB=$(uuo "$FB/uu-b.arm64e"); RA=$(otool -l "$FB/uu-a.arm64e" | grep -c LC_RPATH); RB=$(otool -l "$FB/uu-b.arm64e" | grep -c LC_RPATH)
[ -n "$UA" ] && [ "$UA" = "$UB" ] && [ "$RA" = 0 ] && [ "$RB" = 1 ] && ! cmp -s "$FB/uu-a.arm64e" "$FB/uu-b.arm64e" \
  && echo "  NUME compilat (chain, arm64e -O1): uu-a și uu-b au același LC_UUID $UA, uu-b are un LC_RPATH în plus (alte comenzi de încărcare), semnate ad hoc" \
  || { echo "STOP: fixture-ul NUME nu are forma cerută (UUID $UA / $UB, LC_RPATH $RA / $RB)"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=180m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
echo "  fără sudo: L13 nu schimbă codul XPC al lui 28 r2 (testat ca root pe L9: L9-XUS-Root PASS 27/27); de aici merge singur, circa 70–100 de minute (două compilări: L13 și construcția de test; MEMLAZY circa 5 minute; NUME cu VoiceOver Utility circa 5 minute)"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L13"; mkdir -p "${HOME:?}/Developer/GG-L13/in/fx"' && \
"${SCP[@]}" "$FB/in/"*.patch "$TARGET:Developer/GG-L13/in/" && \
"${SCP[@]}" "$FB/d-x86_64" "$FB/d-arm64-Onone" "$FB/d-arm64-O" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$FB/libGGStack.dylib" "$FB/s-x86_64" "$FB/s-arm64-Onone" "$FB/s-arm64-O" "$B/martor-arm64" "$B/martor-x86_64" "$FB/mem-arm64" "$FB/burst-copy.arm64e" "$FB/burst-chain.arm64e" "$FB/burst-threads.arm64e" "$FB/burst-copy.x86_64" "$FB/burst-copy.exp" "$FB/burst-chain.exp" "$FB/burst-threads.exp" "$FB/burst-sparse.arm64e" "$FB/burst-sparse.exp" "$FB/uu-a.arm64e" "$FB/uu-b.arm64e" "$TARGET:Developer/GG-L13/in/fx/" && \
"${SCP[@]}" -r "$B/dl-arm64" "$B/dl-x86_64" "$B/gg-win" "$B/gg-cub.usdz" "$TARGET:Developer/GG-L13/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 10800; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-L13"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; PVT="$M/privt"; W="$M/t"; HL=/usr/lib/hao; KP="$M/keep"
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
  echo; echo "REZULTAT L13: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "GG_L13_VERDICT=$([ $FAIL = 0 ] && [ $PASS -gt 0 ] && echo PASS || echo FAIL)"; echo GG_L13_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
cat > "$M/mo.pl" <<'MOPLEOF'
# mo.pl — cititor Mach-O în perl (fără otool/nm/strings: pe MacBook acestea pot fi shim-uri ale instrumentelor de dezvoltare).
# perl mo.pl uuid|deps|exports|undef|sect NUME|count ȘIR  FIȘIER   (felia x86_64 a unui fișier fat)
use strict; use warnings;
my ($op,@a)=@ARGV; my $f=pop @a; my $arg=$a[0];
open(my $F,'<',$f) or die "nu pot citi $f\n"; binmode $F; local $/; my $b=<$F>; close $F;
if($op eq 'count'){ my $n=0; my $s=$arg; my $p=0; while(($p=index($b,$s,$p))>=0){$n++;$p+=length $s} print "$n\n"; exit 0 }
my $off=0; my ($m)=unpack('N',$b);
if($m==0xcafebabe||$m==0xcafebabf){ my $n=unpack('N',substr($b,4,4)); my $es=$m==0xcafebabf?32:20; $off=-1;
  for my $i(0..$n-1){ my $e=substr($b,8+$es*$i,$es); my ($c)=unpack('N',$e); if($c==0x01000007){ $off=$m==0xcafebabf?unpack('Q>',substr($e,8,8)):unpack('N',substr($e,8,4)); last } }
  die "fără felie x86_64\n" if $off<0 }
my ($mg,$ct,$cs,$ft,$nc,$sc)=unpack('V6',substr($b,$off,24)); die "nu e Mach-O 64\n" unless $mg==0xfeedfacf;
my $o=$off+32; my (@deps,$uuid,$symoff,$nsyms,$stroff,$exo,$exs,@sect);
for(1..$nc){ my ($cmd,$cl)=unpack('V2',substr($b,$o,8)); last if $cl<8;
  if($cmd==0x1b){ $uuid=uc join('-',map{unpack('H*',$_)} substr($b,$o+8,4),substr($b,$o+12,2),substr($b,$o+14,2),substr($b,$o+16,2),substr($b,$o+18,6)) }
  elsif($cmd==0xc||$cmd==0x80000018||$cmd==0x8000001f||$cmd==0x80000023){ my $no=unpack('V',substr($b,$o+8,4)); push @deps,unpack('Z*',substr($b,$o+$no,$cl-$no)) }
  elsif($cmd==0x2){ ($symoff,$nsyms,$stroff)=unpack('V3',substr($b,$o+8,12)) }
  elsif($cmd==0x80000033){ ($exo,$exs)=unpack('V2',substr($b,$o+8,8)) }
  elsif($cmd==0x80000022||$cmd==0x22){ my @v=unpack('V10',substr($b,$o+8,40)); if($v[9]){($exo,$exs)=($v[8],$v[9])} }
  elsif($cmd==0x19){ my $ns=unpack('V',substr($b,$o+64,4)); for my $j(0..$ns-1){ my $q=$o+72+80*$j; push @sect,[unpack('Z16',substr($b,$q+16,16)),unpack('Z16',substr($b,$q,16))] } }
  $o+=$cl }
if($op eq 'uuid'){ print(($uuid//''),"\n"); exit 0 }
if($op eq 'deps'){ print "$_\n" for sort @deps; exit 0 }
if($op eq 'sect'){ my $n=grep{$_->[1] eq $arg} @sect; print "$n\n"; exit 0 }
if($op eq 'undef'){ my @u; for my $i(0..$nsyms-1){ my ($sx,$ty,$se,$de,$va)=unpack('V C C v Q<',substr($b,$off+$symoff+16*$i,16)); next unless ($ty&0x0e)==0 && ($ty&1) && !($ty&0xe0); push @u,unpack('Z*',substr($b,$off+$stroff+$sx,4096)) } print "$_\n" for sort @u; exit 0 }
if($op eq 'exports'){ die "fără trie de exporturi\n" unless $exs; my $t=substr($b,$off+$exo,$exs); my @out;
  my $ul=sub{ my $p=shift; my ($r,$s)=(0,0); while(1){ my $c=ord substr($t,$$p++,1); $r|=($c&0x7f)<<$s; $s+=7; last unless $c&0x80 } $r };
  my @st=([0,'']); my %seen;
  while(@st){ my ($n,$pre)=@{pop @st}; next if $seen{$n}++; my $p=$n; my $ts=$ul->(\$p); push @out,$pre if $ts; $p+=$ts;
    my $cc=ord substr($t,$p++,1); for(1..$cc){ my $e=index($t,"\0",$p); my $lab=substr($t,$p,$e-$p); $p=$e+1; my $ch=$ul->(\$p); push @st,[$ch,$pre.$lab] } }
  print "$_\n" for sort @out; exit 0 }
die "operație necunoscută $op\n";
MOPLEOF
mo(){ perl "$M/mo.pl" "$@" < /dev/null; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else stop "lipsește toolchain-ul GoldenGate-XCRUN-R1 (selectorul de unelte de pe MacBook poate fi un shim și nu se pornește)"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
L0=$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1)
[ "$L0" = ddf1cae9c75783975b45d20f4563f4c1a0df84740714e48762036eed0d584e20 ] && ok "instalat = libhao L12 ddf1cae9 (S17; referința exporturilor, a cache-ului arm64e și a memoriei)" || stop "libhao instalat ${L0:0:16} nu e L12 ddf1cae9"
[ "$(shasum -a 256 "$M/mo.pl" | cut -c1-8)" = f60cc6d4 ] && [ "$(mo uuid "$HL/libhao.dylib")" = 43C31318-2AC6-3590-9B55-A02C5EF267EE ] && [ "$(mo exports "$HL/libhao.dylib" | grep -c .)" = 897 ] \
  && ok "cititorul Mach-O perl (mo.pl f60cc6d4) citește L12 instalat: UUID 43C31318, 897 exporturi (ca raportul L12-Construire 14.12 23:49); otool, nm și strings nu se pornesc" || stop "cititorul Mach-O mo.pl nu citește corect L12 instalat"
echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (= L6 9c35a9bb) + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1 (= L11) + 33 WX-VERIFY-ON-ENTRY r1 (= L12) + 34 CODE-BUDGET r1 + 35 AOT-GUEST-INDEX r2 + 36 USD-TABLES-RELEASE r1 + 37 AOT-NAME-GUESTID r1"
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
for n in 31 32 33 34 35 36 37; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch $n a lăsat .rej/.orig"
  if [ $n = 31 ]; then [ "$(dig | cut -c1-8)" = 623ac83a ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = 9a63f3de ] && [ "$(shasum -a 256 src/swiftmeta.c | cut -c1-8)" = 8af9dd1f ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = d621c764 ] \
    && ok "+ 31 WX-PAGEONCE r1 = 623ac83a, jit.c 9a63f3de, swiftmeta.c 8af9dd1f, runtime.h d621c764 (verificat în VM pe arborele reconstruit)" || stop "digestul după 31 diferă de 623ac83a"
  elif [ $n = 32 ]; then [ "$(dig | cut -c1-8)" = 7f523c7e ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = bccc5548 ] && ok "+ 32 DSC-TABLES r1 = 7f523c7e (= arborele L11), dsc.c bccc5548" || stop "digestul după 32 diferă de 7f523c7e"
  elif [ $n = 33 ]; then [ "$(dig | cut -c1-8)" = adfdfbc4 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = e5f7dc68 ] && ok "+ 33 WX-VERIFY-ON-ENTRY r1 = adfdfbc4 (= arborele L12 instalat), jit.c e5f7dc68" || stop "digestul după 33 diferă de adfdfbc4"
  elif [ $n = 34 ]; then [ "$(dig | cut -c1-8)" = cd9207e3 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = b287d92d ] && ok "+ 34 CODE-BUDGET r1 = cd9207e3, jit.c b287d92d (singurul fișier schimbat; verificat în container)" || stop "digestul după 34 diferă de cd9207e3"
  elif [ $n = 35 ]; then [ "$(dig | cut -c1-8)" = 927f2693 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = c1bcff08 ] && [ "$(shasum -a 256 src/aot_policy.c | cut -c1-8)" = ce82af61 ] && [ "$(shasum -a 256 include/hao/aot.h | cut -c1-8)" = cec08eb6 ] && ok "+ 35 AOT-GUEST-INDEX r2 = 927f2693, jit.c c1bcff08, aot_policy.c ce82af61, aot.h cec08eb6 (15 fișiere; verificat în container)" || stop "digestul după 35 diferă de 927f2693"
  elif [ $n = 36 ]; then [ "$(dig | cut -c1-8)" = 310a803c ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = f0547a1d ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4ee044a0 ] && ok "+ 36 USD-TABLES-RELEASE r1 = 310a803c, dsc.c f0547a1d, runtime.c 4ee044a0 (verificat în container)" || stop "digestul după 36 diferă de 310a803c"
  else [ "$(dig | cut -c1-8)" = 6a73b999 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = f1430c73 ] && [ "$(shasum -a 256 tools/hao-install.py | cut -c1-8)" = 8db1d9c2 ] && ok "+ 37 AOT-NAME-GUESTID r1 = 6a73b999, jit.c f1430c73, hao-install.py 8db1d9c2 (6 fișiere; verificat în container)" || stop "digestul după 37 diferă de 6a73b999"; fi; done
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
$CC -arch x86_64 -mmacosx-version-min=27.0 "$M/spi.c" -o "$M/spi" < /dev/null > "$M/spi.log" 2>&1 && mo undef "$M/spi" | grep -q -x '_xpc_connection_set_target_uid' && mo undef "$M/spi" | grep -q -x '_xpc_connection_set_privileged' \
  && ok "SDK-ul leagă funcțiile libxpc ale lui 28 r2 (xpc_connection_set_target_uid, xpc_connection_set_privileged), verificat înainte de compilare" || { head -5 "$M/spi.log"; stop "SDK-ul nu leagă funcțiile libxpc ale lui 28 r2 (nimic compilat)"; }
rm -f "$M/spi" "$M/spi.c" "$M/spi.log"
[ -z "$(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include)" ] && ok "sursa nu mai conține garda PLANWORD și nici LOWLIMIT" || stop "au rămas urme PLANWORD/LOWLIMIT: $(grep -rl -E 'hao_pw_|GG_HAO_PLANWORD|LOWLIMIT' src include | tr '\n' ' ')"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao L13" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-L13.log" 2>&1 || { grep -E 'error' "$M/make-L13.log" | head -8; stop "libhao L13 nu se compilează"; }
nw=$(grep -c -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L13.log"); nj=$(grep -c -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift|jit|swiftmeta|dsc|aot_policy)\.c:[0-9]+:[0-9]+: warning|(^|/)(runtime|aot)\.h:[0-9]+:[0-9]+: warning' "$M/make-L13.log")
[ "$nj" = 0 ] && ok "bridge.c, runtime.c, swiftcc.c, xpc_session.c, swift.c, jit.c, swiftmeta.c, dsc.c, aot_policy.c, runtime.h și aot.h fără avertismente (fișierele schimbate de 26, 27, 28, 29, 31, 32, 33, 34, 35, 36 și 37)" || ko "avertismente în fișierele schimbate: $(grep -m2 -E '(^|/)(bridge|runtime|swiftcc|xpc_session|swift|jit|swiftmeta|dsc)\.c:[0-9]+:[0-9]+: warning|(^|/)runtime\.h:[0-9]+:[0-9]+: warning' "$M/make-L13.log" | cut -c1-140 | tr '\n' ' ')"
[ "$nw" = 0 ] || inf "avertismente la compilare: $nw ($(grep -m2 -E '\.c:[0-9]+:[0-9]+: warning' "$M/make-L13.log" | cut -c1-120 | tr '\n' ' '))"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
PV12="$M/priv12"; mkdir -p "$PV12" && for e in "$HL"/*; do [ "${e##*/}" = aot ] && continue; cp -Rp "$e" "$PV12/" || stop "oglinda L12"; done; chmod -R go-w "$PV12"
rm -f build/hao; lung 1200 "compilare hao-o (lansator de test deschis, L13)" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV" build/hao > "$M/make-hao-o.log" 2>&1 && cp build/hao "$M/hao-o" || stop "hao-o"
rm -f build/hao; lung 1200 "compilare hao-o12 (lansator de test deschis, L12)" make CC="$CC" B=build HAO_LIBDIR="$PV12" FRONT_LD="-Wl,-rpath,$PV12" build/hao > "$M/make-hao-o12.log" 2>&1 && cp build/hao "$M/hao-o12" || stop "hao-o12"
[ "$(mo sect __restrict "$M/hao-r")" -ge 1 ] && [ "$(mo sect __restrict "$M/hao-o")" = 0 ] && [ "$(mo sect __restrict "$M/hao-o12")" = 0 ] && ok "hao-r are __RESTRICT (ca lansatorul de bază); hao-o și hao-o12 nu (lansatoare de test, nu se livrează)" || stop "segmentul __RESTRICT al lansatoarelor nu e cel așteptat"
[ "$(shasum -a 256 "$PV12/libhao.dylib" | cut -c1-8)" = ddf1cae9 ] && ok "oglinda L12 (fără aot) are libhao L12 ddf1cae9" || stop "oglinda L12"
cp build/libhao.dylib "$M/libhao-L13.dylib" || stop "copierea L13"
echo "=== 2: față de libhao L12 instalat ddf1cae9"
N="$M/libhao-L13.dylib"; SN=$(shasum -a 256 "$N" | cut -d' ' -f1); UN=$(mo uuid "$N"); U0=$(mo uuid "$HL/libhao.dylib")
echo "  candidat L13: sha256 $SN, $(stat -f %z "$N") B, UUID $UN (instalat: $U0)"
[ "$SN" != "$L0" ] && ok "L13 e alt binar decât L12 instalat (sha256 ${SN:0:8})" || ko "L13 are același sha256 ca L12 instalat (34–37 nu au intrat)"
[ -n "$UN" ] && [ -n "$U0" ] && [ "$UN" != "$U0" ] && ok "LC_UUID nou (cache-urile AOT ale L12 devin învechite: S18 le reface cu L13, format v11)" || ko "LC_UUID lipsă sau egal cu cel instalat"
d0=$(mo deps "$HL/libhao.dylib" | tr '\n' ' '); d1=$(mo deps "$N" | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu L12 instalat" || ko "dependențe diferite: [$d1] față de [$d0]"
mo exports "$HL/libhao.dylib" > "$M/ex0.txt"; mo exports "$N" > "$M/ex1.txt"
rem=$(comm -23 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' '); add=$(comm -13 "$M/ex0.txt" "$M/ex1.txt" | tr '\n' ' ')
echo "  exporturi scoase: ${rem:-niciunul}"; echo "  exporturi noi (L_ADD pentru tranzacție): ${add:-niciunul}"
[ -z "${rem// /}" ] && [ -z "${add// /}" ] && ok "exporturi identice cu L12 instalat ($(comm -12 "$M/ex0.txt" "$M/ex1.txt" | wc -l | tr -d ' '))" || ko "exporturi diferite: scoase [$rem], noi [$add]"
mo exports "$N" | grep -q -E '_hao_find_accessible|_acf_' && ko "funcțiile lui 29 sunt exportate (trebuie să fie statice)" || ok "funcțiile lui 29 (hao_find_accessible, acf_*) nu sunt exportate"
[ "$(mo count 'swift acfuncs: %s' "$N")" -ge 1 ] && ok "mesajul de diagnostic al lui 29 e în binar" || ko "mesajul de diagnostic al lui 29 lipsește din binar"
mo exports "$N" | grep -q -x '_hao_wx_same' && ko "hao_wx_same (31) e exportată (trebuie ascunsă)" || ok "hao_wx_same (31) nu e exportată"
[ "$(mo count 'did not read back through the executable mapping' "$N")" -ge 1 ] && ok "mesajele refuzului W^X ale lui 31 sunt în binar" || ko "mesajele refuzului W^X ale lui 31 lipsesc din binar"
[ "$(mo count 'aot_lazy_late=' "$N")" -ge 1 ] && [ "$(mo count 'aot_lazy_late_refused=' "$N")" -ge 1 ] && ok "contoarele lui 33 (aot_lazy_late, aot_lazy_late_refused) sunt în binar" || ko "contoarele lui 33 lipsesc din binar"
[ "$(mo count 'code budget: footprint' "$N")" -ge 1 ] && [ "$(mo count 'GG_HAO_CODE_BUDGET r1 stop' "$N")" -ge 1 ] && ok "34: mesajul și linia de jurnal ale bugetului de cod sunt în binar" || ko "34: mesajele bugetului de cod lipsesc din binar"
[ "$(mo count 'guest index padding not zero' "$N")" -ge 1 ] && [ "$(mo count 'guest offsets not increasing' "$N")" -ge 1 ] && ok "35: verificările indexului v11 sunt în binar" || ko "35: verificările indexului v11 lipsesc din binar"
[ "$(mo count '%s-%016llx.%s' "$N")" -ge 1 ] && ok "37: numele <uuid>-<guest_id> e în binar" || ko "37: formatul numelui <uuid>-<guest_id> lipsește din binar"
[ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul de test HAO_WX_REFUSE nu e în L13" || ko "comutatorul de test HAO_WX_REFUSE e în L13 (trebuie doar în construcția de test)"
{ echo "GG_L13_LIBHAO_SHA256=$SN"; echo "GG_L13_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_L13_LIBHAO_UUID=$UN"; echo "GG_L13_L_ADD=$(printf '%s' "$add" | sed 's/ *$//')"; echo "GG_L13_L_REM=$(printf '%s' "$rem" | sed 's/ *$//')"
  echo "GG_L13_TREE=L12 adfdfbc4 + 34 CODE-BUDGET r1 8662d157 + 35 AOT-GUEST-INDEX r2 4aedf287 + 36 USD-TABLES-RELEASE r1 b0aabacd + 37 AOT-NAME-GUESTID r1 7167ac8e = 6a73b999"; } > "$M/L13-candidat.txt"
echo "=== mediul privat = oglinda /usr/lib/hao instalat (cu L12), apoi doar libhao.dylib = L13"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (cu libhao L12)" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; H="$M/hao-r"
rm -rf "$W"; mkdir -p "$W/lib" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/"* . && mv libGGGen.dylib libGGStack.dylib lib/ && codesign -s - -f lib/libGGGen.dylib lib/libGGStack.dylib c-x86_64 c-arm64 e-x86_64 e-arm64-Onone e-arm64-O s-x86_64 s-arm64-Onone s-arm64-O martor-arm64 martor-x86_64 >/dev/null 2>&1 && chmod +x martor-arm64 martor-x86_64 && cp -Rp "$M/in/dl-arm64" "$M/in/dl-x86_64" "$W/" || stop "fixture"
SC="ints strs mix cerere"
sw(){ local w=$1 k=$2; shift 2; local cmd=() lim=180
  case $w in oracol) cmd=(./s-x86_64);; l3) lim=90; cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-Onone");; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-Onone");;
    candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/s-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/s-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aots" "$HO" --stats -- "$W/s-arm64-O");; esac
  t $lim "${cmd[@]}" "$@" < /dev/null > s-$w-$k.raw 2>&1; echo $? > s-$w-$k.rc; grep '^REZ' s-$w-$k.raw > s-$w-$k.txt; }
sst(){ local r; r=$(cat s-$1-$2.rc); if [ "$r" = 0 ] && cmp -s s-oracol-$2.txt s-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), $(diff s-oracol-$2.txt s-$1-$2.txt | grep -c '^<') linii ale oracolului lipsă sau diferite, prima: $(diff s-oracol-$2.txt s-$1-$2.txt | grep -m1 '^>' | cut -c3-100)"; fi; }
echo "=== mediul privat: libhao.dylib = L13"
nou "$N" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)" = "$SN" ] || stop "libhao L13 în priv"
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (fără libhao.dylib), libhao.dylib = L13" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; sleep 1
HO="$M/hao-o"; HO12="$M/hao-o12"
num(){ printf '%s\n' "$2" | sed -n "s/.* $1=\([0-9]*\).*/\1/p" | head -1; }
aotv(){ local l b; grep -q 'ignored (' "$1" && { echo "ignorat: $(grep -m1 'ignored (' "$1" | cut -c1-100)"; return; }; l=$(grep '^hao-jit: aot_blocks=' "$1" | tail -1); b=$(num aot_blocks "$l"); [ -n "$b" ] && [ "$b" -gt 0 ] && echo "=$b" || echo "fără blocuri AOT (aot_blocks=${b:-?})"; }
echo "=== T: modul lansatoarelor (hao-r protejat, ca lansatorul instalat; hao-o și hao-o12 deschise, doar pentru test)"
chmod +x e-arm64-O; t 120 env HAO_NO_AOT=1 "$H" --stats "$W/e-arm64-O" < /dev/null > tr.out 2> tr.err; t 120 env HAO_NO_AOT=1 "$HO" --stats "$W/e-arm64-O" < /dev/null > to.out 2> to.err
t 120 env HAO_NO_AOT=1 "$HO12" --stats "$W/e-arm64-O" < /dev/null > to12.out 2> to12.err
grep -q 'ignored (guarded process)' tr.err && ! grep -q '^hao-jit: aot_blocks=' tr.err && ok "hao-r (cu __RESTRICT) e proces protejat: $(grep -m1 'ignored (' tr.err | cut -c1-80) (ca lansatorul instalat)" || inf "hao-r: [$(grep -m1 '^hao' tr.err | cut -c1-120)]"
for x in o o12; do f=to.err; [ $x = o12 ] && f=to12.err
  ! grep -q 'ignored (' $f && grep -q '^hao-jit: aot_blocks=' $f && ok "hao-$x e deschis: --stats onorat, nicio comandă ignorată" || { codesign -d --entitlements - "$M/hao-$x" 2>&1 | tail -4 | sed 's/^/    /'; stop "hao-$x nu e deschis: [$(grep -m1 -E 'ignored|^hao' $f | cut -c1-140)]"; }; done
T3=$(date "+%Y-%m-%d %H:%M:%S")
echo "=== 3: ACFUNCS (GG-ISS-068): actor distributed oaspete executat prin executeDistributedTarget nativ, față de oracolul nativ x86_64"
chmod +x d-x86_64 d-arm64-Onone d-arm64-O 2>/dev/null; codesign -s - -f d-x86_64 d-arm64-Onone d-arm64-O > /dev/null 2>&1
dr(){ local w=$1; local cmd=()
  case $w in oracol) cmd=(./d-x86_64);; inst) cmd=(env HAO_NO_AOT=1 /usr/libexec/hao -- "$W/d-arm64-Onone");; cand) cmd=(env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/d-arm64-Onone");;
    candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/d-arm64-O");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/d-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aotd" "$HO" --stats -- "$W/d-arm64-O");; esac
  t 120 "${cmd[@]}" < /dev/null > d-$w.raw 2> d-$w.err; echo $? > d-$w.rc; grep '^REZ' d-$w.raw > d-$w.txt; }
dst(){ local r; r=$(cat d-$1.rc); if [ "$r" = 0 ] && cmp -s d-oracol.txt d-$1.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 d-$1.txt | cut -c5-120)"; fi; }
dr oracol; sed 's/^/    oracol /' d-oracol.txt
[ "$(grep -c . d-oracol.txt)" = 7 ] && grep -q '^REZ 1 salut Golden 7$' d-oracol.txt && grep -q '^REZ 6 eroare voita$' d-oracol.txt && grep -q '^REZ gata SFARSIT a1$' d-oracol.txt \
  && ok "oracolul nativ x86_64 ACFUNCS: 7 linii REZ, încheiat curat" || stop "oracolul nativ ACFUNCS nu s-a încheiat curat ($(sig "$(cat d-oracol.rc)"), $(head -2 d-oracol.txt | tr '\n' ' ' | cut -c1-160))"
dr inst; sed 's/^/    L12 instalat /' d-inst.txt | head -4
if [ "$(dst inst)" = "=" ]; then ok "HAO instalat (L12) = oracolul ACFUNCS (reparația 29 din S12 activă; referința pentru L13)"
else inf "HAO instalat (L12) diferă de oracolul ACFUNCS: $(dst inst); stderr: $(head -2 d-inst.err | tr '\n' ' ' | cut -c1-160)"; fi
AF=0
for m in cand candO interp; do dr $m; e=$(dst $m); [ "$e" = "=" ] && ok "ACFUNCS $m = oracolul (7 linii REZ)" || { AF=1; ko "ACFUNCS $m: $e"; diff d-oracol.txt d-$m.txt | head -6 | cut -c1-160 | sed 's/^/    /'; head -3 d-$m.err | cut -c1-200 | sed 's/^/    stderr: /'; }; done
grep -q "swift acfuncs: bound libswiftDistributed's swift_findAccessibleFunction import (1 slot" d-cand.err && ok "L13 a legat importul swift_findAccessibleFunction al lui libswiftDistributed (1 slot)" || { AF=1; ko "L13 nu a raportat legarea: $(grep -m1 'swift acfuncs' d-cand.err | cut -c1-200)"; }
mkdir -m 700 aotd; lung 900 "AOT privat ACFUNCS" "$HO" --aot --cache "$W/aotd" "$W/d-arm64-O" > aotd.log 2>&1; na=$(find aotd -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then dr aot; e=$(dst aot); v=$(aotv d-aot.err); [ "$e" = "=" ] && [ "${v:0:1}" = "=" ] && ok "ACFUNCS AOT privat ($na fișiere) = oracolul, servit din cache (aot_blocks=${v#=})" || { AF=1; ko "ACFUNCS AOT privat: $e; cache: $v"; }; else AF=1; ko "AOT privat ACFUNCS fără cache: $(tail -1 aotd.log | cut -c1-120)"; fi
echo "GG_L13_ACF=$([ $AF = 0 ] && echo PASS || echo FAIL)"
echo "=== 4: ERRBOX (AirDrop), pe L13: (any Error)?? făcut de cod generic nativ, față de oracolul nativ x86_64"
er(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./e-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-Onone");; candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-O");;
    interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/e-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aote" "$HO" --stats -- "$W/e-arm64-O");; esac
  t 180 "${cmd[@]}" "$@" < /dev/null > e-$w-$k.raw 2>&1; echo $? > e-$w-$k.rc; grep '^REZ' e-$w-$k.raw > e-$w-$k.txt; }
est(){ local r; r=$(cat e-$1-$2.rc); if [ "$r" = 0 ] && cmp -s e-oracol-$2.txt e-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 e-$1-$2.txt | cut -c5-90)"; fi; }
er oracol m; grep -q 'REZ gata viu=.* SFARSIT' e-oracol-m.txt || stop "oracolul nativ errnil nu s-a încheiat curat"
grep -q 'INF raw next(): first=0 end=2' e-oracol-m.raw && ok "nativ x86_64: next() la sfârșit scrie nil-ul exterior 2" || inf "nativ raw: $(grep 'INF raw' e-oracol-m.raw)"
for m in cand candO interp; do er $m m; [ "$(est $m m)" = "=" ] && ok "errnil $m = nativ ($(grep -c . e-oracol-m.txt) linii REZ)" || { ko "errnil $m: $(est $m m)"; diff e-oracol-m.txt e-$m-m.txt | head -6 | sed 's/^/    /'; }; done
grep -q 'INF raw next(): first=0 end=1' e-cand-m.raw && ok "candidat: nil-ul exterior ajunge la codul arm64 ca 1" || ko "candidat raw: $(grep 'INF raw' e-cand-m.raw)"
mkdir -m 700 aote; lung 900 "AOT privat errnil" "$HO" --aot --cache "$W/aote" "$W/e-arm64-O" > aote.log 2>&1; na=$(find aote -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then er aot m; v=$(aotv e-aot-m.raw); [ "$(est aot m)" = "=" ] && [ "${v:0:1}" = "=" ] && ok "errnil AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "errnil AOT privat: $(est aot m); cache: $v"; else ko "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi
echo "=== 5: GENRES rev. 4 și 07, pe L13"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$HO" --stats -- "$F");; esac
  t 600 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC
grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul nativ GENRES nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "GENRES $1/$2 = nativ ($(grep -c . o-oracol-$2.txt) linii)" || ko "GENRES $1/$2: $(st $1 $2)"; done
mkdir -m 700 aot; lung 900 "AOT privat GENRES" "$HO" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then run aot all $ALL; v=$(aotv o-aot-all.raw); [ "$(st aot all)" = "=" ] && [ "${v:0:1}" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "GENRES AOT privat: $(st aot all); cache: $v"; else ko "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > sb.c
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > sl.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains sl.c -o sl-arm < /dev/null > cc1.log 2>&1
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn sb.c -o sb-arm < /dev/null > cc2.log 2>&1
codesign -s - -f sl-arm sb-arm 2>/dev/null
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl.out 2> sl.err; echo $? > sl.rc
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sb-arm" < /dev/null > sb.out 2> sb.err
[ "$(cat sl.out)" = GG-C-OK ] && [ "$(cat sl.rc)" = 0 ] && ! grep -q 'dyld_stub_binder' sl.err && ok "07: fără linia dyld_stub_binder, programul rulează" || ko "07: rc $(cat sl.rc), stderr: $(head -2 sl.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb.err && [ "$(cat sb.out)" = GG-C-OK ] && ok "07: un import cu adevărat lipsă e în continuare raportat" || inf "07 import lipsă: [$(head -1 sb.err | cut -c1-100)]"
echo "=== 6: USDZ, pe L13: martorul r4, testele alias și dlopen (ca D din R12)"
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
echo "=== 7: STACKWORDS pe L13: aceleași apeluri = oracolul nativ x86_64 (reparația L4 rămâne)"
sw oracol all; for k in $SC; do sw oracol $k $k; done
grep -q 'REZ gata SFARSIT' s-oracol-all.txt && grep -q 'REZ ints a39=2443' s-oracol-all.txt && [ "$(grep -c . s-oracol-all.txt)" = 71 ] || stop "oracolul nativ STACKWORDS nu s-a încheiat curat ($(grep -c . s-oracol-all.txt) linii REZ, $(sig "$(cat s-oracol-all.rc)"))"
ok "oracolul nativ x86_64 STACKWORDS: 71 linii REZ, încheiat curat"
for k in $SC; do sw cand $k $k; e=$(sst cand $k); [ "$e" = "=" ] && ok "STACKWORDS $k (Onone) = nativ ($(grep -c . s-oracol-$k.txt) linii REZ)" || { ko "STACKWORDS $k (Onone): $e"; diff s-oracol-$k.txt s-cand-$k.txt | head -4 | cut -c1-140 | sed 's/^/    /'
  t 90 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$H" -- "$W/s-arm64-Onone" $k < /dev/null 2>&1 | grep -E 'call-site layout|packed stack arguments' | grep -v -E 'callee (read|not readable), 0 slots' | head -6 | cut -c1-220 | sed 's/^/    diag: /'; }; done
for m in candO interp; do sw $m all; e=$(sst $m all); [ "$e" = "=" ] && ok "STACKWORDS $m, toate 4 cazurile = nativ (71 linii REZ)" || { ko "STACKWORDS $m: $e"; diff s-oracol-all.txt s-$m-all.txt | head -4 | cut -c1-140 | sed 's/^/    /'; }; done
mkdir -m 700 aots; lung 900 "AOT privat STACKWORDS" "$HO" --aot --cache "$W/aots" "$W/s-arm64-O" > aots.log 2>&1; na=$(find aots -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then sw aot all; e=$(sst aot all); v=$(aotv s-aot-all.raw); [ "$e" = "=" ] && [ "${v:0:1}" = "=" ] && ok "STACKWORDS AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "STACKWORDS AOT privat: $e; cache: $v"; else ko "AOT privat STACKWORDS fără cache: $(tail -1 aots.log | cut -c1-120)"; fi
echo "=== 8: jurnalul unificat, de la trecerea pe L13 (pasul 3)"
sleep 2; JS="$M/stackwords.txt"
log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_STACKWORDS"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -E 'GG_HAO_STACKWORDS r5 site=' > "$JS"
nsw=$(grep -c 'site=s-arm64-O' "$JS"); nal=$(grep -c . "$JS")
nOn=$(grep 'site=s-arm64-Onone+' "$JS" | grep -c -F 'native=$s7GGStack'); nO=$(grep 'site=s-arm64-O+' "$JS" | grep -c -F 'native=$s7GGStack')
[ "$nOn" -ge 1 ] && [ "$nO" -ge 1 ] && ok "GG_HAO_STACKWORDS r5 pe funcțiile GGStack: $nOn linii din clientul -Onone, $nO din clientul -O (copia lărgită peste 16 cuvinte)" || ko "GG_HAO_STACKWORDS r5 pe funcțiile GGStack: $nOn linii -Onone, $nO linii -O (trebuie cel puțin una în fiecare)"
grep -F 'native=$s7GGStack' "$JS" | head -6 | sed -E 's/.*(GG_HAO_STACKWORDS)/\1/' | cut -c1-240 | sed 's/^/    /'
[ $((nal-nsw)) = 0 ] || { inf "alte $((nal-nsw)) linii GG_HAO_STACKWORDS în probele de regresie (lărgiri în ERRBOX/GENRES/USDZ):"; grep -v 'site=s-arm64-O' "$JS" | head -4 | sed -E 's/.*(GG_HAO_STACKWORDS)/\1/' | cut -c1-240 | sed 's/^/    /'; }
nf=$(log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c -E 'GG_HAO_PLANWORD (r2 )?site=')
[ "$nf" = 0 ] && ok "GG_HAO_PLANWORD: 0 linii pe L13 (garda nu mai există) (ERRBOX, GENRES, 07, USDZ, STACKWORDS)" || { ko "GG_HAO_PLANWORD: $nf alarme în probe"; log show --start "$T3" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_PLANWORD"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -E 'GG_HAO_PLANWORD (r2 )?site=' | head -4 | cut -c1-260 | sed 's/^/    /'; }
mo exports "$N" | grep -q -x '_hao_swift_stack_words' && ok "STACKWORDS e în binar (_hao_swift_stack_words)" || ko "_hao_swift_stack_words lipsește din L13"
[ "$(mo count GG_HAO_PLANWORD "$N")" = 0 ] && [ "$(mo count GG_HAO_LOWLIMIT "$N")" = 0 ] && ok "binarul L13 nu conține GG_HAO_PLANWORD și GG_HAO_LOWLIMIT (fără resturi)" || ko "au rămas marcaje în binar: GG_HAO_PLANWORD $(mo count GG_HAO_PLANWORD "$N"), GG_HAO_LOWLIMIT $(mo count GG_HAO_LOWLIMIT "$N")"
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
grep -q 'GG-MSTACK sum=66016 OK' ms-i.out && [ $ri = 0 ] && inf "HAO instalat (L12): GG-MSTACK OK ($(sig $ri))" || inf "HAO instalat (L12) diferă: $(sig $ri), $(grep -m1 -E 'host fault|GG-MSTACK' ms-i.out | cut -c1-160)"
grep -q 'GG-MSTACK sum=66016 OK' ms-c.out && [ $rc = 0 ] && ok "L13 (JIT): GG-MSTACK OK, stiva lui main citită după dispatch_main" || ko "L13 (JIT): $(sig $rc), $(grep -m1 -E 'host fault|GG-MSTACK' ms-c.out | cut -c1-160)"
grep -q 'GG-MSTACK sum=66016 OK' ms-p.out && [ $rp = 0 ] && ok "L13 (interpretor): GG-MSTACK OK" || ko "L13 (interpretor): $(sig $rp), $(grep -m1 -E 'host fault|GG-MSTACK' ms-p.out | cut -c1-160)"
t 12 env HAO_NO_AOT=1 "$H" -- /usr/bin/log stream --style compact --predicate 'process == "kernel"' < /dev/null > ls-c.out 2> ls-c.err; rl=$?
if grep -q 'host fault' ls-c.err; then ko "log stream pe L13 cade tot: $(grep -m1 'host fault' ls-c.err | cut -c1-160)"; else inf "log stream pe L13 (hao-r privat, 12 s): $(sig $rl), $(grep -c . ls-c.out) linii, fără host fault; stderr: $(head -1 ls-c.err | cut -c1-120)"; fi
echo "=== 10: GG-HAO-XPC-USERSESSION r2 în binar (codul lui 28 neschimbat; comportamentul ca root dovedit pe L9: L9-XUS-Root PASS 27/27)"
[ "$(mo sect __interpose "$N")" -ge 1 ] && ok "L13 are secțiunea __interpose (interpunerea la nivelul procesului)" || ko "L13 nu are secțiunea __interpose"
mo undef "$N" > "$M/und.txt"; mi=""; for s in xpc_connection_create_mach_service xpc_connection_activate xpc_connection_resume xpc_connection_suspend xpc_connection_cancel xpc_connection_set_privileged xpc_connection_set_target_uid xpc_connection_get_name xpc_retain xpc_release bootstrap_look_up; do grep -q -x "_$s" "$M/und.txt" || mi="$mi $s"; done
[ -z "$mi" ] && ok "L13 importă cele 11 funcții libxpc/bootstrap ale lui 28 r2 (din libSystem, fără dependențe noi)" || ko "L13: importuri lipsă:$mi"
grep -q -x '_xpc_connection_set_target_user_session_uid' "$M/und.txt" && ko "L13 importă xpc_connection_set_target_user_session_uid (r1: oprește procesul pe macOS)" || ok "L13 nu folosește xpc_connection_set_target_user_session_uid (funcția care oprea procesele în r1)"
[ "$(mo count 'GG-HAO-XPC-USERSESSION' "$N")" -ge 1 ] && ok "marcajul de jurnal GG-HAO-XPC-USERSESSION e în L13" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește"
mo exports "$N" | grep -q '_hao_xpc_us_' && ko "funcții hao_xpc_us_* exportate (trebuie ascunse)" || ok "funcțiile hao_xpc_us_* nu sunt exportate"
real_tool(){ local c=$1 L; [ -x "$c" ] && [ -f "$c" ] || return 1; [ -f /usr/bin/otool ] && [ "$c" != /usr/bin/otool ] && cmp -s "$c" /usr/bin/otool && return 1
  L=$(mo deps "$c" 2>/dev/null) || return 1; [ -n "$(printf '%s\n' "$L" | grep -v -E 'libxcselect|libSystem' | grep .)" ]; }
echo "=== 11: AOTBURST pe L13 (GG-ISS-053, patch 31, 33 și 35: cache v11): 2000 de funcții mici din cache AOT leneș și prin JIT; ieșirea = oracolul, nicio pagină refuzată"
WF=0; LA=0; chmod +x burst-copy.x86_64; codesign -s - -f burst-copy.arm64e burst-chain.arm64e burst-threads.arm64e burst-copy.x86_64 > /dev/null 2>&1
t 60 ./burst-copy.x86_64 < /dev/null > bo-copy.out 2>&1
[ "$(cat bo-copy.out)" = "$(cat burst-copy.exp)" ] && ok "oracolul nativ x86_64 copy = suma calculată ($(cat burst-copy.exp)); chain $(cat burst-chain.exp), threads $(cat burst-threads.exp) (calculate)" || stop "oracolul nativ copy [$(head -1 bo-copy.out)] diferă de suma calculată [$(cat burst-copy.exp)]"
for m in copy chain threads; do e=$(cat burst-$m.exp)
  mkdir -m 700 ab-$m; lung 900 "AOT privat burst $m" "$HO" --aot --cache "$W/ab-$m" "$W/burst-$m.arm64e" > ab-$m.log 2>&1
  t 180 env HAO_CACHE="$W/ab-$m" "$HO" --stats "$W/burst-$m.arm64e" < /dev/null > ab-$m.out 2> ab-$m.err; r=$?
  l=$(grep '^hao-jit: aot_blocks=' ab-$m.err | tail -1); bl=$(num aot_blocks "$l"); lb=$(num aot_lazy_blobs "$l"); bu=$(num aot_lazy_bursts "$l"); wx=$(num wx_writes "$l"); rf=$(num wx_refused "$l"); la=$(num aot_lazy_late "$l"); lr=$(num aot_lazy_late_refused "$l")
  echo "    ${m}: aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_bursts=${bu:-?} wx_writes=${wx:-?} wx_refused=${rf:-?} aot_lazy_late=${la:-?} aot_lazy_late_refused=${lr:-?} ($(sig $r))"
  LA=$((LA+${la:-0})); [ "${lr:-x}" = 0 ] || { WF=1; ko "AOTBURST ${m}: aot_lazy_late_refused=${lr:-?} (o pagină citită la intrare nu a fost cea scrisă, sau contorul lipsește)"; }
  if [ "$r" = 0 ] && [ "$(cat ab-$m.out)" = "$e" ] && [ "${lb:-0}" -ge 1 ] && [ "${bu:-0}" -ge 1 ] && [ "${rf:-x}" = 0 ]; then ok "AOTBURST ${m}: $e = oracolul, din cache leneș (${lb} blob, ${bu} rafale), 0 pagini refuzate"
  else WF=1; ko "AOTBURST ${m}: [$(head -1 ab-$m.out)] față de [$e], $(sig $r), blobs=${lb:-?} bursts=${bu:-?} refused=${rf:-?}; $(grep -m1 -E '^hao' ab-$m.err | cut -c1-160)"; fi
  if [ -n "$bl" ] && [ -n "$wx" ] && [ $((wx*8)) -le "$bl" ]; then ok "AOTBURST ${m}: $wx aliasuri de scriere pentru $bl blocuri (cel mult 1 la 8, criteriul upstream)"
  else mkdir -m 700 ai-$m; lung 900 "AOT L12 (hao-o12) burst $m" "$HO12" --aot --cache "$W/ai-$m" "$W/burst-$m.arm64e" > ai-$m.log 2>&1
    t 180 env HAO_CACHE="$W/ai-$m" "$HO12" --stats "$W/burst-$m.arm64e" < /dev/null > ai-$m.out 2> ai-$m.err
    li=$(grep '^hao-jit: aot_blocks=' ai-$m.err | tail -1); bi=$(num aot_blocks "$li"); wi=$(num wx_writes "$li")
    if [ -n "$bi" ] && [ -n "$wi" ] && [ $((wi*8)) -le "$bi" ]; then WF=1; ko "AOTBURST ${m}: ${wx:-?} aliasuri pentru ${bl:-?} blocuri, iar L12 atinge 1 la 8 (${wi} pentru ${bi}): regres"
    else inf "AOTBURST ${m}: ${wx:-?} aliasuri pentru ${bl:-?} blocuri; nici L12 nu atinge 1 la 8 (${wi:-?} pentru ${bi:-?})"; fi; fi
  t 300 env HAO_NO_AOT=1 "$HO" --stats "$W/burst-$m.arm64e" < /dev/null > aj-$m.out 2> aj-$m.err; r=$?
  l=$(grep '^hao-jit: aot_blocks=' aj-$m.err | tail -1); rf=$(num wx_refused "$l")
  [ "$r" = 0 ] && [ "$(cat aj-$m.out)" = "$e" ] && [ "${rf:-x}" = 0 ] && ok "JIT burst ${m} = oracolul, 0 pagini refuzate" || { WF=1; ko "JIT burst ${m}: [$(head -1 aj-$m.out)] față de [$e], $(sig $r), refused=${rf:-?}"; }
done
[ "$LA" -ge 1 ] && ok "33: $LA pagini citite înapoi abia când un bloc de pe ele a intrat (lazy_verify), niciuna refuzată" || { WF=1; ko "33: nicio pagină citită la intrare (aot_lazy_late=0): calea nouă nu a fost folosită"; }
ni=$(cat ab-*.err ai-*.err aj-*.err 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "AOTBURST: nicio comandă ignorată de lansatoarele deschise" || { WF=1; ko "AOTBURST: $ni linii „ignored (” în ieșirile lansatoarelor deschise"; }
echo "=== 12: DSC (patch 32 și 36): liniile cache-ului arm64e pe L13 = pe L12 instalat (HAO_VERBOSE=2, adresele înlocuite cu 0x?)"
DF=0
nd(){ grep -E '^hao: (arm64e shared cache|dsc|mapped .* from the arm64e shared cache)' "$1" | sed -E 's/0x[0-9a-f]+/0x?/g' | LC_ALL=C sort; }
for k in i i2 c; do case $k in c) hh="$H";; *) hh=/usr/libexec/hao;; esac
  t 300 env HAO_NO_AOT=1 HAO_VERBOSE=2 "$hh" -- "$W/e-arm64-Onone" < /dev/null > dv-$k.out 2> dv-$k.err; echo $? > dv-$k.rc; nd dv-$k.err > dv-$k.txt; done
ni=$(grep -c . dv-i.txt); nc=$(grep -c . dv-c.txt)
grep -m1 '^hao: arm64e shared cache' dv-c.err | sed -E 's/ at 0x.*//' | cut -c1-160 | sed 's/^/    /'
if [ "$ni" -lt 1 ]; then DF=1; ko "DSC: L12 instalat nu a scris nicio linie a cache-ului arm64e ($(sig "$(cat dv-i.rc)"))"
elif ! cmp -s dv-i.txt dv-i2.txt; then
  if cmp -s dv-i.txt dv-c.txt || cmp -s dv-i2.txt dv-c.txt; then ok "DSC: $nc linii identice cu una din cele două rulări L12 (L12 nu e identic cu el însuși: $(diff dv-i.txt dv-i2.txt | grep -c '^[<>]') linii)"
  else inf "DSC: L12 diferă de el însuși în $(diff dv-i.txt dv-i2.txt | grep -c '^[<>]') linii, L13 diferă de L12 în $(diff dv-i.txt dv-c.txt | grep -c '^[<>]'); comparația exactă nu e posibilă"; diff dv-i.txt dv-c.txt | head -4 | cut -c1-200 | sed 's/^/    /'; fi
elif cmp -s dv-i.txt dv-c.txt; then ok "DSC: $nc linii identice cu L12 (imaginile, legăturile, selectorii, metadatele Swift, închiderea USD)"
else DF=1; ko "DSC: L12 $ni linii, L13 $nc, $(diff dv-i.txt dv-c.txt | grep -c '^[<>]') diferite"; diff dv-i.txt dv-c.txt | head -6 | cut -c1-200 | sed 's/^/    /'; fi
[ "$(cat dv-c.rc)" = 0 ] && cmp -s e-oracol-m.txt <(grep '^REZ' dv-c.out) && ok "DSC: programul rulat cu HAO_VERBOSE=2 pe L13 = oracolul" || { DF=1; ko "DSC: programul pe L13 cu HAO_VERBOSE=2: $(sig "$(cat dv-c.rc)")"; }
echo "=== 13: MEMORIA: același program oaspete pe L12 instalat și pe L13, cu HAO_NO_AOT=1 (heap, vmmap): fără regres (36: tabelele USD eliberate; 34 fără limită nu schimbă nimic)"
HP=""; VP=""; for c in /usr/bin/heap "$(xcode-select -p 2>/dev/null)/usr/bin/heap"; do real_tool "$c" && { HP=$c; break; }; done
for c in /usr/bin/vmmap "$(xcode-select -p 2>/dev/null)/usr/bin/vmmap"; do real_tool "$c" && { VP=$c; break; }; done
chmod +x mem-arm64; codesign -s - -f mem-arm64 > /dev/null 2>&1
mm(){ local k=$1; shift; "$@" "$W/mem-arm64" < /dev/null > mem-$k.out 2> mem-$k.err & local p=$! i=0
  while [ $i -lt 60 ] && ! grep -q 'GG-MEM pornit' mem-$k.out 2>/dev/null; do sleep 1; i=$((i+1)); kill -0 $p 2>/dev/null || break; done; sleep 3
  if kill -0 $p 2>/dev/null; then perl -e 'alarm 120; exec @ARGV' "$HP" $p > mem-$k.heap 2>&1 < /dev/null; [ -n "$VP" ] && perl -e 'alarm 60; exec @ARGV' "$VP" --summary $p > mem-$k.vm 2>&1 < /dev/null; fi
  kill $p 2>/dev/null; wait $p 2>/dev/null; }
if [ -z "$HP" ]; then inf "MEMORIA: heap real negăsit (doar shim), măsurarea sărită; nicio unealtă shim pornită"
else mm i env HAO_NO_AOT=1 /usr/libexec/hao --; mm c env HAO_NO_AOT=1 "$H" --
  for k in i c; do eval "sz_$k=\"\$(grep -m1 'nodes malloced - Sizes:' mem-$k.heap | sed 's/.*Sizes: //' | cut -c1-110)\""
    eval "by_$k=\"\$(grep -m1 -o -E 'All zones: [0-9]+ nodes \([0-9]+ bytes\)' mem-$k.heap | sed -E 's/.*\(([0-9]+) bytes\)/\1/')\""
    eval "fp_$k=\"\$(grep -m1 'Physical footprint:' mem-$k.vm 2>/dev/null | awk '{print \$3}')\""; done
  echo "    L12: Malloc ${by_i:-?} B, amprentă ${fp_i:-?}; mărimi: ${sz_i:-?}"; echo "    L13: Malloc ${by_c:-?} B, amprentă ${fp_c:-?}; mărimi: ${sz_c:-?}"
  if [ -z "$by_i" ] && [ -z "$by_c" ]; then inf "MEMORIA: heap nu a putut citi niciunul din procese fără root ($(head -1 mem-i.heap | cut -c1-80)); măsurarea rămâne pentru acceptanța S18"
  elif [ -z "$by_i" ] || [ -z "$by_c" ]; then DF=1; ko "MEMORIA: heap a citit doar unul din procese ($(head -1 mem-i.heap | cut -c1-80) / $(head -1 mem-c.heap | cut -c1-80))"
  else case " $sz_c " in *" 768KB[1] "*) DF=1; ko "MEMORIA: blocul de 768 KB (D.ranges) a reapărut în L13";; *) ok "MEMORIA: blocul de 768 KB (D.ranges) rămâne scos în L13 (32)";; esac
    [ "$by_c" -le $((by_i+65536)) ] && ok "MEMORIA: Malloc viu L13 $by_c B, L12 $by_i B: fără regres (toleranță 64 KB)" || { DF=1; ko "MEMORIA: Malloc viu L13 $by_c B, peste L12 $by_i B + 64 KB"; }
    inf "MEMORIA (36): Malloc viu L13 − L12 = $(( (by_c-by_i)/1024 )) KB (negativ = tabele USD eliberate în acest program)"; fi
  grep -q 'GG-MEM pornit' mem-c.out && ok "MEMORIA: programul a pornit pe L13" || { DF=1; ko "MEMORIA: programul nu a pornit pe L13: $(head -2 mem-c.err | tr '\n' ' ' | cut -c1-160)"; }
fi
echo "GG_L13_DSC=$([ $DF = 0 ] && echo PASS || echo FAIL)"
echo "=== 13b: MEMLAZY (patch 35): SPARSE cu cache AOT leneș pe L12 (hao-o12, v10) și pe L13 (hao-o, v11): amprenta fizică (vmmap), de două ori fiecare"
MF=0; ES=$(cat burst-sparse.exp)
kbv(){ perl -ne 'if(/^Physical footprint:\s+([\d.]+)([KMG])/){ my %m=(K=>1,M=>1024,G=>1048576); printf "%d\n",$1*$m{$2}; exit }' "$1" 2>/dev/null; }
hver(){ perl -e 'open(my $h,"<",$ARGV[0]) or exit 1; binmode $h; read($h,my $b,16)==16 or exit 1; print substr($b,0,7) eq "HAOAOT2" ? unpack("V",substr($b,8,4)) : "x", "\n"' "$1" 2>/dev/null; }
ml(){ local k=$1 hh=$2 v=$3 p i=0; perl -e 'alarm 240; exec @ARGV' env HAO_CACHE="$W/am-$v" "$hh" --stats -- "$W/burst-sparse.arm64e" 25 < /dev/null > ml-$k.out 2> ml-$k.err & p=$!
  while [ $i -lt 180 ] && ! grep -q 'GG-SPARSE pornit' ml-$k.out 2>/dev/null; do sleep 1; i=$((i+1)); kill -0 $p 2>/dev/null || break; done; sleep 3
  if kill -0 $p 2>/dev/null; then perl -e 'alarm 60; exec @ARGV' "$VP" --summary $p > ml-$k.vm 2>&1 < /dev/null; fi
  wait $p; echo $? > ml-$k.rc; }
chmod +x burst-sparse.arm64e; codesign -s - -f burst-sparse.arm64e > /dev/null 2>&1
if [ -z "$VP" ]; then MF=1; ko "MEMLAZY: vmmap real negăsit (doar shim); amprenta nu se poate măsura"
else
  for v in 12 13; do hh="$HO"; [ $v = 12 ] && hh="$HO12"; mkdir -m 700 am-$v
    lung 1800 "AOT L$v burst sparse" "$hh" --aot --cache "$W/am-$v" "$W/burst-sparse.arm64e" > am-$v.log 2>&1; done
  fa=$(find am-12 -type f -name '*.aot' | head -1); fb=$(find am-13 -type f -name '*.aot' | head -1)
  [ -n "$fa" ] && [ -n "$fb" ] || { MF=1; ko "MEMLAZY: cache AOT negenerat (L12 ${fa:-niciunul}, L13 ${fb:-niciunul}): $(tail -1 am-12.log | cut -c1-100) / $(tail -1 am-13.log | cut -c1-100)"; }
  va=$(hver "$fa"); vb=$(hver "$fb")
  [ "$va" = 10 ] && [ "$vb" = 11 ] && ok "35: L12 scrie formatul v10, L13 formatul v11 (indexul oaspete în fișier); $(stat -f %z "$fa") B față de $(stat -f %z "$fb") B" || { MF=1; ko "35: versiunile cache-urilor: L12 ${va:-?}, L13 ${vb:-?} (așteptat 10 și 11)"; }
  ml a1 "$HO12" 12; ml b1 "$HO" 13; ml a2 "$HO12" 12; ml b2 "$HO" 13
  for k in a1 b1 a2 b2; do l=$(grep '^hao-jit: aot_blocks=' ml-$k.err | tail -1); f=$(kbv ml-$k.vm); r=$(cat ml-$k.rc)
    bl=$(num aot_blocks "$l"); lb=$(num aot_lazy_blobs "$l"); lk=$(num aot_lazy_kb "$l"); rf=$(num wx_refused "$l"); la=$(num aot_lazy_late "$l")
    eval "fp_$k=\"$f\""; LV=L12; [ "${k:0:1}" = b ] && LV=L13
    echo "    $k $LV: amprentă ${f:-?} KB; aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_kb=${lk:-?} aot_lazy_late=${la:-?} wx_refused=${rf:-?} ($(sig $r))"
    [ "$r" = 0 ] && [ "$(head -1 ml-$k.out)" = "$ES" ] && grep -q 'GG-SPARSE gata' ml-$k.out && [ -n "$f" ] && [ "${bl:-0}" -gt 0 ] && [ "${lb:-0}" -ge 1 ] && [ "${rf:-x}" = 0 ] \
      && ok "MEMLAZY $k ($LV): $ES = oracolul, din cache leneș, amprenta citită, 0 pagini refuzate" \
      || { MF=1; ko "MEMLAZY $k ($LV): [$(head -1 ml-$k.out)] față de [$ES], $(sig $r), amprentă ${f:-?}, blobs=${lb:-?} refused=${rf:-?}; $(grep -m1 -E 'ignored|^hao' ml-$k.err | cut -c1-140)"; }; done
  if [ -n "$fp_a1" ] && [ -n "$fp_a2" ] && [ -n "$fp_b1" ] && [ -n "$fp_b2" ]; then
    lo12=$fp_a1; [ "$fp_a2" -lt "$lo12" ] && lo12=$fp_a2; hi13=$fp_b1; [ "$fp_b2" -gt "$hi13" ] && hi13=$fp_b2
    if [ "$hi13" -le $((lo12+256)) ]; then ok "MEMLAZY: L13 fără regres față de L12 (L12 $fp_a1 și $fp_a2 KB, L13 $fp_b1 și $fp_b2 KB; toleranță 256 KB); diferența celor mai mici: $(( (fp_b1<fp_b2?fp_b1:fp_b2) - lo12 )) KB"
    else MF=1; ko "MEMLAZY: L13 peste L12 cu mai mult de 256 KB (L12 $fp_a1 și $fp_a2 KB, L13 $fp_b1 și $fp_b2 KB): L13 nu se recomandă"; fi
    echo "GG_L13_MEMLAZY_KB=L12 $fp_a1 $fp_a2; L13 $fp_b1 $fp_b2" >> "$M/L13-candidat.txt"
  else MF=1; ko "MEMLAZY: amprenta nu s-a citit pentru toate rulările (L12 ${fp_a1:-?} ${fp_a2:-?}, L13 ${fp_b1:-?} ${fp_b2:-?}): $(head -1 ml-a1.vm | cut -c1-100)"; fi
  ni=$(cat am-*.log ml-*.err 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "MEMLAZY: HAO_CACHE și --stats onorate (nicio linie „ignored (”)" || { MF=1; ko "MEMLAZY: $ni linii „ignored (”"; }
fi
echo "GG_L13_MEM=$([ $MF = 0 ] && echo PASS || echo FAIL)"
echo "=== 13c: NUME (patch 37, GG-ISS-080): două programe cu același LC_UUID și comenzi de încărcare diferite își păstrează fiecare cache-ul"
NF=0; EU=$(cat burst-chain.exp); chmod +x uu-a.arm64e uu-b.arm64e
hdr(){ perl -e 'open(my $h,"<",$ARGV[0]) or exit 1; binmode $h; read($h,my $b,144)==144 or exit 1; printf "%s %d %s %016x\n", (substr($b,0,7) eq "HAOAOT2" ? "HAOAOT2" : "x"), unpack("V",substr($b,8,4)), unpack("H32",substr($b,16,16)), unpack("Q<",substr($b,56,8))' "$1" 2>/dev/null; }
chk(){ local c=$2; case $c in /*) ;; *) c="$W/$c";; esac; t 300 "$1" --aot --check --cache "$c" "$3" < /dev/null 2>&1 | grep -E ': (valid|stale|missing)' | tail -1; }
gen2(){ local hh=$1 d=$2 o=$3; mkdir -p -m 700 "$W/$d" || return 1; for p in $o; do t 300 "$hh" --aot --cache "$W/$d" "$W/uu-$p.arm64e" < /dev/null >> "$W/$d.log" 2>&1; done; }
cnt(){ ls "$1" 2>/dev/null | grep -c -E '^[0-9a-f]{32}(-[0-9a-f]{16})?\.aot$'; }
nok(){ local hh=$1 d=$2 p; for p in a b; do chk "$hh" "$d" "$W/uu-$p.arm64e" | grep -q ': valid' || return 1; done; }
gen2 "$HO12" nu-12 "a b"
ca=$(chk "$HO12" nu-12 "$W/uu-a.arm64e"); cb=$(chk "$HO12" nu-12 "$W/uu-b.arm64e")
echo "    L12: a [$(printf '%s' "$ca" | sed 's/.*arm64e: //' | cut -c1-140)]; b [$(printf '%s' "$cb" | sed 's/.*arm64e: //' | cut -c1-140)]; fișiere $(cnt nu-12)"
if printf '%s' "$ca" | grep -q ': stale' && printf '%s' "$cb" | grep -q ': valid' && printf '%s' "$ca" | grep -q 'guest load commands differ' && [ "$(cnt nu-12)" = 1 ]; then
  ok "martorul L12: coliziunea există (un singur <uuid>.aot; a e respins cu „guest load commands differ”, ca VoiceOver Utility în S17)"
else NF=1; ko "martorul L12 nu arată coliziunea așteptată (a [$ca], b [$cb], $(cnt nu-12) fișiere): fixture-ul nu reproduce GG-ISS-080"; fi
gen2 "$HO" nu-13 "a b"
ls nu-13 | sed 's/^/    L13 a, b: /'
if nok "$HO" nu-13 && [ "$(cnt nu-13)" = 2 ]; then
  fu=$(ls nu-13 | grep -E '^[0-9a-f]{32}\.aot$'); fg=$(ls nu-13 | grep -E '^[0-9a-f]{32}-[0-9a-f]{16}\.aot$'); hu=$(hdr "nu-13/$fu"); hg=$(hdr "nu-13/$fg")
  if [ -n "$fu" ] && [ -n "$fg" ] && [ "${fg:0:32}" = "${fu:0:32}" ] && [ "$(echo "$hu" | cut -d' ' -f1-3)" = "HAOAOT2 11 ${fu:0:32}" ] && [ "$(echo "$hg" | cut -d' ' -f1-3)" = "HAOAOT2 11 ${fu:0:32}" ] \
     && [ "$(echo "$hg" | cut -d' ' -f4)" = "${fg:33:16}" ] && [ "$(echo "$hu" | cut -d' ' -f4)" != "${fg:33:16}" ]; then
    ok "L13: ambele programe au cache valabil: $fu (primul generat) și $fg (antetul numește același LC_UUID și guest_id-ul din nume, v11)"
  else NF=1; ko "L13: numele sau anteturile nu se potrivesc ($fu: $hu; $fg: $hg)"; fi
else NF=1; ko "L13: a [$(chk "$HO" nu-13 "$W/uu-a.arm64e" | cut -c1-140)], b [$(chk "$HO" nu-13 "$W/uu-b.arm64e" | cut -c1-140)], $(cnt nu-13) fișiere (așteptat 2 valabile)"; fi
for p in a b; do t 180 env HAO_CACHE="$W/nu-13" "$HO" --stats "$W/uu-$p.arm64e" < /dev/null > nr-$p.out 2> nr-$p.err; r=$?; l=$(grep '^hao-jit: aot_blocks=' nr-$p.err | tail -1); bl=$(num aot_blocks "$l")
  [ "$r" = 0 ] && [ "$(head -1 nr-$p.out)" = "$EU" ] && [ "${bl:-0}" -gt 0 ] && ! grep -q 'ignored (' nr-$p.err && ok "L13: uu-$p rulează din cache-ul lui (aot_blocks=$bl), $EU = oracolul" \
    || { NF=1; ko "L13: uu-$p [$(head -1 nr-$p.out)] $(sig $r), aot_blocks=${bl:-?}; $(grep -m1 -E 'ignored|^hao' nr-$p.err | cut -c1-140)"; }; done
gen2 "$HO" nu-13r "b a"
nok "$HO" nu-13r && [ "$(cnt nu-13r)" = 2 ] && ok "L13, ordinea inversă (b, apoi a): ambele valabile, $(ls nu-13r | tr '\n' ' ')" || { NF=1; ko "L13, ordinea inversă: $(ls nu-13r | tr '\n' ' ')"; }
gen2 "$HO" nu-13s "a b"; gen2 "$HO" nu-13s "b a"
nok "$HO" nu-13s && [ "$(cnt nu-13s)" = 2 ] && ok "L13, a doua generare peste aceleași cache-uri: tot 2 fișiere, ambele valabile (sărite sau refăcute pe loc)" || { NF=1; ko "L13, a doua generare: $(ls nu-13s | tr '\n' ' ')"; }
pr=0; for k in 1 2 3 4 5; do d=nu-p$k; mkdir -m 700 $d
  t 300 "$HO" --aot --cache "$W/$d" "$W/uu-a.arm64e" < /dev/null > $d-a.log 2>&1 & q1=$!; t 300 "$HO" --aot --cache "$W/$d" "$W/uu-b.arm64e" < /dev/null > $d-b.log 2>&1 & q2=$!
  wait $q1; wait $q2; nok "$HO" $d && [ "$(cnt $d)" = 2 ] && pr=$((pr+1)); done
[ $pr = 5 ] && ok "L13, generare în paralel (ca hao --aot, care rulează până la 4 programe deodată): 5 din 5 runde cu ambele cache-uri valabile (blocarea dosarului)" || { NF=1; ko "L13, generare în paralel: doar $pr din 5 runde cu ambele valabile"; }
VO1="/System/Applications/Utilities/VoiceOver Utility.app/Contents/MacOS/VoiceOver Utility"
VO2="/System/Applications/Utilities/VoiceOver Utility.app/Contents/OtherBinaries/VoiceOverUtilityCacheBuilder.app/Contents/MacOS/VoiceOver Utility"
if [ -f "$VO1" ] && [ -f "$VO2" ]; then mkdir -m 700 vo
  ( lung 1200 "AOT L13 VoiceOver Utility" "$HO" --aot --cache "$W/vo" "$VO1" > vo-1.log 2>&1 ) & q1=$!
  ( lung 1200 "AOT L13 copia din VoiceOverUtilityCacheBuilder" "$HO" --aot --cache "$W/vo" "$VO2" > vo-2.log 2>&1 ) & q2=$!
  wait $q1; wait $q2
  v1=$(chk "$HO" vo "$VO1"); v2=$(chk "$HO" vo "$VO2")
  echo "    VoiceOver Utility: [$(printf '%s' "$v1" | sed 's/.*VoiceOver Utility: //' | cut -c1-140)]"; echo "    copia CacheBuilder: [$(printf '%s' "$v2" | sed 's/.*VoiceOver Utility: //' | cut -c1-140)]"
  printf '%s' "$v1" | grep -q ': valid' && printf '%s' "$v2" | grep -q ': valid' && [ "$(cnt vo)" = 2 ] && [ "$(ls vo | cut -c1-8 | sort -u)" = d91748a9 ] \
    && ok "GG-ISS-080 real: VoiceOver Utility și copia din VoiceOverUtilityCacheBuilder au fiecare cache valabil ($(ls vo | tr '\n' ' ')), generate în paralel" \
    || { NF=1; ko "GG-ISS-080 real: [$v1] [$v2], fișiere: $(ls vo | tr '\n' ' ')"; }
  rm -rf vo
else inf "VoiceOver Utility nu e la calea din S17: proba reală sărită (fixture-ul rămâne dovada)"; fi
ni=$(cat nu-*.log nr-*.err vo-*.log 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "NUME: --cache și HAO_CACHE onorate (nicio linie „ignored (”)" || { NF=1; ko "NUME: $ni linii „ignored (”"; }
echo "GG_L13_NUME=$([ $NF = 0 ] && echo PASS || echo FAIL)"
echo "=== 14: REFUZURI (patch 31 și 33) și BUGET (34): construcția de test (TEST_SWITCHES, nu se livrează) refuză fiecare a N-a citire înapoi; programele trebuie să dea tot oracolul"
RF=0; BF=0; T14=$(date "+%Y-%m-%d %H:%M:%S"); cd "$A" || stop "arborele"
cpvt(){ local e; mkdir -p "$PVT" || return 1; for e in "$HL"/*; do [ "${e##*/}" = aot ] && continue; cp -Rp "$e" "$PVT/" || return 1; done; }
if lung 3600 "compilare libhao L13 de test (TEST_SWITCHES)" make CC="$CC" B=build-t TEST_SWITCHES=1 HAO_LIBDIR="$PVT" build-t/libhao.dylib > "$M/make-t.log" 2>&1 \
  && cpvt && nou build-t/libhao.dylib "$PVT/libhao.dylib" && chmod -R go-w "$PVT" \
  && lung 1200 "compilare hao-t" make CC="$CC" B=build-t TEST_SWITCHES=1 HAO_LIBDIR="$PVT" FRONT_LD="-Wl,-rpath,$PVT" build-t/hao > "$M/make-ht.log" 2>&1 && cp build-t/hao "$M/hao-t"; then
  HT="$M/hao-t"; cd "$W" || stop "$W"
  [ "$(mo sect __restrict "$HT")" = 0 ] && ok "hao-t (construcția de test) e deschis, fără __RESTRICT" || { RF=1; ko "hao-t are __RESTRICT"; }
  [ "$(mo count HAO_WX_REFUSE "$PVT/libhao.dylib")" -ge 1 ] && [ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul HAO_WX_REFUSE e doar în construcția de test, nu în L13" || { RF=1; ko "HAO_WX_REFUSE: test $(mo count HAO_WX_REFUSE "$PVT/libhao.dylib"), L13 $(mo count HAO_WX_REFUSE "$N") (L13 trebuie 0)"; }
  for m in copy chain threads; do e=$(cat burst-$m.exp)
    mkdir -m 700 at-$m; lung 900 "AOT de test burst $m" "$HT" --aot --cache "$W/at-$m" "$W/burst-$m.arm64e" > at-$m.log 2>&1
    for n in 3 7; do t 600 env HAO_CACHE="$W/at-$m" HAO_WX_REFUSE=$n "$HT" --stats "$W/burst-$m.arm64e" < /dev/null > rt-$m-$n.out 2> rt-$m-$n.err; r=$?
      l=$(grep '^hao-jit: aot_blocks=' rt-$m-$n.err | tail -1); rf=$(num wx_refused "$l")
      [ "$r" = 0 ] && [ "$(cat rt-$m-$n.out)" = "$e" ] && [ "${rf:-0}" -gt 0 ] && ok "REFUZ AOT ${m}, 1 din ${n}: oracolul, ${rf} pagini refuzate și ocolite" || { RF=1; ko "REFUZ AOT ${m}, 1 din ${n}: [$(head -1 rt-$m-$n.out)] față de [$e], $(sig $r), refused=${rf:-?}; $(grep -m1 -E '^hao' rt-$m-$n.err | cut -c1-140)"; }; done
    t 600 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" --stats "$W/burst-$m.arm64e" < /dev/null > rj-$m.out 2> rj-$m.err; r=$?
    l=$(grep '^hao-jit: aot_blocks=' rj-$m.err | tail -1); rf=$(num wx_refused "$l")
    [ "$r" = 0 ] && [ "$(cat rj-$m.out)" = "$e" ] && [ "${rf:-0}" -gt 0 ] && ok "REFUZ JIT ${m}, 1 din 5: oracolul, ${rf} pagini refuzate și ocolite" || { RF=1; ko "REFUZ JIT ${m}, 1 din 5: [$(head -1 rj-$m.out)] față de [$e], $(sig $r), refused=${rf:-?}"; }
  done
  t 300 env HAO_CACHE="$W/at-copy" "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > r0.out 2> r0.err; l=$(grep '^hao-jit: aot_blocks=' r0.err | tail -1)
  [ "$(cat r0.out)" = "$(cat burst-copy.exp)" ] && [ "$(num wx_refused "$l")" = 0 ] && ok "fără comutator, construcția de test: 0 refuzuri (refuzurile vin doar din comutator)" || { RF=1; ko "fără comutator: [$(cat r0.out)] refused=$(num wx_refused "$l")"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/e-arm64-O" < /dev/null > re.raw 2>&1; grep '^REZ' re.raw > re.txt
  cmp -s e-oracol-m.txt re.txt && ok "REFUZ JIT 1 din 5, errnil (-O): oracolul" || { RF=1; ko "REFUZ errnil: $(diff e-oracol-m.txt re.txt | grep -c '^[<>]') linii diferite"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/s-arm64-O" < /dev/null > rs.raw 2>&1; grep '^REZ' rs.raw > rs.txt
  cmp -s s-oracol-all.txt rs.txt && ok "REFUZ JIT 1 din 5, STACKWORDS (-O): oracolul (71 linii)" || { RF=1; ko "REFUZ STACKWORDS: $(diff s-oracol-all.txt rs.txt | grep -c '^[<>]') linii diferite"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/d-arm64-O" < /dev/null > rd.raw 2> rd.err; grep '^REZ' rd.raw > rd.txt
  cmp -s d-oracol.txt rd.txt && ok "REFUZ JIT 1 din 5, ACFUNCS (-O): oracolul (7 linii)" || { RF=1; ko "REFUZ ACFUNCS: $(diff d-oracol.txt rd.txt | grep -c '^[<>]') linii diferite"; }
  ni=$(cat rt-*.err rj-*.err r0.err rd.err 2>/dev/null | grep -c 'ignored ('); [ "$ni" = 0 ] && ok "REFUZURI: HAO_WX_REFUSE și HAO_CACHE onorate (nicio linie „ignored (”)" || { RF=1; ko "REFUZURI: $ni linii „ignored (” (comutatorul de test nu a lucrat)"; }
  lrs=0; for f in rt-*.err; do l=$(grep '^hao-jit: aot_blocks=' "$f" | tail -1); x=$(num aot_lazy_late_refused "$l"); lrs=$((lrs+${x:-0})); done
  [ "$lrs" -ge 1 ] && ok "33: comutatorul ajunge și la citirea la intrare ($lrs pagini refuzate în lazy_verify, ocolite), programele dau tot oracolul" || { RF=1; ko "33: nicio citire la intrare refuzată de comutator (aot_lazy_late_refused=0 în toate rulările)"; }
  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c 'hao-refusal v1 kind=wx'); sleep 2
  nrl=$(log show --start "$T14" --style compact --predicate 'eventMessage CONTAINS "kind=wx"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c 'kind=wx')
  [ "$((nrs+nrl))" -ge 1 ] && ok "refuzul e înregistrat: $nrs linii hao-refusal kind=wx în ieșirile de diagnostic, $nrl în jurnalul unificat" || inf "nicio înregistrare kind=wx (diagnostic $nrs, jurnal $nrl); contorul wx_refused o arată"
  echo "  --- BUGET (34): HAO_AOT_LIMIT_KB ține locul limitei de memorie a nucleului (comutator de test, doar în construcția de test)"
  BX=$(cat burst-copy.exp)
  t 900 env HAO_NO_AOT=1 HAO_AOT_LIMIT_KB=4096 "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > bj.out 2> bj.err; r=$?
  bm=$(grep -m1 'code budget: footprint' bj.err)
  [ "$r" = 0 ] && [ "$(head -1 bj.out)" = "$BX" ] && [ -n "$bm" ] && ! grep -q 'ignored (' bj.err \
    && ok "34 JIT: limita de 4096 KB onorată, codul nou s-a oprit ($(printf '%s' "$bm" | sed 's/.*code budget: //' | cut -c1-120)); programul a dat tot oracolul, restul prin interpretor" \
    || { BF=1; ko "34 JIT: [$(head -1 bj.out)] față de [$BX], $(sig $r), mesajul: [${bm:-lipsă}]; $(grep -m1 -E 'ignored|^hao' bj.err | cut -c1-140)"; }
  t 600 env HAO_NO_AOT=1 "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > bn.out 2> bn.err; r=$?
  [ "$r" = 0 ] && [ "$(head -1 bn.out)" = "$BX" ] && ! grep -q 'code budget' bn.err && ok "34 fără limită: nimic nu se schimbă (niciun mesaj code budget), oracolul" \
    || { BF=1; ko "34 fără limită: [$(head -1 bn.out)] $(sig $r); $(grep -m1 'code budget' bn.err | cut -c1-140)"; }
  fk=$(printf '%s' "$bm" | sed -n 's/.*footprint \([0-9]*\) KB.*/\1/p')
  if [ -n "$fk" ]; then lk=$((fk+1024))
    t 900 env HAO_CACHE="$W/at-copy" HAO_AOT_LIMIT_KB=$lk "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > ba.out 2> ba.err; r=$?
    l=$(grep '^hao-jit: aot_blocks=' ba.err | tail -1); lb=$(num aot_lazy_blobs "$l"); bm2=$(grep -m1 'code budget: footprint' ba.err)
    if [ "$r" = 0 ] && [ "$(head -1 ba.out)" = "$BX" ] && [ "${lb:-0}" -ge 1 ] && [ -n "$bm2" ]; then ok "34 AOT leneș: limita $lk KB, cache încărcat leneș, copierea s-a oprit ($(printf '%s' "$bm2" | sed 's/.*code budget: //' | cut -c1-100)); oracolul"
    elif [ "$r" = 0 ] && [ "$(head -1 ba.out)" = "$BX" ]; then inf "34 AOT leneș: limita $lk KB: oracolul; cache leneș=${lb:-?}, mesajul [${bm2:-niciunul}] (amprenta din proces a fost alta decât în prima rulare)"
    else BF=1; ko "34 AOT leneș: [$(head -1 ba.out)] față de [$BX], $(sig $r); $(grep -m1 -E 'ignored|^hao' ba.err | cut -c1-140)"; fi
  fi
  t 300 env HAO_NO_AOT=1 HAO_AOT_LIMIT_KB=4096 "$HT" -- "$W/s-arm64-O" < /dev/null > bs.raw 2>&1; grep '^REZ' bs.raw > bs.txt
  cmp -s s-oracol-all.txt bs.txt && ok "34 JIT cu limită, STACKWORDS (-O): oracolul (71 linii) cu codul nou oprit" || { BF=1; ko "34 STACKWORDS cu limită: $(diff s-oracol-all.txt bs.txt | grep -c '^[<>]') linii diferite"; }
  sleep 2; nbl=$(log show --start "$T14" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_CODE_BUDGET"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c 'GG_HAO_CODE_BUDGET r1 stop')
  [ "$nbl" -ge 1 ] && ok "34: oprirea e și în jurnalul unificat ($nbl linii GG_HAO_CODE_BUDGET r1 stop)" || inf "34: nicio linie GG_HAO_CODE_BUDGET în jurnalul unificat (mesajul de diagnostic o arată)"
else RF=1; BF=1; ko "construcția de test nu s-a făcut: $(grep -m3 -E 'error' "$M/make-t.log" "$M/make-ht.log" 2>/dev/null | cut -c1-160 | tr '\n' ' ')"; cd "$W" 2>/dev/null; fi
echo "GG_L13_WX=$([ $WF = 0 ] && [ $RF = 0 ] && echo PASS || echo FAIL)"
echo "GG_L13_BUGET=$([ $BF = 0 ] && echo PASS || echo FAIL)"
cp "$M/L13-candidat.txt" "$M/L13-candidat.keep" 2>/dev/null
fin
REMOTE
LB="$D/build/libhao-L13.dylib"; LC="$D/build/L13-candidat.txt"; LOK=0
for x in "$LB" "$LC"; do [ -e "$x" ] && mv "$x" "$D/_to_delete/${x##*/}.$S"; done
if "${SCP[@]}" "$TARGET:Developer/GG-L13/libhao-L13.dylib" "$LB" 2>/dev/null && "${SCP[@]}" "$TARGET:Developer/GG-L13/L13-candidat.txt" "$LC" 2>/dev/null; then
  LOK=1
  echo "libhao L13 pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) (+ build/L13-candidat.txt); trebuie să fie cel din L13-candidat.txt"
  "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L13"; [ -e "$HOME/Developer/GG-L13" ] && echo "ATENȚIE: a rămas GG-L13" || echo "ZERO LEFTOVERS pe MacBook"'
elif "${SSH[@]}" '[ -f "$HOME/Developer/GG-L13/libhao-L13.dylib" ]'; then echo "INFO libhao L13 nu a venit pe iMac (copierea a eșuat); rămâne pe MacBook în ~/Developer/GG-L13"
else echo "INFO compilarea nu a produs libhao L13 (vezi pașii de mai sus)"; "${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L13"; [ -e "$HOME/Developer/GG-L13" ] && echo "ATENȚIE: a rămas GG-L13" || echo "ZERO LEFTOVERS pe MacBook"'; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
mkdir -p "$D/_to_delete" && mv "$FB" "$D/_to_delete/l13-fx-$S" 2>/dev/null; echo "  fixture-urile iMac mutate în GG-ETAPA2/_to_delete/l13-fx-$S (nimic șters pe iMac)"
echo "GG_L13_CONSTRUIRE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
V=$(grep -m1 -o 'GG_L13_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2); A=$(grep -m1 -o 'GG_L13_ACF=[A-Z]*' "$OUT" | cut -d= -f2)
X=$(grep -m1 -o 'GG_L13_WX=[A-Z]*' "$OUT" | cut -d= -f2); Y=$(grep -m1 -o 'GG_L13_DSC=[A-Z]*' "$OUT" | cut -d= -f2); Z=$(grep -m1 -o 'GG_L13_MEM=[A-Z]*' "$OUT" | cut -d= -f2)
NU=$(grep -m1 -o 'GG_L13_NUME=[A-Z]*' "$OUT" | cut -d= -f2); BG=$(grep -m1 -o 'GG_L13_BUGET=[A-Z]*' "$OUT" | cut -d= -f2)
SL=$(sed -n 's/^GG_L13_LIBHAO_SHA256=//p' "$D/build/L13-candidat.txt" 2>/dev/null | head -1)
F=FAIL; [ -n "$SL" ] && [ "$(shasum -a 256 "$D/build/libhao-L13.dylib" 2>/dev/null | cut -d' ' -f1)" = "$SL" ] && [ "${V:-}" = PASS ] && [ "${A:-}" = PASS ] && [ "${X:-}" = PASS ] && [ "${Y:-}" = PASS ] && [ "${Z:-}" = PASS ] && [ "${NU:-}" = PASS ] && [ "${BG:-}" = PASS ] && F=PASS
echo; echo "Raport: $OUT"; echo "Probă privată: regresii ${V:-FAIL}; ACFUNCS ${A:-FAIL}; WX (31, 33) ${X:-FAIL}; DSC și memoria (32, 36) ${Y:-FAIL}; MEMLAZY (35) ${Z:-FAIL}; NUME (37) ${NU:-FAIL}; BUGET (34) ${BG:-FAIL}"; echo "GG_L13=$F"; echo "Spune-mi „gata L13”."
