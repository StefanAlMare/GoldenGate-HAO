// GGGen — bibliotecă NATIVĂ x86_64 de probă (GG-GENRES-R1). Model: SharingCore.SFProgressTask<A, B>.finalValue : B { get async }
public final class Node: @unchecked Sendable {
    public static var live = 0
    public let id: Int
    public init(_ id: Int) { self.id = id; Node.live += 1 }
    deinit { Node.live -= 1 }
}

public enum GGErr: Error { case e }

@inline(never) func pause(_ delay: Bool) async {
    if delay { try? await Task.sleep(nanoseconds: 2_000_000) }
}

public struct Box<A, B> {
    let first: A
    let stored: B
    let delay: Bool
    public init(first: A, value: B, delay: Bool) { self.first = first; self.stored = value; self.delay = delay }
    public var finalValue: B { get async { await pause(delay); return stored } }
    public func value(fail: Bool) async throws -> B {
        await pause(delay)
        if fail { throw GGErr.e }
        return stored
    }
    public func syncValue() -> B { stored }
    public var current: B { stored }
    public var initialValue: A { first }
}
extension Box: @unchecked Sendable {}

public final class Holder<A, B>: @unchecked Sendable {
    let first: A
    let stored: B
    let delay: Bool
    public init(first: A, value: B, delay: Bool) { self.first = first; self.stored = value; self.delay = delay }
    public var finalValue: B { get async { await pause(delay); return stored } }
}

// valori făcute de codul NATIV (reprezentarea x86_64)
public func makeNN(_ k: Int, delay: Bool) -> Box<Int, Node??> {
    var v: Node?? = Optional<Optional<Node>>.none
    if k == 1 { v = Optional<Optional<Node>>.some(Optional<Node>.none) }
    if k == 2 { v = Optional<Optional<Node>>.some(Optional<Node>.some(Node(7))) }
    return Box(first: k, value: v, delay: delay)
}
public func makeTN(_ k: Int, delay: Bool) -> Box<Int, (Int, Node?)?> {
    var v: (Int, Node?)? = nil
    if k == 1 { let n: Node? = nil; v = (2, n) }
    if k == 2 { let n: Node? = Node(8); v = (2, n) }
    return Box(first: k, value: v, delay: delay)
}
public func makeIO(_ k: Int, delay: Bool) -> Box<Int, Int?> {
    var v: Int? = nil
    if k == 1 { v = 2 }
    if k == 2 { v = 1 }
    return Box(first: k, value: v, delay: delay)
}
public func makeI(_ v: Int, delay: Bool) -> Box<Int, Int> { Box(first: v, value: v, delay: delay) }
public func makeN(_ k: Int, delay: Bool) -> Box<Int, Node?> {
    var v: Node? = nil
    if k != 0 { v = Node(9) }
    return Box(first: k, value: v, delay: delay)
}
public func makeHolder(_ k: Int, delay: Bool) -> Holder<Int, Node??> {
    var v: Node?? = Optional<Optional<Node>>.none
    if k == 1 { v = Optional<Optional<Node>>.some(Optional<Node>.none) }
    if k == 2 { v = Optional<Optional<Node>>.some(Optional<Node>.some(Node(6))) }
    return Holder(first: k, value: v, delay: delay)
}
