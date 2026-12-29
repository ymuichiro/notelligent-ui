// swift-tools-version: 5.9
import PackageDescription

let package: Package = Package(
  name: "NotelligentUI",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [
    .library(name: "NotelligentUI", targets: ["NotelligentUI"])
  ],
  targets: [
    .target(name: "NotelligentUI"),
    .testTarget(name: "NotelligentUITests", dependencies: ["NotelligentUI"]),
  ]
)
