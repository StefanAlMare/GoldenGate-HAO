// GG-C2 guest work (arm64e Swift), runtime revision 2 timings: dictionaries, sorting, sets and strings over
// 60000 structs. Prints a checksum on stdout and its milliseconds on stderr.
import Foundation
struct P: Hashable { var a: Int; var b: Int; var s: String }
func run() -> Int {
    var d = [Int: P](); var arr = [P]()
    for i in 0..<60000 { let p = P(a: i &* 7919 % 10007, b: i, s: "k\(i % 977)"); d[i] = p; arr.append(p) }
    arr.sort { ($0.a, $0.s) < ($1.a, $1.s) }
    var set = Set<P>(); for p in arr where p.a % 3 == 0 { set.insert(p) }
    var acc = 0; for (k, v) in d where k % 5 == 0 { acc &+= v.a &* v.b }
    let joined = arr.prefix(5000).map { $0.s }.joined(separator: ",")
    let words = joined.split(separator: ",").map { String($0) }
    var counts = [String: Int](); for w in words { counts[w, default: 0] += 1 }
    return acc &+ set.count &+ counts.count &+ joined.count
}
let t0 = Date(); let r = run(); let dt = Date().timeIntervalSince(t0)
print("result", r)
FileHandle.standardError.write("ms \(Int(dt * 1000))\n".data(using: .utf8)!)
