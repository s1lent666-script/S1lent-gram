// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RedGram",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "RedGramCore", targets: ["RedGramCore"])
    ],
    targets: [
        .target(name: "RedGramCore")
    ]
)
