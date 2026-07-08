// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "MRZParser",
    platforms: [
        .iOS(.v16),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "MRZParser",
            targets: ["MRZParser"]
        ),
        .library(
            name: "MRTDParser",
            targets: ["MRTDParser"]
        ),
    ],
    targets: [
        .target(
            name: "MRZParser"
        ),
        .testTarget(
            name: "MRZParserTests",
            dependencies: ["MRZParser"]
        ),
        .target(
            name: "MRTDParser",
            dependencies: ["MRZParser"]
        ),
        .testTarget(
            name: "MRTDParserTests",
            dependencies: ["MRTDParser", "MRZParser"]
        )
    ],
    swiftLanguageModes: [.v6]
)
