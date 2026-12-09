// Clientul probei GG-GENRES-R1: x86_64 = ORACOL nativ; arm64 = rulat de HAO (instalat / bază R3 / candidat)
import Darwin
import GGGen

func dNN(_ v: Node??) -> String {
    switch v {
    case .none: return "nil"
    case .some(.none): return "some(nil)"
    case .some(.some(let n)): return "some(some(Node \(n.id)))"
    }
}
func dTN(_ v: (Int, Node?)?) -> String {
    guard let t = v else { return "nil" }
    var second = "nil"
    if let n = t.1 { second = "Node \(n.id)" }
    return "(\(t.0), \(second))"
}
func dIO(_ v: Int?) -> String {
    if let x = v { return "some(\(x))" }
    return "nil"
}
func dN(_ v: Node?) -> String {
    if let n = v { return "Node \(n.id)" }
    return "nil"
}
func p(_ c: String, _ s: String) { print("REZ \(c) \(s)") }

func one(_ c: String, _ delay: Bool) async {
    switch c {
    case "err":
        let b = makeNN(2, delay: delay)
        do { let v = try await b.value(fail: true); p(c, "fara-eroare " + dNN(v)) } catch { p(c, "eroare=\(error)") }
        do { let v = try await b.value(fail: false); p(c, "dupa=" + dNN(v)) } catch { p(c, "eroare-neasteptata=\(error)") }
        let b0 = makeNN(0, delay: delay)
        do { let v = try await b0.value(fail: true); p(c, "fara-eroare0 " + dNN(v)) } catch { p(c, "eroare0=\(error)") }
        do { let v = try await b0.value(fail: false); p(c, "dupa0=" + dNN(v)) } catch { p(c, "eroare-neasteptata0=\(error)") }
    case "own":
        var v: Node?? = nil
        do {
            let b = makeNN(2, delay: delay)
            p(c, "viu-cu-cutie=\(Node.live)")
            v = await b.finalValue
            let w = await b.finalValue
            p(c, "viu-cu-valori=\(Node.live) w=" + dNN(w))
        }
        p(c, "viu-dupa-cutie=\(Node.live) v=" + dNN(v))
        v = nil
        p(c, "viu-final=\(Node.live) v=" + dNN(v))
        var nils = 0
        let b0 = makeNN(0, delay: delay)
        for _ in 0..<200 { let x = await b0.finalValue; if case .none = x { nils += 1 } }
        p(c, "200x nil=\(nils) viu=\(Node.live)")
    case "cald":
        let b0 = makeNN(0, delay: false), b2 = makeNN(2, delay: false), bi = makeIO(1, delay: false), bt = makeTN(0, delay: false)
        var nils = 0, vii = 0, doi = 0, tn = 0
        for _ in 0..<3000 {
            let x = await b0.finalValue
            if case .none = x { nils += 1 }
            let y = await b2.finalValue
            if case .some(.some(let n)) = y, n.id == 7 { vii += 1 }
            let z = await bi.finalValue
            if z == 2 { doi += 1 }
            let t = await bt.finalValue
            if t == nil { tn += 1 }
        }
        p(c, "3000x nil=\(nils) viu=\(vii) doi=\(doi) tuplu-nil=\(tn)")
    case "paralel":
        let b0 = makeNN(0, delay: true), b2 = makeNN(2, delay: true)
        let r = await withTaskGroup(of: Int.self, returning: Int.self) { g in
            for i in 0..<64 {
                g.addTask {
                    if i % 2 == 0 {
                        let x = await b0.finalValue
                        return dNN(x) == "nil" ? 1 : 0
                    }
                    let y = await b2.finalValue
                    return dNN(y) == "some(some(Node 7))" ? 1000 : 0
                }
            }
            var s = 0
            for await v in g { s += v }
            return s
        }
        p(c, "64 sarcini (32 nil, 32 vii): nil=\(r % 1000) viu=\(r / 1000)")
    case "oaspete":
        let a = Box<Int, Node??>(first: 0, value: nil, delay: delay)
        let x = await a.finalValue
        p(c, "nil=" + dNN(x))
        let bb = Box<Int, Node??>(first: 1, value: .some(nil), delay: delay)
        let y = await bb.finalValue
        p(c, "some-nil=" + dNN(y))
        let n = Node(3)
        let cc = Box<Int, Node??>(first: 2, value: .some(.some(n)), delay: delay)
        let z = await cc.finalValue
        p(c, "viu=" + dNN(z))
    case "pauza":
        p(c, "dorm")
        try? await Task.sleep(nanoseconds: 4_000_000_000)
    default:
        let k = Int(String(c.last!)) ?? -1
        switch String(c.dropLast()) {
        case "nn":
            let b = makeNN(k, delay: delay)
            let g = await b.finalValue
            p(c, "getter=" + dNN(g))
            let m = try! await b.value(fail: false)
            p(c, "metoda=" + dNN(m))
            p(c, "sincron=" + dNN(b.syncValue()))
            p(c, "getter-sincron=" + dNN(b.current))
            p(c, "initial=\(b.initialValue)")
            let g2 = await b.finalValue
            p(c, "din-nou=" + dNN(g2))
        case "tn":
            let b = makeTN(k, delay: delay)
            let g = await b.finalValue
            p(c, "getter=" + dTN(g))
            let m = try! await b.value(fail: false)
            p(c, "metoda=" + dTN(m))
            p(c, "sincron=" + dTN(b.syncValue()))
            p(c, "getter-sincron=" + dTN(b.current))
        case "io":
            let b = makeIO(k, delay: delay)
            let g = await b.finalValue
            p(c, "getter=" + dIO(g))
            let m = try! await b.value(fail: false)
            p(c, "metoda=" + dIO(m))
            p(c, "sincron=" + dIO(b.syncValue()))
        case "i":
            let b = makeI(k, delay: delay)
            let g = await b.finalValue
            p(c, "getter=\(g)")
            let m = try! await b.value(fail: false)
            p(c, "metoda=\(m) sincron=\(b.syncValue())")
        case "n":
            let b = makeN(k, delay: delay)
            let g = await b.finalValue
            p(c, "getter=" + dN(g))
            let m = try! await b.value(fail: false)
            p(c, "metoda=" + dN(m) + " sincron=" + dN(b.syncValue()))
        case "cls":
            let h = makeHolder(k, delay: delay)
            let g = await h.finalValue
            p(c, "getter=" + dNN(g))
        default:
            p(c, "caz-necunoscut")
        }
    }
    p(c, "viu=\(Node.live)")
}

@main struct GGGenClient {
    static func main() async {
        setvbuf(stdout, nil, _IOLBF, 0)
        var args = Array(CommandLine.arguments.dropFirst())
        var delay = false
        if args.first == "d" { delay = true; args.removeFirst() }
        for c in args { await one(c, delay) }
        p("gata", "viu=\(Node.live) SFARSIT")
    }
}
