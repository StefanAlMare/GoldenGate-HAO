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
