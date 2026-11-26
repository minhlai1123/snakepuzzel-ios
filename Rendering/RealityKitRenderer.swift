import Foundation
import RealityKit
import SwiftUI
import UIKit
#if canImport(SnakePuzzle3DDomain)
import SnakePuzzle3DDomain
#endif

/// Coordinates the high-fidelity 3D RealityKit rendering scene for Snake Puzzle 3D on iOS.
/// Renders a sunken arena board with molded perimeter walls, chevron exit ramp,
/// volumetric obstacles, and stylized cartoon snakes with expressive eyes and selection reticles.
@MainActor
public final class RealityKitRenderer: ObservableObject {
    public let tileSize: Float = 0.85
    public let rootEntity: Entity = Entity()

    // Scene Entity Collections
    private var floorTiles: [GridPosition: ModelEntity] = [:]
    private var wallEntities: [ModelEntity] = []
    private var obstacleEntities: [ModelEntity] = []
    private var exitRampEntity: Entity?
    private var snakeSegmentEntities: [String: [ModelEntity]] = [:]
    private var snakeEyeEntities: [String: [ModelEntity]] = [:]
    private var selectionReticleEntity: Entity?

    // Scene State
    private var currentLevel: LevelDefinition?
    public private(set) var selectedSnakeId: String?
    private var gridOffsetX: Float = 1.5
    private var gridOffsetZ: Float = 2.5

    // Lighting Entities
    private var mainSunLight: DirectionalLight?
    private var fillSkyLight: DirectionalLight?

    public init() {
        setupStudioLighting()
    }

    private func setupStudioLighting() {
        // 1. Primary Warm Sunlight (High-angle key light casting soft shadows down & left)
        let sun = DirectionalLight()
        sun.light.color = UIColor(red: 1.0, green: 0.98, blue: 0.95, alpha: 1.0)
        sun.light.intensity = 2200
        sun.orientation = simd_quatf(angle: -Float.pi * 0.35, axis: [1.0, 0.4, 0.2])
        sun.position = [1.5, 7.0, 2.5]
        rootEntity.addChild(sun)
        self.mainSunLight = sun

        // 2. Soft Ambient Pastel Fill Light
        let fill = DirectionalLight()
        fill.light.color = UIColor(red: 0.88, green: 0.93, blue: 1.0, alpha: 1.0)
        fill.light.intensity = 900
        fill.orientation = simd_quatf(angle: Float.pi * 0.25, axis: [-0.8, 1.0, -0.3])
        fill.position = [-2.0, 5.0, -1.5]
        rootEntity.addChild(fill)
        self.fillSkyLight = fill
    }

    // MARK: - Scene Construction

