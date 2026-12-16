// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TreinoCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "TreinoCore", targets: ["TreinoCore"]),
        .executable(name: "previa", targets: ["previa"])
    ],
    targets: [
        .target(name: "TreinoCore", path: "Sources/TreinoCore"),
        .executableTarget(name: "previa", dependencies: ["TreinoCore"], path: "Sources/previa"),
        .testTarget(name: "TreinoCoreTests", dependencies: ["TreinoCore"], path: "Tests/TreinoCoreTests")
    ]
)