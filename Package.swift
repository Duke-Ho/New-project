// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PromptToWebApp",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "PromptToWebApp", targets: ["PromptToWebApp"])
    ],
    targets: [
        .executableTarget(
            name: "PromptToWebApp",
            path: ".",
            exclude: [
                ".build",
                ".cache",
                ".codex",
                ".gitignore",
                "README.md",
                "backend",
                "generated_apps",
                "script"
            ],
            sources: [
                "App",
                "Views",
                "Models",
                "Services",
                "Support"
            ]
        )
    ]
)