    public func buildScene(from level: LevelDefinition, selectedSnake: String? = nil) {
        clearScene()
        self.currentLevel = level
        self.selectedSnakeId = selectedSnake ?? level.snakes.first?.id

        let w = Float(level.gridWidth)
        let h = Float(level.gridHeight)
        self.gridOffsetX = (w - 1.0) / 2.0
        self.gridOffsetZ = (h - 1.0) / 2.0

        // 1. Dark Slate Sunken Floor Grid Tiles
        for gx in 0..<level.gridWidth {
            for gy in 0..<level.gridHeight {
                let pos = GridPosition(x: gx, y: gy)
                let mesh = MeshResource.generateBox(size: [tileSize * 0.94, 0.08, tileSize * 0.94], cornerRadius: 0.03)
                var mat = SimpleMaterial()
                mat.color = .init(tint: UIColor(red: 0.17, green: 0.19, blue: 0.23, alpha: 1.0))
                mat.roughness = 0.85
                mat.metallic = 0.05
                let tile = ModelEntity(mesh: mesh, materials: [mat])

                let wx = (Float(gx) - gridOffsetX) * tileSize
                let wz = (Float(gy) - gridOffsetZ) * tileSize
                tile.position = [wx, -0.04, wz]

                rootEntity.addChild(tile)
                floorTiles[pos] = tile
            }
        }

        // 2. Molded White Perimeter Walls (Sunken Arena)
        buildPerimeterWalls(gridWidth: level.gridWidth, gridHeight: level.gridHeight, exit: level.exit)

        // 3. Volumetric Obstacles
        for obs in level.obstacles {
            let obsW = Float(obs.width) * tileSize * 0.95
            let obsH = Float(obs.height) * tileSize * 0.95
            let obsYHeight: Float = 0.42
            let mesh = MeshResource.generateBox(size: [obsW, obsYHeight, obsH], cornerRadius: 0.08)
            var mat = SimpleMaterial()
            mat.color = .init(tint: UIColor(red: 0.94, green: 0.95, blue: 0.97, alpha: 1.0))
            mat.roughness = 0.35
            let obsEntity = ModelEntity(mesh: mesh, materials: [mat])

            let centerX = Float(obs.x) + Float(obs.width - 1) / 2.0
            let centerZ = Float(obs.y) + Float(obs.height - 1) / 2.0
            let wx = (centerX - gridOffsetX) * tileSize
            let wz = (centerZ - gridOffsetZ) * tileSize
            obsEntity.position = [wx, obsYHeight / 2.0, wz]

            rootEntity.addChild(obsEntity)
            obstacleEntities.append(obsEntity)
        }

        // 4. Chevron Exit Ramp
        buildExitRamp(exit: level.exit)

        // 5. Stylized Cartoon Snakes
        for sDef in level.snakes {
            buildSnakeEntity(sDef: sDef)
        }

        // 6. Selected Snake Reticle
        updateSelectionReticle()
    }

    private func buildPerimeterWalls(gridWidth: Int, gridHeight: Int, exit: ExitGateDefinition) {
        let wallThickness: Float = 0.45
        let wallHeight: Float = 0.38
        var wallMat = SimpleMaterial()
        wallMat.color = .init(tint: UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0))
        wallMat.roughness = 0.40

        let totalWidth = Float(gridWidth) * tileSize
        let totalHeight = Float(gridHeight) * tileSize

        // West Wall (Left)
        let westMesh = MeshResource.generateBox(size: [wallThickness, wallHeight, totalHeight + wallThickness * 2], cornerRadius: 0.06)
        let westWall = ModelEntity(mesh: westMesh, materials: [wallMat])
        westWall.position = [-gridOffsetX * tileSize - (tileSize / 2.0) - (wallThickness / 2.0), wallHeight / 2.0 - 0.04, 0]
        rootEntity.addChild(westWall)
        wallEntities.append(westWall)

        // East Wall (Right)
        let eastMesh = MeshResource.generateBox(size: [wallThickness, wallHeight, totalHeight + wallThickness * 2], cornerRadius: 0.06)
        let eastWall = ModelEntity(mesh: eastMesh, materials: [wallMat])
        eastWall.position = [gridOffsetX * tileSize + (tileSize / 2.0) + (wallThickness / 2.0), wallHeight / 2.0 - 0.04, 0]
        rootEntity.addChild(eastWall)
        wallEntities.append(eastWall)

        // North Wall (Top)
        let northMesh = MeshResource.generateBox(size: [totalWidth, wallHeight, wallThickness], cornerRadius: 0.06)
        let northWall = ModelEntity(mesh: northMesh, materials: [wallMat])
        northWall.position = [0, wallHeight / 2.0 - 0.04, -gridOffsetZ * tileSize - (tileSize / 2.0) - (wallThickness / 2.0)]
        rootEntity.addChild(northWall)
        wallEntities.append(northWall)

        // South Wall (Bottom with Opening for Exit Ramp)
        let exitCol = Float(exit.x)
        let leftCols = exitCol
        let rightCols = Float(gridWidth) - exitCol - 1.0

