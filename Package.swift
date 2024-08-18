// swift-tools-version:5.10
import PackageDescription

var packages: [Package.Dependency] = [
    .package(url: "https://github.com/vapor/vapor.git", from: "4.102.0")
]

var products: [Target.Dependency] = [
    .product(name: "Vapor", package: "vapor")
]

let package = Package(
    name: "vpnbot-core",
    platforms: [
       .macOS(.v13)
    ],
    dependencies: packages,
    targets: [
        .executableTarget(
            name: "App",
            dependencies: products,
            swiftSettings: [
                .unsafeFlags(["-cross-module-optimization"], .when(configuration: .release))
            ]
        ),
        .testTarget(name: "AppTests", dependencies: [
            .target(name: "App"),
            .product(name: "XCTVapor", package: "vapor"),

            // Workaround for https://github.com/apple/swift-package-manager/issues/6940
            .product(name: "Vapor", package: "vapor"),
        ])
    ]
)
