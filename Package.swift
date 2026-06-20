// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KillerPDF",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "KillerPDF",
            path: "Sources/KillerPDF"
        )
    ]
)
