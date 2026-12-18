// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SilentGram",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SilentGramCore", targets: ["SilentGramCore"])
    ],
    targets: [
        .target(name: "SilentGramCore", path: "Sources/RedGramCore")
    ]
)
