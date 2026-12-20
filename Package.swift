// swift-tools-version: 5.9
// QuicUI over-the-air updates for iOS and macOS apps. Setup: https://docs.quicui.com/
import PackageDescription

let package = Package(
    name: "QuicUI",
    platforms: [.iOS(.v13), .macOS(.v11)],
    products: [.library(name: "QuicUI", targets: ["QuicUI"])],
    targets: [
        .binaryTarget(
            name: "QuicUI",
            url: "https://github.com/Ikolvi/quicui-ios/releases/download/0.1.3/QuicUI.xcframework.zip",
            checksum: "bf4304f549f96fc4cee9d500fd1168aca244142a33fffe314ff3b0e32ced924f"
        ),
    ]
)
