// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TextPlusPlus",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "TextPlusPlus",
            targets: ["TextPlusPlus"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "TextPlusPlus",
            dependencies: [],
            path: "Sources/TextPlusPlus"
        )
    ]
)

