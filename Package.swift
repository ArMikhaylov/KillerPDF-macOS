// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MVP-PDFSource",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MVP-PDFSource",
            path: "Sources/MVP-PDFSource"
        )
    ]
)
