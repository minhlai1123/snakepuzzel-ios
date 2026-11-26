import XCTest
#if canImport(SnakePuzzle3DDomain)
@testable import SnakePuzzle3DDomain
#endif
#if canImport(SnakePuzzle3D)
@testable import SnakePuzzle3D
#endif

final class SnakeDomainTests: XCTestCase {

    func testGridPositionArithmeticAndManhattanDistance() {
        let p1 = GridPosition(x: 2, y: 3)
        let p2 = GridPosition(x: 5, y: 7)
        XCTAssertEqual(p1.manhattanDistance(to: p2), abs(2 - 5) + abs(3 - 7)) // 3 + 4 = 7

        let movedNorth = p1 + .north
        XCTAssertEqual(movedNorth, GridPosition(x: 2, y: 2))

        let movedEast = p1 + .east
        XCTAssertEqual(movedEast, GridPosition(x: 3, y: 3))

        let movedSouth = p1 + .south
        XCTAssertEqual(movedSouth, GridPosition(x: 2, y: 4))

        let movedWest = p1 + .west
        XCTAssertEqual(movedWest, GridPosition(x: 1, y: 3))
    }

    func testSnakeAdvanceAndTailVacation() {
        var snake = Snake(
            id: "snake_test",
            colorPalette: "RED_STRIPED",
            facingDirection: .east,
            segments: [GridPosition(x: 2, y: 0), GridPosition(x: 1, y: 0), GridPosition(x: 0, y: 0)]
        )

        XCTAssertEqual(snake.head, GridPosition(x: 2, y: 0))
        XCTAssertEqual(snake.tail, GridPosition(x: 0, y: 0))

        let vacatedTail = snake.advance(direction: .south)
        XCTAssertEqual(vacatedTail, GridPosition(x: 0, y: 0))
        XCTAssertEqual(snake.head, GridPosition(x: 2, y: 1))
        XCTAssertEqual(snake.segments, [GridPosition(x: 2, y: 1), GridPosition(x: 2, y: 0), GridPosition(x: 1, y: 0)])
        XCTAssertEqual(snake.facingDirection, .south)
    }

    func testSwipeToSteerLegalAndBlockedMoves() {
        let size = BoardSize(width: 4, height: 6)
        let exit = ExitGate(x: 1, y: 5, direction: .south)
        let obstacles = [Obstacle(x: 1, y: 3, width: 1, height: 1, shape: "BLOCK_1X1")]
        let snakes = [
            Snake(id: "snake_red", colorPalette: "RED_STRIPED", facingDirection: .east, segments: [
                GridPosition(x: 2, y: 0), GridPosition(x: 1, y: 0), GridPosition(x: 0, y: 0),
                GridPosition(x: 0, y: 1), GridPosition(x: 0, y: 2), GridPosition(x: 1, y: 2)
            ]),
            Snake(id: "snake_yellow", colorPalette: "YELLOW_STRIPED", facingDirection: .north, segments: [
                GridPosition(x: 3, y: 0), GridPosition(x: 3, y: 1), GridPosition(x: 3, y: 2)
            ])
        ]

        var state = BoardState(size: size, exit: exit, obstacles: obstacles, snakes: snakes)
        let strategy = SwipeToSteerStrategy()

        // 1. Move North from (2,0) -> Blocked by wall
        let resNorth = strategy.executeMove(state: &state, snakeId: "snake_red", direction: .north)
        XCTAssertEqual(resNorth, .blockedWall(snakeId: "snake_red"))

        // 2. Move East from (2,0) into (3,0) -> Blocked by yellow snake
        let resEast = strategy.executeMove(state: &state, snakeId: "snake_red", direction: .east)
        XCTAssertEqual(resEast, .blockedSnake(snakeId: "snake_red", blockingSnakeId: "snake_yellow"))

        // 3. Move West from (2,0) into (1,0) -> Blocked by self body
        let resWest = strategy.executeMove(state: &state, snakeId: "snake_red", direction: .west)
        XCTAssertEqual(resWest, .blockedSelf(snakeId: "snake_red"))

        // 4. Move South from (2,0) into (2,1) -> Legal!
        let resSouth = strategy.executeMove(state: &state, snakeId: "snake_red", direction: .south)
        XCTAssertEqual(resSouth, .success(snakeId: "snake_red", newHead: GridPosition(x: 2, y: 1), freedTail: GridPosition(x: 1, y: 2)))
        XCTAssertEqual(state.movesCount, 1)
    }

