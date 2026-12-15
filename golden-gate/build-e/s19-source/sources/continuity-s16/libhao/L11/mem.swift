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
