// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PullOverXUI",
    platforms: [.iOS(.v16)],
    products: [.library(name: "PullOverXUI", targets: ["PullOverXUI"])],
    targets: [
        .target(name: "PullOverXUI"),
        .testTarget(name: "PullOverXUITests", dependencies: ["PullOverXUI"])
    ]
)
