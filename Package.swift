// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SignupCards",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "SignupCards", targets: ["SignupCards"]),
    ],
    targets: [
        .target(name: "SignupCards", resources: [.copy("PrivacyInfo.xcprivacy")]),
        .testTarget(name: "SignupCardsTests", dependencies: ["SignupCards"]),
    ]
)
