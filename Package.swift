// swift-tools-version: 5.9
// QuicUI over-the-air updates for iOS and macOS apps. Setup: https://docs.quicui.com/
import PackageDescription

let package = Package(
    name: "QuicUI",
    platforms: [.iOS(.v13), .macOS(.v11)],
    products: [.library(name: "QuicUI", targets: ["QuicUI", "QuicUIPrivacy", "QuicUIAssets"])],
    targets: [
        .binaryTarget(
            name: "QuicUI",
            url: "https://github.com/Ikolvi/quicui-ios/releases/download/0.1.6/QuicUI.xcframework.zip",
            checksum: "7fbe997f3ba2ba6db9ebab4487deec47f8309745f112d4d51906e039b535b42b"
        ),
        // The SDK's privacy manifest (required-reason APIs: disk space, file timestamps, boot time).
        .target(name: "QuicUIPrivacy", path: "Privacy", resources: [.copy("PrivacyInfo.xcprivacy")]),
        // Images and strings from patches: `quicui release` / `quicui patch` import it into the app's Swift files.
        .target(name: "QuicUIAssets", dependencies: ["QuicUI"], path: "Assets"),
    ]
)
