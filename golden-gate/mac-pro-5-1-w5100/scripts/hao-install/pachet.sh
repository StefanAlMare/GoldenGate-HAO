# pachetul mic pentru "swift test" (XCTest si Testing) si judecata raspunsului; folosit de dovada.sh si dupa.sh
pachet() { mkdir -p "$1/Sources/GGK" "$1/Tests/GGKTests" "$A/tmp" "$A/cache" && cd "$1" || return 1
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "GGK", targets: [.target(name: "GGK"), .testTarget(name: "GGKTests", dependencies: ["GGK"])])\n' > Package.swift
printf 'public func aduna(_ a: Int, _ b: Int) -> Int { a + b }\n' > Sources/GGK/a.swift
printf 'import XCTest\nimport GGK\nfinal class A: XCTestCase { func testAduna() { XCTAssertEqual(aduna(40, 2), 42) } }\n' > Tests/GGKTests/a.swift
printf 'import Testing\nimport GGK\n@Test func adunaNou() { #expect(aduna(40, 2) == 42) }\n' > Tests/GGKTests/b.swift; }
judeca() { local x=RAU t=RAU; grep -q 'Executed 1 test, with 0 failures' "$1" && x=BUN; grep -qE 'Test run with 1 test.* passed' "$1" && t=BUN
  echo "  swift test, XCTest: $x"; echo "  swift test, Testing: $t"; echo "  cod: $2"; [ "$2$x$t" = 0BUNBUN ] || { grep -vE '^\[[0-9]+ / ' "$1" | tail -25 | cut -c1-900; return 1; }; }
