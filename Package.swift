// swift-tools-version: 6.4

import CompilerPluginSupport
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
        .library(name: "JSON Standard Library Integration", targets: ["JSON Standard Library Integration"]),
        .library(name: "JSON Macros", targets: ["JSON Macros"]),
        .library(
            name: "JSON Foundation Integration",
            targets: ["JSON Foundation Integration"]
        ),
        .library(name: "JSON IETF RFC 3339", targets: ["JSON IETF RFC 3339"]),
        .library(name: "JSON IETF RFC 3986", targets: ["JSON IETF RFC 3986"]),
        .library(name: "JSON IETF RFC 6838", targets: ["JSON IETF RFC 6838"]),
        .library(name: "JSON IETF RFC 2183", targets: ["JSON IETF RFC 2183"]),
        .library(name: "JSON IETF RFC 4648", targets: ["JSON IETF RFC 4648"]),
        .library(name: "JSON IETF RFC 5322", targets: ["JSON IETF RFC 5322"]),
        .library(name: "JSON IETF RFC 5646", targets: ["JSON IETF RFC 5646"]),
        .library(name: "JSON ISO 639", targets: ["JSON ISO 639"]),
        .library(name: "JSON ISO 9945", targets: ["JSON ISO 9945"]),
        .library(name: "JSON Microsoft Windows 32", targets: ["JSON Microsoft Windows 32"]),
        .library(name: "JSON ISO 3166", targets: ["JSON ISO 3166"]),
        .library(name: "JSON ISO 8601", targets: ["JSON ISO 8601"]),
        .library(name: "JSON ISO 4217", targets: ["JSON ISO 4217"]),
        .library(name: "JSON Slug", targets: ["JSON Slug"]),
        .library(name: "JSON CommonMark", targets: ["JSON CommonMark"]),
        .library(name: "JSON Tagged", targets: ["JSON Tagged"]),
        .library(name: "JSON Time", targets: ["JSON Time"]),
        .library(name: "JSON Text", targets: ["JSON Text"]),
        .library(name: "JSON Version", targets: ["JSON Version"]),
        .library(name: "JSON Domain", targets: ["JSON Domain"]),
        .library(name: "JSON Operation", targets: ["JSON Operation"]),
        .library(name: "JSON Decimal", targets: ["JSON Decimal"]),
        .library(name: "JSON IETF RFC 4291", targets: ["JSON IETF RFC 4291"]),
        .library(name: "JSON IETF RFC 6570", targets: ["JSON IETF RFC 6570"]),
        .library(name: "JSON IETF RFC 791", targets: ["JSON IETF RFC 791"]),
        .library(name: "JSON IETF RFC 9562", targets: ["JSON IETF RFC 9562"]),
        .library(name: "JSON Test Support", targets: ["JSON Test Support"]),
    ],
    traits: [
        .trait(name: "IETF_RFC_2183", description: "JSON IETF RFC 2183, which codes a MIME file name as its text"),
        .trait(name: "IETF_RFC_6838", description: "JSON IETF RFC 6838, which codes a media type as its text"),
        .trait(name: "IETF_RFC_3339"),
        .trait(name: "IETF_RFC_3986"),
        .trait(name: "IETF_RFC_4648", description: "JSON IETF RFC 4648, which codes Base64 bytes as their text"),
        .trait(name: "IETF_RFC_5322"),
        .trait(name: "IETF_RFC_5646"),
        .trait(name: "ISO_639"),
        .trait(name: "ISO_3166"),
        .trait(name: "ISO_4217"),
        .trait(name: "ISO_8601"),
        .trait(name: "ISO_9945", description: "JSON ISO 9945, which codes a file name as its text"),
        .trait(name: "Microsoft_Windows_32", description: "JSON Microsoft Windows 32, which codes a Windows file name as its text"),
        .trait(name: "Macros", description: "JSON Macros, which take swift-syntax"),
        .trait(name: "Operation", description: "JSON Operation, which takes operation"),
        .trait(name: "Slug"),
        .trait(name: "CommonMark", description: "JSON CommonMark, which codes a CommonMark document as its CommonMark text"),
        .trait(name: "Tagged"),
        .trait(name: "Time"),
        .trait(name: "Text", description: "JSON Text, which codes a line number and takes text"),
        .trait(name: "Version", description: "JSON Version, which codes a tools version and an opaque version as their text and takes version"),
        .trait(name: "Domain"),
        .trait(name: "Foundation", description: "JSON Foundation Integration, which reads and writes what Foundation's JSON coders write"),
        .trait(name: "Decimal", description: "JSON Decimal, which codes a decimal number as its text"),
        .trait(name: "IETF_RFC_4291", description: "JSON IETF RFC 4291, which codes an IPv6 address as its text"),
        .trait(name: "IETF_RFC_6570", description: "JSON IETF RFC 6570, which codes a URI template as its text"),
        .trait(name: "IETF_RFC_791", description: "JSON IETF RFC 791, which codes an IPv4 address as its text"),
        .trait(name: "IETF_RFC_9562", description: "JSON IETF RFC 9562, which codes a UUID as its text"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/lexer", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Coder", "Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Carrier", "Map", "Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-4217", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9945", branch: "main", traits: ["File"]),
        .package(
            url: "https://github.com/rule-codes/microsoft-windows-32",
            branch: "main",
            traits: [.trait(name: "File", condition: .when(traits: ["Microsoft_Windows_32"]))]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2183", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6838", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-3986",
            branch: "main",
            traits: [.trait(name: "Coder", condition: .when(traits: ["IETF_RFC_3986"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-4648",
            branch: "main",
            traits: [.trait(name: "Coder", condition: .when(traits: ["IETF_RFC_4648"]))]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/domain", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/operation", branch: "main"),
        .package(url: "https://github.com/rule-codes/slug", branch: "main"),
        .package(url: "https://github.com/rule-codes/commonmark", branch: "main"),
        .package(url: "https://github.com/rule-codes/markdown", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/stream", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
        .package(url: "https://github.com/rule-codes/version", branch: "main", traits: ["Parser"]),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/decimal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6570", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-9562",
            branch: "main",
            traits: [.trait(name: "Coder", condition: .when(traits: ["IETF_RFC_9562"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-8949",
            branch: "main",
            traits: [
                .trait(name: "IETF_RFC_3986", condition: .when(traits: ["IETF_RFC_3986"])),
                .trait(name: "IETF_RFC_4648", condition: .when(traits: ["IETF_RFC_4648"])),
                .trait(name: "IETF_RFC_9562", condition: .when(traits: ["IETF_RFC_9562"])),
                .trait(name: "Tagged", condition: .when(traits: ["Tagged"])),
                .trait(name: "Text", condition: .when(traits: ["Text"])),
                .trait(name: "Time", condition: .when(traits: ["Time"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "JSON",
            dependencies: [
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Lexer", package: "lexer"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Byte", package: "byte"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Either", package: "either"),
                .product(name: "Stream", package: "stream"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .macro(
            name: "JSON Macros Implementation",
            dependencies: [
                .product(name: "Coder Macro Support", package: "coder", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macros"])),
            ]
        ),
        .target(
            name: "JSON Macros",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Macros"])),
                .target(name: "JSON Macros Implementation"),
            ]
        ),
        .target(
            name: "JSON Standard Library Integration",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
            ]
        ),
        .target(
            name: "JSON Foundation Integration",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Standard Library Integration", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["Foundation"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Foundation"])),
            ]
        ),
        .target(
            name: "JSON ISO 639",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_639"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["ISO_639"])),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["ISO_639"])),
            ]
        ),
        .target(
            name: "JSON ISO 3166",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_3166"])),
                .product(name: "ISO 3166-1", package: "iso-3166-1", condition: .when(traits: ["ISO_3166"])),
                .product(name: "ISO 3166-2", package: "iso-3166-2", condition: .when(traits: ["ISO_3166"])),
            ]
        ),
        .target(
            name: "JSON ISO 4217",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_4217"])),
                .product(name: "ISO 4217", package: "iso-4217", condition: .when(traits: ["ISO_4217"])),
            ]
        ),
        .target(
            name: "JSON ISO 8601",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_8601"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 3339",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_3339"])),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["IETF_RFC_3339"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 3986",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 2183",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_2183"])),
                .product(name: "IETF RFC 2183", package: "ietf-rfc-2183", condition: .when(traits: ["IETF_RFC_2183"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 6838",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_6838"])),
                .product(name: "IETF RFC 6838", package: "ietf-rfc-6838", condition: .when(traits: ["IETF_RFC_6838"])),
            ]
        ),
        .target(
            name: "JSON Domain",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Domain"])),
                .product(name: "Domain", package: "domain", condition: .when(traits: ["Domain"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 4648",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4648"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["IETF_RFC_4648"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 5322",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_5322"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["IETF_RFC_5322"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["IETF_RFC_5322"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["IETF_RFC_5322"])),
            ]
        ),
        .target(
            name: "JSON ISO 9945",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_9945"])),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
            ]
        ),
        .target(
            name: "JSON Microsoft Windows 32",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Microsoft_Windows_32"])),
                .product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32", condition: .when(platforms: [.windows], traits: ["Microsoft_Windows_32"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 5646",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_5646"])),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646", condition: .when(traits: ["IETF_RFC_5646"])),
            ]
        ),
        .target(
            name: "JSON Slug",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Slug"])),
                .product(name: "Slug", package: "slug", condition: .when(traits: ["Slug"])),
            ]
        ),
        .target(
            name: "JSON CommonMark",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["CommonMark"])),
                .product(name: "CommonMark", package: "commonmark", condition: .when(traits: ["CommonMark"])),
                .product(name: "Markdown", package: "markdown", condition: .when(traits: ["CommonMark"])),
            ]
        ),
        .target(
            name: "JSON Tagged",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Tagged"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
            ]
        ),
        .target(
            name: "JSON Time",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Time"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Time"])),
            ]
        ),
        .target(
            name: "JSON Text",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Text"])),
                .product(name: "Text", package: "text", condition: .when(traits: ["Text"])),
            ]
        ),
        .target(
            name: "JSON Version",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Version"])),
                .product(name: "Version", package: "version", condition: .when(traits: ["Version"])),
            ]
        ),
        .target(
            name: "JSON Operation",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Operation"])),
                .product(name: "Operation", package: "operation", condition: .when(traits: ["Operation"])),
            ]
        ),
        .target(
            name: "JSON Decimal",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Decimal"])),
                .product(name: "Decimal", package: "decimal", condition: .when(traits: ["Decimal"])),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259", condition: .when(traits: ["Decimal"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 4291",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291", condition: .when(traits: ["IETF_RFC_4291"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 6570",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_6570"])),
                .product(name: "IETF RFC 6570", package: "ietf-rfc-6570", condition: .when(traits: ["IETF_RFC_6570"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 791",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_791"])),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791", condition: .when(traits: ["IETF_RFC_791"])),
            ]
        ),
        .target(
            name: "JSON IETF RFC 9562",
            dependencies: [
                .target(name: "JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_9562"])),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562", condition: .when(traits: ["IETF_RFC_9562"])),
            ]
        ),
        .target(
            name: "JSON Test Support",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Operation"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "JSON Operation Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON Operation"),
                .target(name: "JSON Standard Library Integration"),
                .target(name: "JSON Test Support"),
                .product(name: "Operation", package: "operation", condition: .when(traits: ["Operation"])),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Operation"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Operation"])),
            ]
        ),
        .testTarget(
            name: "JSON Tests",
            dependencies: [
                .product(name: "Coder Test Support", package: "coder"),
                .product(name: "IETF RFC 8949", package: "ietf-rfc-8949", condition: .when(traits: ["Macros"])),
                .target(name: "JSON IETF RFC 3986"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IETF RFC 8949 IETF RFC 3986", package: "ietf-rfc-8949", condition: .when(traits: ["IETF_RFC_3986"])),
                .target(name: "JSON IETF RFC 4648"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["IETF_RFC_4648"])),
                .product(name: "IETF RFC 8949 IETF RFC 4648", package: "ietf-rfc-8949", condition: .when(traits: ["IETF_RFC_4648"])),
                .target(name: "JSON IETF RFC 9562"),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562", condition: .when(traits: ["IETF_RFC_9562"])),
                .product(name: "IETF RFC 8949 IETF RFC 9562", package: "ietf-rfc-8949", condition: .when(traits: ["IETF_RFC_9562"])),
                .target(name: "JSON Tagged"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
                .product(name: "IETF RFC 8949 Tagged", package: "ietf-rfc-8949", condition: .when(traits: ["Tagged"])),
                .target(name: "JSON Text"),
                .product(name: "Text", package: "text", condition: .when(traits: ["Text"])),
                .product(name: "IETF RFC 8949 Text", package: "ietf-rfc-8949", condition: .when(traits: ["Text"])),
                .target(name: "JSON Time"),
                .product(name: "Time", package: "time", condition: .when(traits: ["Time"])),
                .product(name: "IETF RFC 8949 Time", package: "ietf-rfc-8949", condition: .when(traits: ["Time"])),
                .target(name: "JSON Standard Library Integration"),
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["Macros"])),
                .target(name: "JSON"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Either", package: "either"),
                .product(name: "Coder", package: "coder"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Lexer", package: "lexer"),
                .target(name: "JSON Macros"),
                .target(name: "JSON Test Support"),
                .product(name: "Stream Test Support", package: "stream"),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Macros"])),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            exclude: ["Fixtures"]
        ),
        .testTarget(
            name: "JSON Standard Library Integration Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON Test Support"),
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["Macros"])),
                .target(name: "JSON Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "JSON Macros Tests",
            dependencies: [
                .target(name: "JSON Macros Implementation"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macros"])),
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
            name: "JSON ISO 639 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON ISO 639"),
                .product(name: "Either", package: "either", condition: .when(traits: ["ISO_639"])),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["ISO_639"])),
            ]
        ),
        .testTarget(
            name: "JSON ISO 3166 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON ISO 3166"),
                .product(name: "ISO 3166-1", package: "iso-3166-1", condition: .when(traits: ["ISO_3166"])),
                .product(name: "ISO 3166-2", package: "iso-3166-2", condition: .when(traits: ["ISO_3166"])),
            ]
        ),
        .testTarget(
            name: "JSON ISO 4217 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["ISO_4217"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON ISO 4217"),
                .product(name: "ISO 4217", package: "iso-4217", condition: .when(traits: ["ISO_4217"])),
            ]
        ),
        .testTarget(
            name: "JSON ISO 8601 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["ISO_8601"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON ISO 8601"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 3339 Tests",
            dependencies: [
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["IETF_RFC_3339"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON IETF RFC 3339"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["IETF_RFC_3339"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 3986 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["IETF_RFC_3986"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON IETF RFC 3986"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 2183 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["IETF_RFC_2183"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON IETF RFC 2183"),
                .product(name: "IETF RFC 2183", package: "ietf-rfc-2183", condition: .when(traits: ["IETF_RFC_2183"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 6838 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["IETF_RFC_6838"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON IETF RFC 6838"),
                .product(name: "IETF RFC 6838", package: "ietf-rfc-6838", condition: .when(traits: ["IETF_RFC_6838"])),
            ]
        ),
        .testTarget(
            name: "JSON Domain Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Domain"),
                .product(name: "Domain", package: "domain", condition: .when(traits: ["Domain"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 4648 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 4648"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4648"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["IETF_RFC_4648"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 5322 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 5322"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_5322"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["IETF_RFC_5322"])),
            ]
        ),
        .testTarget(
            name: "JSON ISO 9945 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON ISO 9945"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_9945"])),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
            ]
        ),
        .testTarget(
            name: "JSON Microsoft Windows 32 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Microsoft Windows 32"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Microsoft_Windows_32"])),
                .product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32", condition: .when(platforms: [.windows], traits: ["Microsoft_Windows_32"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 5646 Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["IETF_RFC_5646"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON IETF RFC 5646"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646", condition: .when(traits: ["IETF_RFC_5646"])),
            ]
        ),
        .testTarget(
            name: "JSON Time Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Time"),
                .product(name: "Time", package: "time", condition: .when(traits: ["Time"])),
            ]
        ),
        .testTarget(
            name: "JSON Text Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Text"),
                .product(name: "Text", package: "text", condition: .when(traits: ["Text"])),
            ]
        ),
        .testTarget(
            name: "JSON Version Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Version"),
                .product(name: "Version", package: "version", condition: .when(traits: ["Version"])),
            ]
        ),
        .testTarget(
            name: "JSON Slug Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Slug"),
                .product(name: "Slug", package: "slug", condition: .when(traits: ["Slug"])),
            ]
        ),
        .testTarget(
            name: "JSON CommonMark Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON CommonMark"),
                .product(name: "CommonMark", package: "commonmark", condition: .when(traits: ["CommonMark"])),
                .product(name: "Markdown", package: "markdown", condition: .when(traits: ["CommonMark"])),
            ]
        ),
        .testTarget(
            name: "JSON Tagged Tests",
            dependencies: [
                .product(name: "Coder Macros", package: "coder", condition: .when(traits: ["Tagged"])),
                .target(name: "JSON"),
                .target(name: "JSON Macros"),
                .target(name: "JSON Tagged"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
            ]
        ),
        .testTarget(
            name: "JSON Decimal Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON Decimal"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Decimal"])),
                .product(name: "Decimal", package: "decimal", condition: .when(traits: ["Decimal"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 4291 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 4291"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291", condition: .when(traits: ["IETF_RFC_4291"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 6570 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 6570"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_6570"])),
                .product(name: "IETF RFC 6570", package: "ietf-rfc-6570", condition: .when(traits: ["IETF_RFC_6570"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 791 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 791"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_791"])),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791", condition: .when(traits: ["IETF_RFC_791"])),
            ]
        ),
        .testTarget(
            name: "JSON IETF RFC 9562 Tests",
            dependencies: [
                .target(name: "JSON"),
                .target(name: "JSON IETF RFC 9562"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_9562"])),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562", condition: .when(traits: ["IETF_RFC_9562"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
