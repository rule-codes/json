// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "json",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "JSON", targets: ["JSON"]),
        .library(
            name: "JSON Foundation Integration",
            targets: ["JSON Foundation Integration"]
        ),
        .library(name: "JSON Email Address", targets: ["JSON Email Address"]),
        .library(name: "JSON ISO 639", targets: ["JSON ISO 639"]),
    ],
    traits: [
        .trait(name: "EmailAddress_Standard"),
        .trait(name: "ISO_639"),
        .trait(name: "Stream"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/array",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/async-stream", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Coder", "Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Carrier", "Map"]),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Bit", "Ordinal", "Difference"]),
        .package(url: "https://github.com/rule-codes/span", branch: "main", traits: ["Iterator"]),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared", "Cursor"]),
        .package(url: "https://github.com/rule-codes/emailaddress-standard", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6531", branch: "main"),
    ],
    targets: [
        .target(
            name: "JSON",
            dependencies: [
                .product(name: "RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Array", package: "array"),
                .product(name: "Array Small Primitive", package: "array"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Byte", package: "byte"),
                .product(name: "Index", package: "index"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Either", package: "either"),
                .product(name: "Memory Small", package: "memory-allocation"),
                .product(name: "Async Stream", package: "async-stream"),
            ]
        ),
        .target(
            name: "JSON Foundation Integration",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder"),
            ]
        ),
        .target(
            name: "JSON Email Address",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Either", package: "either"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .target(
            name: "JSON ISO 639",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Either", package: "either"),
                .product(name: "ISO 639", package: "iso-639"),
            ]
        ),
        .testTarget(
            name: "JSON Tests",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Async Stream", package: "async-stream"),
            ]
        ),
        .testTarget(
            name: "JSON Foundation Integration Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Foundation Integration"),
            ]
        ),
        .testTarget(
            name: "JSON Email Address Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Email Address"),
                .product(name: "Either", package: "either"),
                .product(name: "EmailAddress Standard", package: "emailaddress-standard"),
                .product(name: "RFC 6531", package: "ietf-rfc-6531"),
            ]
        ),
        .testTarget(
            name: "JSON ISO 639 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON ISO 639"),
                .product(name: "Either", package: "either"),
                .product(name: "ISO 639", package: "iso-639"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
