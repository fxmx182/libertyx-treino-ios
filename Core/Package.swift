// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TreinoCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "TreinoCore", targets: ["TreinoCore"])
    ],
    targets: [
        .target(name: "TreinoCore", path: "Sources/TreinoCore"),
        .testTarget(name: "TreinoCoreTests", dependencies: ["TreinoCore"], path: "Tests/TreinoCoreTests")
    ]
)