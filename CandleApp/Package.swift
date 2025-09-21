// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CandleApp",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "CandleApp", targets: ["CandleApp"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.2.0"),
        .package(url: "https://github.com/apple/swift-nio", from: "2.0.0")
    ],
    targets: [
        .executableTarget(
            name: "CandleApp",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "NIO", package: "swift-nio")
            ]
        )
    ]
)