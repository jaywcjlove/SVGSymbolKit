// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SVGSymbolKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "SVGSymbolKit",
            targets: ["SVGSymbolKit"]
        ),
    ],
    targets: [
        .target(
            name: "SVGSymbolKit",
            path: "Sources/SVGSymbolKit"
        ),
        .testTarget(
            name: "SVGSymbolKitTests",
            dependencies: ["SVGSymbolKit"],
            path: "Tests/SVGSymbolKitTests"
        ),
    ]
)