import Foundation
struct P: Codable, Equatable { var name: String; var v: [Double] }
let p = P(name: "gg", v: (1...1000).map { 1.0 / Double($0 * $0) })
let d = try! JSONEncoder().encode(p); let q = try! JSONDecoder().decode(P.self, from: d)
let s = (q.v.reduce(0, +) * 6).squareRoot()
let g = DispatchGroup(); var total = 0; let lock = NSLock()
for i in 0..<8 { DispatchQueue.global().async(group: g) { lock.lock(); total += i; lock.unlock() } }
g.wait()
print("OK_GG swift eq=\(p == q) pi≈\(String(format: "%.3f", s)) gcd=\(total)")
exit(p == q && total == 28 ? 0 : 1)
