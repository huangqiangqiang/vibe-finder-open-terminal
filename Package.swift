// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FinderTerminal",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "FinderTerminalShared",
            targets: ["FinderTerminalShared"]
        ),
        .executable(
            name: "FinderTerminalHost",
            targets: ["FinderTerminalHost"]
        ),
        .executable(
            name: "FinderTerminalExtension",
            targets: ["FinderTerminalExtension"]
        ),
    ],
    targets: [
        .target(
            name: "FinderTerminalShared"
        ),
        .executableTarget(
            name: "FinderTerminalHost",
            dependencies: ["FinderTerminalShared"],
            linkerSettings: [
                .linkedFramework("AppKit"),
            ]
        ),
        .executableTarget(
            name: "FinderTerminalExtension",
            dependencies: ["FinderTerminalShared"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("FinderSync"),
                .unsafeFlags(["-Xlinker", "-e", "-Xlinker", "_NSExtensionMain"]),
            ]
        ),
    ]
)
