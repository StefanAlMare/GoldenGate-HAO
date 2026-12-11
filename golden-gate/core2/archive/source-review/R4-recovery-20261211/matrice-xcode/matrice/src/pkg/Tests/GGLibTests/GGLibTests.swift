import XCTest
@testable import GGLib
final class GGLibTests: XCTestCase {
  func testSum() { XCTAssertEqual(ggSum(100), 5050) }
  func testVec() { XCTAssertEqual(GGVec(1, 2) + GGVec(3, 4), GGVec(4, 6)) }
}
