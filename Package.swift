// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SignupCards",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "SignupCards",
            targets: ["SignupCards"]),
    ],
    dependencies: [
        .package(url: "https://github.com/WeTransfer/Mocker.git", .upToNextMajor(from: "3.0.0"))
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "SignupCards", 
            resources: [.copy("PrivacyInfo.xcprivacy")]),
        .testTarget(
            name: "SignupCardsTests",
            dependencies: ["SignupCards", "Mocker"]),
    ],
    swiftLanguageVersions: [.v5]
)
