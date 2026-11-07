import Foundation

/// Represents a single snake entity on the board.
/// segments[0] is always the Head. segments[segments.count - 1] is always the Tail.
public struct Snake: Codable, Hashable, Equatable {
    public let id: String
    public let colorPalette: String
    public var facingDirection: GridDirection
    public var segments: [GridPosition]
    public var isEscaped: Bool

    public init(id: String, colorPalette: String, facingDirection: GridDirection, segments: [GridPosition], isEscaped: Bool = false) {
        self.id = id
        self.colorPalette = colorPalette
        self.facingDirection = facingDirection
        self.segments = segments
        self.isEscaped = isEscaped
    }

    /// Current head coordinate
    public var head: GridPosition {
        precondition(!segments.isEmpty, "Snake segments list must not be empty")
        return segments[0]
    }

    /// Current tail coordinate
    public var tail: GridPosition {
        precondition(!segments.isEmpty, "Snake segments list must not be empty")
        return segments[segments.count - 1]
    }

    /// Length of the snake in grid tiles
    public var length: Int {
        return segments.count
    }

    /// Advances the snake 1 step in the specified direction.
    /// Returns the coordinate of the vacated old tail tile.
    public mutating func advance(direction: GridDirection) -> GridPosition {
        let newHead = head + direction
        let oldTail = tail
        // Shift segments: head moves to newHead, each segment k takes position of k-1
        var newSegments = [newHead]
        for k in 0..<(segments.count - 1) {
            newSegments.append(segments[k])
        }
        self.segments = newSegments
        self.facingDirection = direction
        return oldTail
    }
}
