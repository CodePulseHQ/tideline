// swift-tools-version:6.0
//
// Swift 6.0 is a real floor, not a default. The test target uses swift-testing
// (`import Testing`, `@Suite`, `#expect`), which is bundled from 6.0 onward, so
// a 5.x toolchain cannot build the tests whatever the tools-version says. The
// review of this fixture flagged an earlier claim that it builds on 5.x; that
// claim was wrong and this comment replaces it. The worker image ships Swift
// 6.0.3, so this matches the toolchain the reviewer actually runs.
import PackageDescription

let package = Package(
    name: "Tideline",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Tideline", targets: ["Tideline"]),
    ],
    targets: [
        .target(name: "Tideline"),
        .testTarget(name: "TidelineTests", dependencies: ["Tideline"]),
    ]
)
