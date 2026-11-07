import Foundation

public struct LevelDefinition: Codable, Equatable {
    public let schemaVersion: Int
    public let levelId: Int
    public let difficulty: String
    public let gridWidth: Int
    public let gridHeight: Int
    public let exit: ExitGateDefinition
    public let obstacles: [ObstacleDefinition]
    public let snakes: [SnakeDefinition]
    public let parMoves: Int
    public let validationMetadata: ValidationMetadata

    public init(
        schemaVersion: Int,
        levelId: Int,
        difficulty: String,
        gridWidth: Int,
        gridHeight: Int,
        exit: ExitGateDefinition,
        obstacles: [ObstacleDefinition],
        snakes: [SnakeDefinition],
        parMoves: Int,
        validationMetadata: ValidationMetadata
    ) {
        self.schemaVersion = schemaVersion
        self.levelId = levelId
        self.difficulty = difficulty
        self.gridWidth = gridWidth
        self.gridHeight = gridHeight
        self.exit = exit
        self.obstacles = obstacles
        self.snakes = snakes
        self.parMoves = parMoves
        self.validationMetadata = validationMetadata
    }

    /// Converts this pure domain LevelDefinition into a mutable BoardState
    public func toBoardState() -> BoardState {
        let size = BoardSize(width: gridWidth, height: gridHeight)
        let exitGate = ExitGate(x: exit.x, y: exit.y, direction: exit.gridDirection ?? .south)
        let obstacleList = obstacles.map { Obstacle(x: $0.x, y: $0.y, width: $0.width, height: $0.height, shape: $0.shape) }
        let snakeList = snakes.map {
            Snake(
                id: $0.id,
                colorPalette: $0.colorPalette,
                facingDirection: $0.gridDirection ?? .south,
                segments: $0.segments
            )
        }
        return BoardState(size: size, exit: exitGate, obstacles: obstacleList, snakes: snakeList)
    }

    /// Progressive time limit in seconds based on difficulty tier
    public var timeLimitSeconds: Int {
        switch difficulty.uppercased() {
        case "EASY": return 60
        case "MEDIUM": return 50
        case "HARD": return 40
        case "EXPERT": return 35
        default: return 60
        }
    }
}

public struct ExitGateDefinition: Codable, Equatable {
    public let x: Int
    public let y: Int
    public let direction: String

    public init(x: Int, y: Int, direction: String) {
        self.x = x
        self.y = y
        self.direction = direction
    }

    public var gridDirection: GridDirection? {
        return GridDirection(rawValue: direction)
    }
}

public struct ObstacleDefinition: Codable, Equatable {
    public let x: Int
    public let y: Int
    public let width: Int
    public let height: Int
    public let shape: String

    public init(x: Int, y: Int, width: Int, height: Int, shape: String) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.shape = shape
    }
}

public struct SnakeDefinition: Codable, Equatable {
    public let id: String
    public let colorPalette: String
    public let facingDirection: String
    public let segments: [GridPosition]

    public init(id: String, colorPalette: String, facingDirection: String, segments: [GridPosition]) {
        self.id = id
        self.colorPalette = colorPalette
        self.facingDirection = facingDirection
        self.segments = segments
    }

    public var gridDirection: GridDirection? {
        return GridDirection(rawValue: facingDirection)
    }
}

public struct ValidationMetadata: Codable, Equatable {
    public let isSolvable: Bool
    public let minimumMoves: Int
    public let checksumSHA256: String

    public init(isSolvable: Bool, minimumMoves: Int, checksumSHA256: String) {
        self.isSolvable = isSolvable
        self.minimumMoves = minimumMoves
        self.checksumSHA256 = checksumSHA256
    }
}

/// Manifest data structures corresponding to levels_manifest.json
public struct LevelManifestItem: Codable, Equatable, Identifiable {
    public var id: Int { return levelId }
    public let levelId: Int
    public let difficulty: String
    public let gridWidth: Int
    public let gridHeight: Int
    public let parMoves: Int
    public let snakeCount: Int
    public let checksumSHA256: String
    public let filename: String

    public init(levelId: Int, difficulty: String, gridWidth: Int, gridHeight: Int, parMoves: Int, snakeCount: Int, checksumSHA256: String, filename: String) {
        self.levelId = levelId
        self.difficulty = difficulty
        self.gridWidth = gridWidth
        self.gridHeight = gridHeight
        self.parMoves = parMoves
        self.snakeCount = snakeCount
        self.checksumSHA256 = checksumSHA256
        self.filename = filename
    }
}

public struct LevelsManifest: Codable, Equatable {
    public let campaignVersion: String
    public let totalLevels: Int
    public let levels: [LevelManifestItem]

    public init(campaignVersion: String, totalLevels: Int, levels: [LevelManifestItem]) {
        self.campaignVersion = campaignVersion
        self.totalLevels = totalLevels
        self.levels = levels
    }
}
