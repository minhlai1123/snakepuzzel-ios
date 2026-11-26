import Foundation

/// Strategy protocol for movement systems
public protocol MovementStrategy {
    var strategyIdentifier: String { get }
    func executeMove(state: inout BoardState, snakeId: String, direction: GridDirection) -> GameplayResult
}

/// Default implementation: Swipe-to-Steer
/// Player swipes on snake head; if direction is legal, moves 1 tile and shifts segments.
public final class SwipeToSteerStrategy: MovementStrategy {
    public let strategyIdentifier: String = "SWIPE_TO_STEER"

    public init() {}

    public func executeMove(state: inout BoardState, snakeId: String, direction: GridDirection) -> GameplayResult {
        guard var targetSnake = state.snakes[snakeId], !targetSnake.isEscaped else {
            return .unknownSnake(snakeId: snakeId)
        }

        let currentHead = targetSnake.head
        let targetCell = currentHead + direction

        // 1. Check Exit Gate Traversal
        if currentHead == state.exit.position && direction == state.exit.direction {
            targetSnake.isEscaped = true
            state.snakes[snakeId] = targetSnake
            state.escapedSnakeIds.insert(snakeId)
            state.movesCount += 1
            if state.isLevelWon {
                return .levelWon
            }
            return .escaped(snakeId: snakeId)
        }

        // 2. Wall / Board Bounds Check
        if !state.size.contains(targetCell) {
            return .blockedWall(snakeId: snakeId)
        }

        // 3. Static Obstacle Check
        for obstacle in state.obstacles {
            if obstacle.occupies(targetCell) {
                return .blockedObstacle(snakeId: snakeId)
            }
        }

        // 4. Other Snake Collision Check
        for otherSnake in state.snakes.values where !otherSnake.isEscaped && otherSnake.id != snakeId {
            if otherSnake.segments.contains(targetCell) {
                return .blockedSnake(snakeId: snakeId, blockingSnakeId: otherSnake.id)
            }
        }

        // 5. Self Collision Check
        // Can enter current tail position because tail vacates in this step
        let nonTailSegments = targetSnake.segments.dropLast()
        if nonTailSegments.contains(targetCell) {
            return .blockedSelf(snakeId: snakeId)
        }

        // 6. Valid Move Execution
        let freedTail = targetSnake.advance(direction: direction)
        state.snakes[snakeId] = targetSnake
        state.movesCount += 1

        return .success(snakeId: snakeId, newHead: targetSnake.head, freedTail: freedTail)
    }
}

/// Placeholder Strategy for Tap-to-Slither (for future expansion)
public final class TapToSlitherStrategy: MovementStrategy {
    public let strategyIdentifier: String = "TAP_TO_SLITHER"

    public init() {}

    public func executeMove(state: inout BoardState, snakeId: String, direction: GridDirection) -> GameplayResult {
        // In Phase 1, Tap-to-Slither delegates or advances along facing direction
        guard let targetSnake = state.snakes[snakeId], !targetSnake.isEscaped else {
            return .unknownSnake(snakeId: snakeId)
        }
        let facing = targetSnake.facingDirection
        let swipeStrategy = SwipeToSteerStrategy()
        return swipeStrategy.executeMove(state: &state, snakeId: snakeId, direction: facing)
    }
}
