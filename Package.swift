// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ratio",
    platforms: [
        .macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27),
    ],
    products: [
        .library(name: "Ratio", targets: ["Ratio"])
    ],
    traits: [
        .trait(name: "Ordinal", description: "Ordinal Ratio integration"),
        .trait(name: "Difference", description: "Difference Ratio integration"),
    ],
    dependencies: [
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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Ratio",
            dependencies: [
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Ordinal"])),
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
        .testTarget(
            name: "Ratio Tests",
            dependencies: [
                .target(name: "Ratio"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Ordinal"])),
                .product(name: "Property", package: "property"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
