// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "SnakePuzzle3D",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "SnakePuzzle3DDomain",
            targets: ["SnakePuzzle3DDomain"]
        ),
        .library(
            name: "SnakePuzzle3DRendering",
            targets: ["SnakePuzzle3DRendering"]
        ),
        .library(
            name: "SnakePuzzle3D",
            targets: ["SnakePuzzle3D"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "SnakePuzzle3DDomain",
            path: "Gameplay"
        ),
        .target(
            name: "SnakePuzzle3DRendering",
            dependencies: ["SnakePuzzle3DDomain"],
            path: "Rendering"
        ),
        .target(
            name: "SnakePuzzle3D",
            dependencies: [
                "SnakePuzzle3DDomain",
                "SnakePuzzle3DRendering"
            ],
            path: "App",
            resources: [
                .process("../Resources")
            ]
        ),
        .testTarget(
            name: "SnakePuzzle3DTests",
            dependencies: [
                "SnakePuzzle3DDomain"
            ],
            path: "Tests"
        )
    ]
)
