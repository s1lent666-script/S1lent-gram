// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "S1lentGram",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "S1lentGramCore", targets: ["S1lentGramCore"])
    ],
    targets: [
        .target(name: "S1lentGramCore", path: "Sources/RedGramCore"),
        .testTarget(
            name: "S1lentGramCoreTests",
            dependencies: ["S1lentGramCore"],
            path: "Tests/S1lentGramCoreTests"
        )
    ]
)