        if leftCols > 0 {
            let leftW = leftCols * tileSize
            let mesh = MeshResource.generateBox(size: [leftW, wallHeight, wallThickness], cornerRadius: 0.06)
            let wall = ModelEntity(mesh: mesh, materials: [wallMat])
            let posX = (-gridOffsetX * tileSize) + (leftW / 2.0) - (tileSize / 2.0)
            wall.position = [posX, wallHeight / 2.0 - 0.04, gridOffsetZ * tileSize + (tileSize / 2.0) + (wallThickness / 2.0)]
            rootEntity.addChild(wall)
            wallEntities.append(wall)
        }

        if rightCols > 0 {
            let rightW = rightCols * tileSize
            let mesh = MeshResource.generateBox(size: [rightW, wallHeight, wallThickness], cornerRadius: 0.06)
            let wall = ModelEntity(mesh: mesh, materials: [wallMat])
            let posX = (gridOffsetX * tileSize) - (rightW / 2.0) + (tileSize / 2.0)
            wall.position = [posX, wallHeight / 2.0 - 0.04, gridOffsetZ * tileSize + (tileSize / 2.0) + (wallThickness / 2.0)]
            rootEntity.addChild(wall)
            wallEntities.append(wall)
        }
    }

    private func buildExitRamp(exit: ExitGateDefinition) {
        let rampRoot = Entity()
        let exitWx = (Float(exit.x) - gridOffsetX) * tileSize
        let exitWz = (Float(exit.y) - gridOffsetZ) * tileSize + (tileSize * 0.75)

        // Ramp Base Slab (White sloping slab)
        let rampMesh = MeshResource.generateBox(size: [tileSize * 0.90, 0.06, tileSize * 1.3], cornerRadius: 0.04)
        var rampMat = SimpleMaterial()
        rampMat.color = .init(tint: UIColor.white)
        rampMat.roughness = 0.3
        let rampBase = ModelEntity(mesh: rampMesh, materials: [rampMat])
        rampBase.position = [0, -0.04, 0]
        rampRoot.addChild(rampBase)

        // High-Contrast Chevron Arrows on Ramp
        var chevronMat = SimpleMaterial()
        chevronMat.color = .init(tint: UIColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1.0))

        for cIdx in 0..<3 {
            let chevronZ = Float(cIdx - 1) * 0.28
            let wingMesh = MeshResource.generateBox(size: [tileSize * 0.32, 0.015, 0.04], cornerRadius: 0.01)

            // Left Wing (/ slope)
            let leftWing = ModelEntity(mesh: wingMesh, materials: [chevronMat])
            leftWing.position = [-0.10, 0.00, chevronZ]
            leftWing.orientation = simd_quatf(angle: Float.pi * 0.25, axis: [0, 1, 0])
            rampRoot.addChild(leftWing)

            // Right Wing (\ slope)
            let rightWing = ModelEntity(mesh: wingMesh, materials: [chevronMat])
            rightWing.position = [0.10, 0.00, chevronZ]
            rightWing.orientation = simd_quatf(angle: -Float.pi * 0.25, axis: [0, 1, 0])
            rampRoot.addChild(rightWing)
        }

        rampRoot.position = [exitWx, 0, exitWz]
        rootEntity.addChild(rampRoot)
        self.exitRampEntity = rampRoot
    }

    private func buildSnakeEntity(sDef: SnakeDefinition) {
        var segments: [ModelEntity] = []
        var eyes: [ModelEntity] = []

        let (baseColor, accentColor) = colorsForPalette(sDef.colorPalette)
        let facingDir = sDef.gridDirection ?? .south

        for (idx, seg) in sDef.segments.enumerated() {
            let isHead = (idx == 0)
            let isTail = (idx == sDef.segments.count - 1)
            let radius: Float = isHead ? (tileSize * 0.38) : (isTail ? (tileSize * 0.28) : (tileSize * 0.34))

            let mesh = MeshResource.generateSphere(radius: radius)
            var mat = SimpleMaterial()
            let segColor = (idx % 2 == 0) ? baseColor : accentColor
            mat.color = .init(tint: segColor)
            mat.roughness = 0.25
            mat.metallic = 0.08
            let segEntity = ModelEntity(mesh: mesh, materials: [mat])

            let wx = (Float(seg.x) - gridOffsetX) * tileSize
            let wz = (Float(seg.y) - gridOffsetZ) * tileSize
            segEntity.position = [wx, radius, wz]

            // If head, mount big cute cartoon eyes
            if isHead {
                let eyeEntities = createCartoonEyes(facing: facingDir, headRadius: radius)
                for eye in eyeEntities {
                    segEntity.addChild(eye)
                    eyes.append(eye)
                }
            }

            rootEntity.addChild(segEntity)
            segments.append(segEntity)
        }

        snakeSegmentEntities[sDef.id] = segments
        snakeEyeEntities[sDef.id] = eyes
    }

    private func createCartoonEyes(facing: GridDirection, headRadius: Float) -> [ModelEntity] {
        var eyeEntities: [ModelEntity] = []
        let eyeWhiteRadius: Float = headRadius * 0.32
        let pupilRadius: Float = eyeWhiteRadius * 0.52

        let eyeMesh = MeshResource.generateSphere(radius: eyeWhiteRadius)
        var whiteMat = SimpleMaterial()
        whiteMat.color = .init(tint: .white)
        whiteMat.roughness = 0.2

        let pupilMesh = MeshResource.generateSphere(radius: pupilRadius)
        var blackMat = SimpleMaterial()
        blackMat.color = .init(tint: UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0))
        blackMat.roughness = 0.1

        let leftEye = ModelEntity(mesh: eyeMesh, materials: [whiteMat])
        let rightEye = ModelEntity(mesh: eyeMesh, materials: [whiteMat])

        let leftPupil = ModelEntity(mesh: pupilMesh, materials: [blackMat])
        let rightPupil = ModelEntity(mesh: pupilMesh, materials: [blackMat])

        // Forward vector based on facing direction
        let forwardOffset = headRadius * 0.65
        let upOffset = headRadius * 0.55
        let eyeSpread = headRadius * 0.42

        switch facing {
        case .north:
            leftEye.position = [-eyeSpread, upOffset, -forwardOffset]
            rightEye.position = [eyeSpread, upOffset, -forwardOffset]
            leftPupil.position = [0, 0, -pupilRadius * 1.2]
            rightPupil.position = [0, 0, -pupilRadius * 1.2]
        case .south:
            leftEye.position = [-eyeSpread, upOffset, forwardOffset]
            rightEye.position = [eyeSpread, upOffset, forwardOffset]
            leftPupil.position = [0, 0, pupilRadius * 1.2]
            rightPupil.position = [0, 0, pupilRadius * 1.2]
        case .east:
            leftEye.position = [forwardOffset, upOffset, -eyeSpread]
            rightEye.position = [forwardOffset, upOffset, eyeSpread]
            leftPupil.position = [pupilRadius * 1.2, 0, 0]
            rightPupil.position = [pupilRadius * 1.2, 0, 0]
        case .west:
            leftEye.position = [-forwardOffset, upOffset, -eyeSpread]
            rightEye.position = [-forwardOffset, upOffset, eyeSpread]
            leftPupil.position = [-pupilRadius * 1.2, 0, 0]
            rightPupil.position = [-pupilRadius * 1.2, 0, 0]
        }

        leftEye.addChild(leftPupil)
        rightEye.addChild(rightPupil)

        eyeEntities.append(leftEye)
        eyeEntities.append(rightEye)
        return eyeEntities
    }

    // MARK: - Selection Brackets Reticle

    public func setSelectedSnake(_ snakeId: String) {
        self.selectedSnakeId = snakeId
        updateSelectionReticle()
    }

    private func updateSelectionReticle() {
        selectionReticleEntity?.removeFromParent()
        selectionReticleEntity = nil

        guard let sId = selectedSnakeId,
              let segs = snakeSegmentEntities[sId],
              let head = segs.first,
              let sDef = currentLevel?.snakes.first(where: { $0.id == sId }) else {
            return
        }

        let reticle = Entity()
        let reticleSize: Float = tileSize * 0.90
        let bracketLen: Float = tileSize * 0.24
        let bracketThick: Float = 0.035
        let (color, _) = colorsForPalette(sDef.colorPalette)

        var bracketMat = SimpleMaterial()
        bracketMat.color = .init(tint: color)

        let half = reticleSize / 2.0

        // Helper to add an L-shaped corner bracket
        func addBracket(originX: Float, originZ: Float, dirX: Float, dirZ: Float) {
            let hMesh = MeshResource.generateBox(size: [bracketLen, 0.02, bracketThick], cornerRadius: 0.008)
            let hPart = ModelEntity(mesh: hMesh, materials: [bracketMat])
            hPart.position = [originX + (dirX * bracketLen / 2.0), 0.03, originZ]
            reticle.addChild(hPart)

            let vMesh = MeshResource.generateBox(size: [bracketThick, 0.02, bracketLen], cornerRadius: 0.008)
            let vPart = ModelEntity(mesh: vMesh, materials: [bracketMat])
            vPart.position = [originX, 0.03, originZ + (dirZ * bracketLen / 2.0)]
            reticle.addChild(vPart)
        }

        // 4 Corner Brackets
        addBracket(originX: -half, originZ: -half, dirX: 1, dirZ: 1)   // Top-Left
        addBracket(originX: half, originZ: -half, dirX: -1, dirZ: 1)   // Top-Right
        addBracket(originX: -half, originZ: half, dirX: 1, dirZ: -1)   // Bottom-Left
        addBracket(originX: half, originZ: half, dirX: -1, dirZ: -1)   // Bottom-Right

        reticle.position = [head.position.x, 0, head.position.z]
        rootEntity.addChild(reticle)
        self.selectionReticleEntity = reticle
    }

    // MARK: - Animations

    public func animateMove(
        snakeId: String,
        oldSegments: [GridPosition],
        newSegments: [GridPosition],
        direction: GridDirection,
        onComplete: (() -> Void)? = nil
    ) {
        guard let segEntities = snakeSegmentEntities[snakeId], segEntities.count == newSegments.count else {
            onComplete?()
            return
        }

        let duration: TimeInterval = 0.16

        for (idx, targetPos) in newSegments.enumerated() {
            let entity = segEntities[idx]
            let isHead = (idx == 0)
            let isTail = (idx == newSegments.count - 1)
            let radius: Float = isHead ? (tileSize * 0.38) : (isTail ? (tileSize * 0.28) : (tileSize * 0.34))

            let wx = (Float(targetPos.x) - gridOffsetX) * tileSize
            let wz = (Float(targetPos.y) - gridOffsetZ) * tileSize

            entity.move(
                to: Transform(scale: [1, 1, 1], rotation: entity.orientation, translation: [wx, radius, wz]),
                relativeTo: entity.parent,
                duration: duration,
                timingFunction: .easeInOut
            )
        }

        // Update reticle position to track head
        if snakeId == selectedSnakeId, let newHead = newSegments.first {
            let wx = (Float(newHead.x) - gridOffsetX) * tileSize
            let wz = (Float(newHead.y) - gridOffsetZ) * tileSize
            selectionReticleEntity?.move(
                to: Transform(scale: [1, 1, 1], rotation: simd_quatf(angle: 0, axis: [0, 1, 0]), translation: [wx, 0, wz]),
                relativeTo: selectionReticleEntity?.parent,
                duration: duration,
                timingFunction: .easeInOut
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            onComplete?()
        }
    }

    public func animateBlocked(snakeId: String, headPos: GridPosition, direction: GridDirection) {
        guard let segEntities = snakeSegmentEntities[snakeId], let headEntity = segEntities.first else { return }

        let nudge: Float = tileSize * 0.16
        let originalPos = headEntity.position
        let dx = Float(direction.dx) * nudge
        let dz = Float(direction.dy) * nudge
        let bumpedPos = SIMD3<Float>(originalPos.x + dx, originalPos.y, originalPos.z + dz)

        headEntity.move(
            to: Transform(scale: [1.05, 0.95, 1.05], rotation: headEntity.orientation, translation: bumpedPos),
            relativeTo: headEntity.parent,
            duration: 0.08,
            timingFunction: .easeOut
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            headEntity.move(
                to: Transform(scale: [1, 1, 1], rotation: headEntity.orientation, translation: originalPos),
                relativeTo: headEntity.parent,
                duration: 0.10,
                timingFunction: .easeIn
            )
        }
    }

    public func animateEscape(
        snakeId: String,
        segments: [GridPosition],
        direction: GridDirection,
        onComplete: (() -> Void)? = nil
    ) {
        guard let segEntities = snakeSegmentEntities[snakeId] else {
            onComplete?()
            return
        }

        // Hide reticle during escape
        if snakeId == selectedSnakeId {
            selectionReticleEntity?.removeFromParent()
            selectionReticleEntity = nil
        }

        let duration: TimeInterval = 0.35

        for segEntity in segEntities {
            let targetPos = SIMD3<Float>(segEntity.position.x, -0.60, segEntity.position.z + (tileSize * 1.5))
            segEntity.move(
                to: Transform(scale: [0.001, 0.001, 0.001], rotation: segEntity.orientation, translation: targetPos),
                relativeTo: segEntity.parent,
                duration: duration,
                timingFunction: .easeIn
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            for segEntity in segEntities {
                segEntity.removeFromParent()
            }
            self?.snakeSegmentEntities.removeValue(forKey: snakeId)
            self?.snakeEyeEntities.removeValue(forKey: snakeId)
            onComplete?()
        }
    }

    // MARK: - Palette Helpers

    private func colorsForPalette(_ palette: String) -> (base: UIColor, accent: UIColor) {
        switch palette {
        case "RED_STRIPED":
            return (
                base: UIColor(red: 1.00, green: 0.22, blue: 0.15, alpha: 1.0),
                accent: UIColor(red: 1.00, green: 0.40, blue: 0.28, alpha: 1.0)
            )
        case "YELLOW_STRIPED":
            return (
                base: UIColor(red: 1.00, green: 0.75, blue: 0.05, alpha: 1.0),
                accent: UIColor(red: 1.00, green: 0.85, blue: 0.25, alpha: 1.0)
            )
        case "CYAN_STRIPED":
            return (
                base: UIColor(red: 0.05, green: 0.80, blue: 0.95, alpha: 1.0),
                accent: UIColor(red: 0.35, green: 0.90, blue: 1.00, alpha: 1.0)
            )
        case "PINK_STRIPED":
            return (
                base: UIColor(red: 1.00, green: 0.18, blue: 0.55, alpha: 1.0),
                accent: UIColor(red: 1.00, green: 0.45, blue: 0.72, alpha: 1.0)
            )
        case "GREEN_STRIPED":
            return (
                base: UIColor(red: 0.16, green: 0.80, blue: 0.28, alpha: 1.0),
                accent: UIColor(red: 0.35, green: 0.90, blue: 0.45, alpha: 1.0)
            )
        default:
            return (
                base: UIColor(red: 1.00, green: 0.55, blue: 0.00, alpha: 1.0),
                accent: UIColor(red: 1.00, green: 0.70, blue: 0.20, alpha: 1.0)
            )
        }
    }

    public func clearScene() {
        floorTiles.values.forEach { $0.removeFromParent() }
        floorTiles.removeAll()
        wallEntities.forEach { $0.removeFromParent() }
        wallEntities.removeAll()
        obstacleEntities.forEach { $0.removeFromParent() }
        obstacleEntities.removeAll()
        exitRampEntity?.removeFromParent()
        exitRampEntity = nil
        selectionReticleEntity?.removeFromParent()
        selectionReticleEntity = nil
        for segs in snakeSegmentEntities.values {
            segs.forEach { $0.removeFromParent() }
        }
        snakeSegmentEntities.removeAll()
        snakeEyeEntities.removeAll()
    }
}
