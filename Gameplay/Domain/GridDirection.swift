import Foundation

/// Cardinal movement directions conforming to the Shared Gameplay Specification.
public enum GridDirection: String, Codable, CaseIterable, Hashable {
    case north = "NORTH"
    case south = "SOUTH"
    case east = "EAST"
    case west = "WEST"

    /// Horizontal offset
    public var dx: Int {
        switch self {
        case .north, .south: return 0
        case .east: return 1
        case .west: return -1
        }
    }

    /// Vertical offset (Top-Left origin: South is positive Y, North is negative Y)
    public var dy: Int {
        switch self {
        case .north: return -1
        case .south: return 1
        case .east, .west: return 0
        }
    }

    /// Opposite cardinal direction
    public var opposite: GridDirection {
        switch self {
        case .north: return .south
        case .south: return .north
        case .east: return .west
        case .west: return .east
        }
    }
}
