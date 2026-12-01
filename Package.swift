// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ratio",
    platforms: [
        .macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27),
    ],
    products: [
        .library(name: "Ratio", targets: ["Ratio"]),

        .library(name: "Ratio Foundation Integration", targets: ["Ratio Foundation Integration"]),
        .library(name: "Ratio Test Support", targets: ["Ratio Test Support"]),
    ],
    traits: [
        .trait(name: "Bit", description: "Bit Pack integration", enabledTraits: ["Ordinal"]),
        .trait(name: "Memory", description: "Memory Ratio integration"),
        .trait(name: "Ordinal", description: "Ordinal Ratio integration"),
        .trait(name: "Difference", description: "Difference Ratio integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/bit", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/division", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/multiplication", branch: "main"),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/polarity",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/carrier",
            branch: "main"
        ),
    ],
    targets: [
        .testTarget(
            name: "Ratio Bit Integration Tests",
            dependencies: [
                .target(name: "Ratio"),
                .target(name: "Ratio Test Support"),
                .product(name: "Bit", package: "bit"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Rational", package: "rational"),
            ],
            path: "Tests/Ratio Bit Integration Tests"
        ),
        .testTarget(
            name: "Ratio Memory Integration Tests",
            dependencies: [
                .target(name: "Ratio"),
                .target(name: "Ratio Test Support"),
                .product(name: "Memory", package: "memory"),
            ],
            path: "Tests/Ratio Memory Integration Tests"
        ),
        .testTarget(
            name: "Ratio Ordinal Integration Tests",
            dependencies: [
                .target(name: "Ratio"),
                .target(name: "Ratio Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Ratio Ordinal Integration Tests"
        ),
        .testTarget(
            name: "Ratio Difference Integration Tests",
            dependencies: [
                .target(name: "Ratio"),
                .target(name: "Ratio Test Support"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Property", package: "property"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Ratio Difference Integration Tests"
        ),
        .target(
            name: "Ratio",
            dependencies: [
                .product(name: "Bit", package: "bit"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Division", package: "division"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Multiplication", package: "multiplication"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Polarity", package: "polarity"),
                .product(name: "Property", package: "property"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Carrier", package: "carrier"),
            ],
            path: "Sources/Ratio"
        ),

        .target(
            name: "Ratio Foundation Integration",
            dependencies: [
                .target(name: "Ratio")
            ],
            path: "Sources/Ratio Foundation Integration"
        ),
        .target(
            name: "Ratio Test Support",
            dependencies: [
                .target(name: "Ratio")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Ratio Tests",
            dependencies: [
                .target(name: "Ratio"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Magnitude", package: "magnitude"),
                .target(name: "Ratio Test Support"),
            ],
            path: "Tests/Ratio Tests"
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
