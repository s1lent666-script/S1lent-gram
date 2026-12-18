// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "S1lentGram",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "S1lentGramCore", targets: ["S1lentGramCore"])
    ],
    targets: [
        // Keep the portable package-validation model independently testable on CI.
        // The full SwiftUI application is built by the Xcode project.
        .target(
            name: "S1lentGramCore",
            path: "Sources/RedGramCore",
            sources: ["Plugin.swift"]
        ),
        .testTarget(
            name: "S1lentGramCoreTests",
            dependencies: ["S1lentGramCore"],
            path: "Tests/S1lentGramCoreTests"
        )
    ]
)
