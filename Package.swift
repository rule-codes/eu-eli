// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "eu-eli",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "EU ELI", targets: ["EU ELI"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/eu-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6570", branch: "main"),
    ],
    targets: [
        .target(
            name: "EU ELI",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "EU", package: "eu-publications"),
                .product(name: "ISO 3166-1", package: "iso-3166-1"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6570", package: "ietf-rfc-6570"),
            ]
        ),
        .testTarget(
            name: "EU ELI Tests",
            dependencies: [
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 3166-1", package: "iso-3166-1"),
                .target(name: "EU ELI"),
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
