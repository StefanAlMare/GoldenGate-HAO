public func ggSum(_ n: Int) -> Int { (1...n).reduce(0, +) }
public struct GGVec: Equatable { public var x: Double, y: Double; public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
  public static func + (a: GGVec, b: GGVec) -> GGVec { GGVec(a.x + b.x, a.y + b.y) } }
