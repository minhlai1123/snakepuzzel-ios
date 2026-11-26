import Foundation
import CryptoKit

public enum ValidationError: Error, Equatable {
    case missingField(String)
    case gridOutOfBounds(width: Int, height: Int)
    case exitOutOfBounds(x: Int, y: Int)
    case obstacleOutOfBounds(x: Int, y: Int)
    case obstacleOverlap(x: Int, y: Int)
    case snakeTooShort(id: String, length: Int)
    case snakeSegmentOutOfBounds(id: String, segmentIndex: Int, x: Int, y: Int)
    case snakeNonAdjacentSegments(id: String, index1: Int, index2: Int, distance: Int)
    case snakeSelfOverlap(id: String, x: Int, y: Int)
    case snakeInterOverlap(snake1: String, snake2: String, x: Int, y: Int)
    case snakeObstacleOverlap(snakeId: String, x: Int, y: Int)
    case checksumMismatch(claimed: String, calculated: String)
}

public final class LevelValidator {

    public static func validate(level: LevelDefinition) throws {
        let w = level.gridWidth
        let h = level.gridHeight

        // 1. Grid bounds
        guard w >= 3 && w <= 12 && h >= 3 && h <= 16 else {
            throw ValidationError.gridOutOfBounds(width: w, height: h)
        }

        // 2. Exit bounds
        guard level.exit.x >= 0 && level.exit.x < w && level.exit.y >= 0 && level.exit.y < h else {
            throw ValidationError.exitOutOfBounds(x: level.exit.x, y: level.exit.y)
        }

        // 3. Obstacles
        var obstacleCells = Set<GridPosition>()
        for obs in level.obstacles {
            for ox in obs.x..<(obs.x + obs.width) {
                for oy in obs.y..<(obs.y + obs.height) {
                    let p = GridPosition(x: ox, y: oy)
                    guard p.x >= 0 && p.x < w && p.y >= 0 && p.y < h else {
                        throw ValidationError.obstacleOutOfBounds(x: p.x, y: p.y)
                    }
                    guard !obstacleCells.contains(p) else {
                        throw ValidationError.obstacleOverlap(x: p.x, y: p.y)
                    }
                    obstacleCells.insert(p)
                }
            }
        }

        // 4. Snakes
        var occupiedCells: [GridPosition: String] = [:]
        for s in level.snakes {
            guard s.segments.count >= 2 else {
                throw ValidationError.snakeTooShort(id: s.id, length: s.segments.count)
            }

            var snakeInternalCells = Set<GridPosition>()

            for (idx, seg) in s.segments.enumerated() {
                guard seg.x >= 0 && seg.x < w && seg.y >= 0 && seg.y < h else {
                    throw ValidationError.snakeSegmentOutOfBounds(id: s.id, segmentIndex: idx, x: seg.x, y: seg.y)
                }
                guard !obstacleCells.contains(seg) else {
                    throw ValidationError.snakeObstacleOverlap(snakeId: s.id, x: seg.x, y: seg.y)
                }
                guard !snakeInternalCells.contains(seg) else {
                    throw ValidationError.snakeSelfOverlap(id: s.id, x: seg.x, y: seg.y)
                }
                if let otherSnakeId = occupiedCells[seg] {
                    throw ValidationError.snakeInterOverlap(snake1: s.id, snake2: otherSnakeId, x: seg.x, y: seg.y)
                }

                snakeInternalCells.insert(seg)
                occupiedCells[seg] = s.id

                // Adjacency check
                if idx > 0 {
                    let prev = s.segments[idx - 1]
                    let dist = seg.manhattanDistance(to: prev)
                    guard dist == 1 else {
                        throw ValidationError.snakeNonAdjacentSegments(id: s.id, index1: idx - 1, index2: idx, distance: dist)
                    }
                }
            }
        }
    }

    /// Computes canonical SHA-256 using CryptoKit
    public static func computeCanonicalChecksum(jsonData: Data) throws -> String {
        guard let jsonObject = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            throw ValidationError.missingField("Invalid JSON root")
        }

        func canonicalize(_ value: Any) -> Any {
            if let dict = value as? [String: Any] {
                var cleanDict: [String: Any] = [:]
                for key in dict.keys.sorted() {
                    if key == "checksumSHA256" { continue }
                    cleanDict[key] = canonicalize(dict[key]!)
                }
                return cleanDict
            } else if let array = value as? [Any] {
                return array.map { canonicalize($0) }
            }
            return value
        }

        let clean = canonicalize(jsonObject)
        let canonicalData = try JSONSerialization.data(withJSONObject: clean, options: [.sortedKeys])
        let hash = SHA256.hash(data: canonicalData)
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
