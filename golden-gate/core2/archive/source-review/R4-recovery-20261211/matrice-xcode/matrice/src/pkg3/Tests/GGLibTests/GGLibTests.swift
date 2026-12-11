import Testing
@testable import GGLib
@Test func sum() { #expect(ggSum(100) == 5050) }
@Test func vec() { #expect(GGVec(1, 2) + GGVec(3, 4) == GGVec(4, 6)) }
