// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MRZParser",
    platforms: [
        .iOS(.v16),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "MRTDParser",
            targets: ["MRTDParser"]
        ),
        .library(
            name: "MRZParsingUtilities",
            targets: ["MRZParsingUtilities"]
        )
    ],
    targets: [
        .target(
            name: "MRTDParser",
            dependencies: ["MRZParsingUtilities"]
        ),
        .testTarget(
            name: "MRTDParserTests",
            dependencies: ["MRTDParser", "MRZParsingUtilities"]
        ),
        .target(
            name: "MRZParsingUtilities"
        ),
        .testTarget(
            name: "MRZParsingUtilitiesTests",
            dependencies: ["MRZParsingUtilities"]
        )
    ],
    swiftLanguageModes: [.v6]
)