    func testCampaignProgressionAndStarRating() {
        let progress = CampaignProgressManager.shared
        progress.resetProgress()

        XCTAssertEqual(progress.highestUnlockedLevel, 1)
        XCTAssertTrue(progress.isLevelUnlocked(1))
        XCTAssertFalse(progress.isLevelUnlocked(2))

        // Level 1 par is 15. Cleared in 12 -> 3 stars!
        let stars1 = progress.recordLevelCompletion(levelId: 1, moves: 12, parMoves: 15)
        XCTAssertEqual(stars1, 3)
        XCTAssertEqual(progress.getLevelStars(1), 3)
        XCTAssertEqual(progress.getLevelBestMoves(1), 12)
        XCTAssertEqual(progress.highestUnlockedLevel, 2)
        XCTAssertTrue(progress.isLevelUnlocked(2))

        // Level 2 par is 20. Cleared in 28 (<= 30) -> 2 stars!
        let stars2 = progress.recordLevelCompletion(levelId: 2, moves: 28, parMoves: 20)
        XCTAssertEqual(stars2, 2)
        XCTAssertEqual(progress.highestUnlockedLevel, 3)

        // Level 3 par is 20. Cleared in 45 (> 30) -> 1 star!
        let stars3 = progress.recordLevelCompletion(levelId: 3, moves: 45, parMoves: 20)
        XCTAssertEqual(stars3, 1)
        XCTAssertEqual(progress.highestUnlockedLevel, 4)
    }

    func testLevelValidationAdjacencyViolation() {
        let invalidLevel = LevelDefinition(
            schemaVersion: 1,
            levelId: 99,
            difficulty: "EASY",
            gridWidth: 4,
            gridHeight: 6,
            exit: ExitGateDefinition(x: 1, y: 5, direction: "SOUTH"),
            obstacles: [],
            snakes: [
                SnakeDefinition(id: "s1", colorPalette: "RED_STRIPED", facingDirection: "SOUTH", segments: [
                    GridPosition(x: 0, y: 0), GridPosition(x: 0, y: 2) // Manhattan distance = 2 (Violation)
                ])
            ],
            parMoves: 5,
            validationMetadata: ValidationMetadata(isSolvable: false, minimumMoves: 5, checksumSHA256: "dummy")
        )

        XCTAssertThrowsError(try LevelValidator.validate(level: invalidLevel)) { error in
            guard case ValidationError.snakeNonAdjacentSegments = error else {
                XCTFail("Expected snakeNonAdjacentSegments error, got \(error)")
                return
            }
        }
    }

    func testLevel001FallbackLoadsAndConvertsToBoardState() {
        let level1 = try? LevelLoader.shared.loadLevel(levelId: 1)
        XCTAssertNotNil(level1)
        XCTAssertEqual(level1?.levelId, 1)
        XCTAssertEqual(level1?.gridWidth, 4)
        XCTAssertEqual(level1?.gridHeight, 6)

        if let lvl = level1 {
            let state = lvl.toBoardState()
            XCTAssertEqual(state.size.width, 4)
            XCTAssertEqual(state.size.height, 6)
            XCTAssertEqual(state.snakes.count, 2)
            XCTAssertEqual(state.exit.position, GridPosition(x: 1, y: 5))
            XCTAssertEqual(state.exit.direction, .south)
            XCTAssertFalse(state.isLevelWon)
        }
    }

    func testLevelTimeLimitsPerDifficulty() {
        let easyLevel = LevelDefinition(
            schemaVersion: 1, levelId: 1, difficulty: "EASY", gridWidth: 4, gridHeight: 6,
            exit: ExitGateDefinition(x: 1, y: 5, direction: "SOUTH"), obstacles: [], snakes: [],
            parMoves: 10, validationMetadata: ValidationMetadata(isSolvable: true, minimumMoves: 10, checksumSHA256: "dummy")
        )
        XCTAssertEqual(easyLevel.timeLimitSeconds, 60)

        let mediumLevel = LevelDefinition(
            schemaVersion: 1, levelId: 9, difficulty: "MEDIUM", gridWidth: 4, gridHeight: 7,
            exit: ExitGateDefinition(x: 1, y: 6, direction: "SOUTH"), obstacles: [], snakes: [],
            parMoves: 20, validationMetadata: ValidationMetadata(isSolvable: true, minimumMoves: 20, checksumSHA256: "dummy")
        )
        XCTAssertEqual(mediumLevel.timeLimitSeconds, 50)

        let hardLevel = LevelDefinition(
            schemaVersion: 1, levelId: 13, difficulty: "HARD", gridWidth: 4, gridHeight: 7,
            exit: ExitGateDefinition(x: 1, y: 6, direction: "SOUTH"), obstacles: [], snakes: [],
            parMoves: 30, validationMetadata: ValidationMetadata(isSolvable: true, minimumMoves: 30, checksumSHA256: "dummy")
        )
        XCTAssertEqual(hardLevel.timeLimitSeconds, 40)

        let expertLevel = LevelDefinition(
            schemaVersion: 1, levelId: 17, difficulty: "EXPERT", gridWidth: 4, gridHeight: 7,
            exit: ExitGateDefinition(x: 1, y: 6, direction: "SOUTH"), obstacles: [], snakes: [],
            parMoves: 40, validationMetadata: ValidationMetadata(isSolvable: true, minimumMoves: 40, checksumSHA256: "dummy")
        )
        XCTAssertEqual(expertLevel.timeLimitSeconds, 35)
    }
}
