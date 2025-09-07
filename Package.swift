// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SwiftQuirc",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6)
    ],
    products: [
        .library(
            name: "SwiftQuirc",
            targets: ["SwiftQuirc"]),
    ],
    dependencies: [
        .package(url: "https://github.com/tayloraswift/swift-png", from: "4.4.9"),
        .package(url: "https://github.com/tayloraswift/swift-jpeg", from: "2.0.0")
    ],
    targets: [
        .target(
            name: "CQuirc",
            sources: [
                "quirc/lib/quirc.c",
                "quirc/lib/decode.c", 
                "quirc/lib/identify.c",
                "quirc/lib/version_db.c",
                "quirc_wrapper.c"
            ],
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("quirc/lib")
            ]
        ),
        .target(
            name: "SwiftQuirc",
            dependencies: ["CQuirc"]
        ),
        .testTarget(
            name: "SwiftQuircTests",
            dependencies: [
                "SwiftQuirc",
                .product(name: "PNG", package: "swift-png"),
                .product(name: "JPEG", package: "swift-jpeg"),
                .product(name: "JPEGSystem", package: "swift-jpeg")
            ],
            resources: [
                .process("example_1.png"),
                .process("example_1.jpeg")
            ]
        ),
    ]
)
