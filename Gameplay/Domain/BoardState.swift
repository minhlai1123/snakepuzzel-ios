import Foundation

/// Discrete cell occupancy type on the board
public enum CellOccupant: Equatable {
    case empty
    case wall
    case obstacle(shape: String)
    case snakeHead(snakeId: String)
    case snakeBody(snakeId: String, segmentIndex: Int)
    case exitGate(direction: GridDirection)
}

/// Represents the deterministic runtime state of a board
public struct BoardState: Equatable {
    public let size: BoardSize
    public let exit: ExitGate
    public let obstacles: [Obstacle]
    public var snakes: [String: Snake]
    public var escapedSnakeIds: Set<String>
    public var movesCount: Int

    public init(size: BoardSize, exit: ExitGate, obstacles: [Obstacle], snakes: [Snake]) {
        self.size = size
        self.exit = exit
        self.obstacles = obstacles
        var snakeMap: [String: Snake] = [:]
        for s in snakes {
            snakeMap[s.id] = s
        }
        self.snakes = snakeMap
        self.escapedSnakeIds = []
        self.movesCount = 0
    }

    /// True if all snakes have exited the board
    public var isLevelWon: Bool {
        return snakes.values.allSatisfy { $0.isEscaped }
    }

    /// Evaluates occupancy at any grid cell coordinate
    public func occupant(at pos: GridPosition) -> CellOccupant {
        if !size.contains(pos) {
            return .wall
        }
        if pos == exit.position {
            return .exitGate(direction: exit.direction)
        }
        for o in obstacles {
            if o.occupies(pos) {
                return .obstacle(shape: o.shape)
            }
        }
        for s in snakes.values where !s.isEscaped {
            for (idx, seg) in s.segments.enumerated() {
                if seg == pos {
                    if idx == 0 {
                        return .snakeHead(snakeId: s.id)
                    } else {
                        return .snakeBody(snakeId: s.id, segmentIndex: idx)
                    }
                }
            }
        }
        return .empty
    }
}

public enum GameplayAction: Equatable {
    case swipe(snakeId: String, direction: GridDirection)
    case tap(snakeId: String)
    case undo
    case restart
}

public enum GameplayResult: Equatable {
    case success(snakeId: String, newHead: GridPosition, freedTail: GridPosition)
    case escaped(snakeId: String)
    case levelWon
    case blockedWall(snakeId: String)
    case blockedObstacle(snakeId: String)
    case blockedSnake(snakeId: String, blockingSnakeId: String)
    case blockedSelf(snakeId: String)
    case unknownSnake(snakeId: String)
}
