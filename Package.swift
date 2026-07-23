// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "QuickLookConfig",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        // Rendering logic shared by the Quick Look extension and the host app.
        // The app and the extension are built with the XcodeGen-generated .xcodeproj,
        // but this shared logic can be built and tested with SwiftPM on its own.
        .library(name: "QuickLookConfigKit", targets: ["QuickLookConfigKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/raspu/Highlightr", from: "2.3.0"),
    ],
    targets: [
        .target(
            name: "QuickLookConfigKit",
            dependencies: [
                .product(name: "Highlightr", package: "Highlightr"),
            ],
            path: "Sources/QuickLookConfigKit"
        ),
    ]
)
