import Foundation

public struct BoardSize: Codable, Hashable, Equatable {
    public let width: Int
    public let height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }

    public func contains(_ pos: GridPosition) -> Bool {
        return pos.x >= 0 && pos.x < width && pos.y >= 0 && pos.y < height
    }
}

public struct Obstacle: Codable, Hashable, Equatable {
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

    public func occupies(_ pos: GridPosition) -> Bool {
        return pos.x >= x && pos.x < (x + width) && pos.y >= y && pos.y < (y + height)
    }

    public var allOccupiedPositions: [GridPosition] {
        var positions: [GridPosition] = []
        for ox in x..<(x + width) {
            for oy in y..<(y + height) {
                positions.append(GridPosition(x: ox, y: oy))
            }
        }
        return positions
    }
}

public struct ExitGate: Codable, Hashable, Equatable {
    public let x: Int
    public let y: Int
    public let direction: GridDirection

    public init(x: Int, y: Int, direction: GridDirection) {
        self.x = x
        self.y = y
        self.direction = direction
    }

    public var position: GridPosition {
        return GridPosition(x: x, y: y)
    }
}
