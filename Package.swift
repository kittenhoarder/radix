// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Read",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "Read",
            targets: ["Read"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/weichsel/ZIPFoundation.git", from: "0.9.0")
    ],
    targets: [
        .target(
            name: "Read",
            dependencies: ["ZIPFoundation"]
        ),
        .testTarget(
            name: "ReadTests",
            dependencies: ["Read"]
        ),
    ]
)














