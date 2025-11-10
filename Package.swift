// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacQuickOpen",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "MacQuickOpen",
            targets: ["MacQuickOpen"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "MacQuickOpen",
            dependencies: [],
            path: "Sources/MacQuickOpen",
            linkerSettings: [
                .linkedFramework("Carbon"),
                .linkedLibrary("sqlite3")
            ]
        )
    ]
)

