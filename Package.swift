// swift-tools-version: 6.2
// Kaleido: a UI-only SwiftUI showcase for the iOS Simulator (no backend, no network).
// Build and run in the sims simulator on Omarchy: ~/dev/omarchy-apple-dev/sim-run.sh
import PackageDescription

let package = Package(
    name: "Kaleido",
    platforms: [.iOS("26.0")],
    products: [
        .library(name: "Kaleido", targets: ["Kaleido"]),
    ],
    targets: [
        .target(
            name: "Kaleido",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
