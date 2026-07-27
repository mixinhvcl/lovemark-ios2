// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LoveMarkIOS",
    defaultLocalization: "vi",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "LoveMarkIOS",
            targets: ["LoveMarkIOS"]),
    ],
    dependencies: [
        // Firebase iOS SDK
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.19.0"),
        // Mapbox Maps iOS SDK
        .package(url: "https://github.com/mapbox/mapbox-maps-ios.git", from: "11.2.0")
    ],
    targets: [
        .target(
            name: "LoveMarkIOS",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseDatabase", package: "firebase-ios-sdk"),
                .product(name: "MapboxMaps", package: "mapbox-maps-ios")
            ],
            path: "LoveMarkIOS"
        )
    ]
)
