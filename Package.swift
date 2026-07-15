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
            name: "MRZParsingUtilities",
            targets: ["MRZParsingUtilities"]
        ),
        .library(
            name: "MRTDParser",
            targets: ["MRTDParser"]
        )
    ],
    targets: [
        .target(
            name: "MRZParsingUtilities"
        ),
        .testTarget(
            name: "MRZParsingUtilitiesTests",
            dependencies: ["MRZParsingUtilities"]
        ),
        .target(
            name: "MRTDParser",
            dependencies: ["MRZParsingUtilities"]
        ),
        .testTarget(
            name: "MRTDParserTests",
            dependencies: ["MRTDParser", "MRZParsingUtilities"]
        )
    ],
    swiftLanguageModes: [.v6]
)
