import Foundation

/// Represents an integer 2D grid coordinate on the maze board.
/// (0, 0) is the Top-Left cell. X increases to the right, Y increases downward.
public struct GridPosition: Codable, Hashable, Equatable {
    public let x: Int
    public let y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    /// Computes the Manhattan distance to another grid cell: |x1 - x2| + |y1 - y2|
    public func manhattanDistance(to other: GridPosition) -> Int {
        return abs(self.x - other.x) + abs(self.y - other.y)
    }

    /// Translates position by direction vector
    public func translated(by direction: GridDirection) -> GridPosition {
        return GridPosition(x: self.x + direction.dx, y: self.y + direction.dy)
    }

    public static func + (lhs: GridPosition, rhs: GridDirection) -> GridPosition {
        return lhs.translated(by: rhs)
    }
}
