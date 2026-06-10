// swift-tools-version: 5.9

// MyChart Mock — a SwiftUI recreation of the MyChart patient portal UI.
// Open this .swiftpm folder directly in Xcode (or Swift Playgrounds) and press Run.

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "MyChartMock",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .iOSApplication(
            name: "MyChart Mock",
            targets: ["AppModule"],
            bundleIdentifier: "com.example.mychart-mock",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .heart),
            accentColor: .presetColor(.red),
            supportedDeviceFamilies: [
                .phone,
                .pad
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
