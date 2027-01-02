// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "functor",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Functor Representable Macro", targets: ["Functor Representable Macro"]),
        .library(name: "Functor Traversable Macro", targets: ["Traversable Macro"]),
        .library(name: "Functor Invariant Macro", targets: ["Invariant Macro"]),
        .library(name: "Functor", targets: ["Functor"]),
        .library(name: "Functor Base Macro", targets: ["Functor Base Macro"]),
        .library(name: "Functor Test Support", targets: ["Functor Test Support"]),
    ],
    traits: [
        .trait(name: "Finite", description: "The @Representable macro, which derives through finite's @Finite")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/foldable", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: [.defaults, "Syntax"]),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main", traits: [.defaults, "Syntax"]),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "Functor Representable Macro Tests",
            dependencies: [
                .target(name: "Functor Representable Macro"),
                .target(name: "Functor"),
                .target(name: "Functor Test Support"),
            ]
        ),
        .testTarget(
            name: "Traversable Macro Tests",
            dependencies: [
                .target(name: "Traversable Macro"),
                .target(name: "Functor"),
                .product(name: "Foldable", package: "foldable"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "Functor Test Support",
            dependencies: [
                .target(name: "Functor"),
                .target(name: "Traversable Macro"),
                .target(name: "Functor Representable Macro"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Invariant Macro Tests",
            dependencies: [
                .target(name: "Invariant Macro"),
                .product(name: "Algebra Test Support", package: "algebra"),
            ]
        ),
        .target(
            name: "Functor Representable Macro",
            dependencies: [
                .target(name: "Representable Macro Plugin"),
                .target(name: "Functor"),
                .product(name: "Finite Macro", package: "finite", condition: .when(traits: ["Finite"])),
            ]
        ),
        .macro(
            name: "Representable Macro Plugin",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "Algebra Shape Syntax", package: "algebra"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Traversable Macro",
            dependencies: [
                .target(name: "Traversable Macro Plugin"),
                .target(name: "Functor"),
            ]
        ),
        .macro(
            name: "Traversable Macro Plugin",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "Algebra Shape Syntax", package: "algebra"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Functor",
            dependencies: [.target(name: "Functor Macro Plugin")]
        ),
        .target(
            name: "Invariant Macro",
            dependencies: [
                .target(name: "Invariant Macro Plugin")
            ]
        ),
        .macro(
            name: "Invariant Macro Plugin",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "Algebra Shape Syntax", package: "algebra"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .macro(
            name: "Functor Macro Plugin",
            dependencies: [
                .product(name: "Algebra Shape Syntax", package: "algebra"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),

        .testTarget(
            name: "Functor Tests",
            dependencies: [
                .product(name: "Algebra Test Support", package: "algebra"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Finite"])),
                .target(name: "Traversable Macro"),
                .target(name: "Functor"),
                .target(name: "Functor Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .macro(
            name: "Functor Base Macro Plugin",
            dependencies: [
                .product(name: "Algebra Shape Syntax", package: "algebra"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "Functor Base Macro",
            dependencies: [
                .target(name: "Functor"),
                .target(name: "Functor Base Macro Plugin"),
            ]
        ),
        .testTarget(
            name: "Integration Tests",
            dependencies: [
                .target(name: "Functor"),
                .target(name: "Traversable Macro"),
                .target(name: "Functor Representable Macro"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            swiftSettings: [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(
            name: "Functor Macro Plugin Tests",
            dependencies: [
                .target(name: "Functor Macro Plugin"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "Representable Macro Plugin Tests",
            dependencies: [
                .target(name: "Representable Macro Plugin"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "Functor Base Macro Tests",
            dependencies: [
                .target(name: "Functor Base Macro"),
                .target(name: "Functor Base Macro Plugin"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

// `Integration Tests` stands for a user who leaves the upcoming features off.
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
