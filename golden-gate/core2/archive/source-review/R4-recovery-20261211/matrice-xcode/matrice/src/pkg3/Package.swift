// swift-tools-version:6.0
import PackageDescription
let package = Package(name: "GGPkg", platforms: [.macOS(.v15)],
  targets: [.target(name: "GGLib"), .executableTarget(name: "GGPkg", dependencies: ["GGLib"]), .testTarget(name: "GGLibTests", dependencies: ["GGLib"])])
