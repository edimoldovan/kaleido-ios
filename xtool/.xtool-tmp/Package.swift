// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "Kaleido-Builder",
    platforms: [
        .iOS("26.0"),
    ],
    dependencies: [
        .package(name: "RootPackage", path: "../.."),
    ],
    targets: [
        .executableTarget(
    name: "Kaleido-App",
    dependencies: [
        .product(name: "Kaleido", package: "RootPackage"),
    ],
    linkerSettings:         [
            .unsafeFlags([
                "-Xlinker", "-rpath", "-Xlinker", "@executable_path/Frameworks",
            ]),
        ]
)
    ]
)
