// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "EasyRouter",
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "EasyRouter", targets: ["EasyRouter"]),
    ],
    dependencies: [
        .package(url: "https://github.com/nalexn/ViewInspector.git", exact: "0.10.3")
    ],
    targets: [
        .target(name: "EasyRouter"),
        .testTarget(name: "EasyRouterTests", dependencies: ["EasyRouter", "ViewInspector"]),
    ]
)
