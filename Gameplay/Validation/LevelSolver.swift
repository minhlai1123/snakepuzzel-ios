import Foundation

public enum SolverStatus: Equatable {
    case solvable(minimumMoves: Int, solutionMoves: [String])
    case unsolvable
    case unknown
    case searchLimitExceeded(exploredStates: Int)
}

public protocol LevelSolver {
    func solve(level: LevelDefinition, maxStates: Int) -> SolverStatus
}

/// Baseline Breadth-First / A* Solver for iOS testing
public final class StateSpaceLevelSolver: LevelSolver {

    public init() {}

    public func solve(level: LevelDefinition, maxStates: Int = 50000) -> SolverStatus {
        // State encoding: packed active snake coordinates + escaped bitmask
        var activeSnakes: [Snake] = []
        for sDef in level.snakes {
            let dir = sDef.gridDirection ?? .north
            activeSnakes.append(Snake(id: sDef.id, colorPalette: sDef.colorPalette, facingDirection: dir, segments: sDef.segments))
        }

        let exitGate = ExitGate(x: level.exit.x, y: level.exit.y, direction: level.exit.gridDirection ?? .south)
        let obstacles = level.obstacles.map { Obstacle(x: $0.x, y: $0.y, width: $0.width, height: $0.height, shape: $0.shape) }
        let initialBoard = BoardState(size: BoardSize(width: level.gridWidth, height: level.gridHeight), exit: exitGate, obstacles: obstacles, snakes: activeSnakes)

        var queue: [(BoardState, [String])] = [(initialBoard, [])]
        var visited = Set<String>()

        func stateHash(_ state: BoardState) -> String {
            var parts: [String] = []
            for sId in state.snakes.keys.sorted() {
                let s = state.snakes[sId]!
                if s.isEscaped {
                    parts.append("\(sId):ESC")
                } else {
                    let segStrs = s.segments.map { "\($0.x),\($0.y)" }.joined(separator: ";")
                    parts.append("\(sId):\(segStrs)")
                }
            }
            return parts.joined(separator: "|")
        }

        visited.insert(stateHash(initialBoard))
        let strategy = SwipeToSteerStrategy()
        var statesExplored = 0

        while !queue.isEmpty {
            let (currentState, moves) = queue.removeFirst()
            statesExplored += 1

            if currentState.isLevelWon {
                return .solvable(minimumMoves: moves.count, solutionMoves: moves)
            }

            if statesExplored >= maxStates {
                return .searchLimitExceeded(exploredStates: statesExplored)
            }

            for sId in currentState.snakes.keys.sorted() {
                guard let snake = currentState.snakes[sId], !snake.isEscaped else { continue }
                for dir in GridDirection.allCases {
                    var nextState = currentState
                    let res = strategy.executeMove(state: &nextState, snakeId: sId, direction: dir)
                    switch res {
                    case .success, .escaped, .levelWon:
                        let h = stateHash(nextState)
                        if !visited.contains(h) {
                            visited.insert(h)
                            queue.append((nextState, moves + ["\(sId):\(dir.rawValue)"]))
                        }
                    default:
                        break
                    }
                }
            }
        }

        return .unsolvable
    }
}
