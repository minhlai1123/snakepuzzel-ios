import Foundation

/// Manages local user campaign progression using UserDefaults.
/// Tracks unlocked levels (1 through 20), best move counts, and 3-star ratings.
public final class CampaignProgressManager {
    public static let shared = CampaignProgressManager()

    private let defaults = UserDefaults.standard
    private let keyHighestUnlocked = "snake_puzzle_3d_highest_unlocked_level"

    private init() {}

    public var highestUnlockedLevel: Int {
        get {
            let val = defaults.integer(forKey: keyHighestUnlocked)
            return val < 1 ? 1 : min(val, 20)
        }
        set {
            let clamped = max(1, min(newValue, 20))
            defaults.set(clamped, forKey: keyHighestUnlocked)
        }
    }

    public func isLevelUnlocked(_ levelId: Int) -> Bool {
        if levelId <= 1 { return true }
        return levelId <= highestUnlockedLevel
    }

    public func getLevelStars(_ levelId: Int) -> Int {
        return defaults.integer(forKey: "level_\(levelId)_stars")
    }

    public func getLevelBestMoves(_ levelId: Int) -> Int {
        return defaults.integer(forKey: "level_\(levelId)_best_moves")
    }

    @discardableResult
    public func recordLevelCompletion(levelId: Int, moves: Int, parMoves: Int) -> Int {
        let stars: Int
        if moves <= parMoves {
            stars = 3
        } else if moves <= Int(Double(parMoves) * 1.5) {
            stars = 2
        } else {
            stars = 1
        }

        let oldStars = getLevelStars(levelId)
        let oldBest = getLevelBestMoves(levelId)

        if stars > oldStars {
            defaults.set(stars, forKey: "level_\(levelId)_stars")
        }
        if oldBest == 0 || moves < oldBest {
            defaults.set(moves, forKey: "level_\(levelId)_best_moves")
        }

        if levelId >= highestUnlockedLevel && highestUnlockedLevel < 20 {
            highestUnlockedLevel = levelId + 1
        }

        return stars
    }

    public func resetProgress() {
        defaults.removeObject(forKey: keyHighestUnlocked)
        for i in 1...20 {
            defaults.removeObject(forKey: "level_\(i)_stars")
            defaults.removeObject(forKey: "level_\(i)_best_moves")
        }
    }
}
