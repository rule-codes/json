// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "fuzz",
    platforms: [.macOS(.v27)],
    dependencies: [
        .package(path: "../..", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "Fuzz Coded",
            dependencies: [
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Byte", package: "byte"),
            ],
            swiftSettings: [.unsafeFlags(["-parse-as-library"])],
            linkerSettings: [.unsafeFlags(["-sanitize=fuzzer"])]
        ),
        .executableTarget(
            name: "Fuzz Codable",
            dependencies: [
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Standard Library Integration", package: "json"),
                .product(name: "Byte", package: "byte"),
            ],
            swiftSettings: [.unsafeFlags(["-parse-as-library"])],
            linkerSettings: [.unsafeFlags(["-sanitize=fuzzer"])]
        ),
    ],
    swiftLanguageModes: [.v6]
)
