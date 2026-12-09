// GG-ERRBOX-R1 fixture: `(any Error)??` made by native generic code (GG-CORE-ERRBOX-XI r1, GG-ISS-039).
// The same source runs as native x86_64 (the oracle) and as arm64 under hao; every "REZ" line must be equal.
// "INF" lines are measurements that differ by design (the guest's own inline encoding).
import Foundation

struct E: Error, CustomStringConvertible { let n: Int; init(_ n: Int) { self.n = n }; var description: String { "E\(n)" } }
let lock = NSLock()
nonisolated(unsafe) var live = 0
final class CE: Error {
    let n: Int
    init(_ n: Int) { self.n = n; lock.lock(); live += 1; lock.unlock() }
    deinit { lock.lock(); live -= 1; lock.unlock() }
}
func show(_ e: (any Error)?) -> String {
    guard let e else { return "nil" }
    if let c = e as? CE { return "CE\(c.n)" }
    return "\(e)"
}
func show2(_ v: (any Error)??) -> String {
    switch v { case .none: return "absent"; case .some(.none): return "nil"; case .some(.some(let e)): return show(e) }
}
func word<T>(_ v: inout T) -> UInt { withUnsafeBytes(of: &v) { $0.load(as: UInt.self) } }

actor Runner {
    var seen: [String] = []
    func run(_ st: AsyncThrowingStream<(any Error)?, any Error>) async -> String {
        do { for try await v in st { seen.append(show(v)) }; seen.append("end") } catch { seen.append("throw \(error)") }
        return seen.joined(separator: ",")
    }
}

@main struct Main {
    static func main() async {
        let a = CommandLine.arguments.dropFirst()
        if a.first == "d1" { d1(); print("REZ gata viu=\(live) SFARSIT"); return }
        // the rule's precondition: `any Error` has Builtin.UnknownObject's value witnesses
        let meta = unsafeBitCast((any Error).self as Any.Type, to: UnsafeRawPointer.self)
        let vw = meta.load(fromByteOffset: -8, as: UnsafeRawPointer.self)
        let bo = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$sBOWV")
        print("REZ vwt any Error == $sBOWV: \(bo != nil && UnsafeRawPointer(bo!) == vw)")
        print("INF any Error flags=0x\(String(meta.load(fromByteOffset: 8, as: UInt32.self), radix: 16)) xi=\(vw.load(fromByteOffset: 0x54, as: UInt32.self))")
        var inl: (any Error)?? = .none
        print("INF outer nil written inline by this code: \(word(&inl))")
        var inner: (any Error)?? = .some(.none)
        print("INF inner nil written inline by this code: \(word(&inner))")
        // the raw result of the native next() at the end of the stream, before guest code switches on it
        do {
            let (st, c) = AsyncThrowingStream<(any Error)?, any Error>.makeStream()
            c.yield(nil); c.finish()
            var it = st.makeAsyncIterator()
            var r1 = try await it.next()
            let w1 = word(&r1)
            var r2 = try await it.next()
            let w2 = word(&r2)
            print("INF raw next(): first=\(w1) end=\(w2)")
            print("REZ raw first=\(show2(r1)) end=\(show2(r2))")
        } catch { print("REZ raw throw \(error)") }
        await s1(); await s2(); await s3(); await act(); await g1(); await t1()
        print("REZ gata viu=\(live) SFARSIT")
    }
    // sharingd's shape: progress of (any Error)?, iterated to its end
    static func s1() async {
        let (st, c) = AsyncThrowingStream<(any Error)?, any Error>.makeStream()
        c.yield(nil); c.yield(E(1)); c.yield(CE(2)); c.yield(nil); c.finish()
        var out: [String] = []
        do { for try await v in st { out.append(show(v)) }; out.append("end") } catch { out.append("throw \(error)") }
        print("REZ s1 \(out.joined(separator: ","))")
    }
    static func s2() async {
        let (st, c) = AsyncThrowingStream<(any Error)?, any Error>.makeStream()
        c.yield(CE(3)); c.yield(nil); c.finish(throwing: E(7))
        var out: [String] = []
        do { for try await v in st { out.append(show(v)) }; out.append("end") } catch { out.append("throw \(error)") }
        print("REZ s2 \(out.joined(separator: ","))")
    }
    static func s3() async {
        let (st, c) = AsyncStream<(any Error)?>.makeStream()
        c.yield(nil); c.yield(E(4)); c.yield(CE(5)); c.finish()
        var out: [String] = []
        for await v in st { out.append(show(v)) }
        print("REZ s3 \(out.joined(separator: ",")),end")
    }
    // iterated on an actor, as sharingd's state machine does (next(isolation:) with an actor)
    static func act() async {
        let (st, c) = AsyncThrowingStream<(any Error)?, any Error>.makeStream()
        Task { c.yield(CE(6)); c.yield(nil); c.yield(E(8)); c.finish() }
        let r = Runner()
        print("REZ act \(await r.run(st))")
    }
    static func g1() async {
        do {
            let r = try await withThrowingTaskGroup(of: (any Error)?.self) { g -> [String] in
                g.addTask { nil }; g.addTask { E(9) }; g.addTask { CE(10) }
                var o: [String] = []
                while let v = try await g.next() { o.append(show(v)) }
                return o.sorted()
            }
            print("REZ g1 \(r.joined(separator: ",")),end")
        } catch { print("REZ g1 throw \(error)") }
    }
    // a child task whose result is (any Error)? read through Task.value
    static func t1() async {
        let a = Task { () -> (any Error)? in nil }, b = Task { () -> (any Error)? in CE(11) }
        print("REZ t1 \(show(await a.value)),\(show(await b.value))")
    }
}
// Dictionary<String, (any Error)?> lookups: Value? made by the native generic subscript at -Onone (INFO case)
func d1() {
    let d: [String: (any Error)?] = ["a": nil, "b": E(12), "c": CE(13)]
    print("REZ d1 a=\(show2(d["a"])) b=\(show2(d["b"])) c=\(show2(d["c"])) z=\(show2(d["z"]))")
}
