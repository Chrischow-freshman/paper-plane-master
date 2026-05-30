import Foundation

struct PlayerData: Codable {
    var coins: Int
    var gems: Int
    var energy: Int
    var maxEnergy: Int
    var ownedPartIDs: Set<String>
    var currentLevel: Int
    var levelStars: [Int: Int]
    var totalDistance: CGFloat
    var totalFlights: Int
    var bestDistance: CGFloat
    var lastEnergyRefillDate: Date
    var selectedFuselageID: String
    var selectedWingID: String
    var selectedTailID: String
    var settings: PlayerSettings

    struct PlayerSettings: Codable {
        var soundEnabled: Bool = true
        var musicEnabled: Bool = true
        var hapticEnabled: Bool = true
    }

    init() {
        coins = 0
        gems = 5
        energy = 10
        maxEnergy = 10
        ownedPartIDs = ["fuselage_basic", "wing_basic", "tail_basic"]
        currentLevel = 1
        levelStars = [:]
        totalDistance = 0
        totalFlights = 0
        bestDistance = 0
        lastEnergyRefillDate = Date()
        selectedFuselageID = "fuselage_basic"
        selectedWingID = "wing_basic"
        selectedTailID = "tail_basic"
        settings = PlayerSettings()
    }

    var ownedParts: [Part] {
        Part.allParts.filter { ownedPartIDs.contains($0.id) }
    }

    var selectedConfig: PaperPlaneConfig {
        let fuselage = ownedParts.first { $0.id == selectedFuselageID } ?? .defaultFuselage
        let wing = ownedParts.first { $0.id == selectedWingID } ?? .defaultWing
        let tail = ownedParts.first { $0.id == selectedTailID } ?? .defaultTail
        return PaperPlaneConfig(fuselage: fuselage, wing: wing, tail: tail)
    }

    var isPartOwned: (String) -> Bool {
        { [ownedPartIDs] partID in ownedPartIDs.contains(partID) }
    }

    mutating func purchasePart(_ part: Part) -> Bool {
        guard !ownedPartIDs.contains(part.id) else { return false }
        guard coins >= part.cost else { return false }
        coins -= part.cost
        ownedPartIDs.insert(part.id)
        return true
    }

    mutating func completeLevel(_ level: Level, distance: CGFloat) -> Int {
        let stars = level.starCount(for: distance)
        let previousStars = levelStars[level.id] ?? 0
        if stars > previousStars {
            levelStars[level.id] = stars
        }

        totalFlights += 1
        totalDistance += distance
        bestDistance = max(bestDistance, distance)

        if stars >= 1 && level.id >= currentLevel {
            currentLevel = level.id + 1
        }

        if stars >= 1 {
            let coinReward = stars * 50 + (level.chapter - 1) * 10
            coins += coinReward
            return coinReward
        }

        return 0
    }

    mutating func refillEnergy() {
        let now = Date()
        let secondsElapsed = now.timeIntervalSince(lastEnergyRefillDate)
        let energyGained = Int(secondsElapsed / 300)
        if energyGained > 0 {
            energy = min(maxEnergy, energy + energyGained)
            lastEnergyRefillDate = now
        }
    }

    mutating func consumeEnergy() -> Bool {
        refillEnergy()
        guard energy > 0 else { return false }
        energy -= 1
        return true
    }

    func levelStatus(for level: Level) -> LevelStatus {
        if let stars = levelStars[level.id] {
            return .completed(stars: stars)
        }
        if level.id <= currentLevel {
            return .unlocked
        }
        return .locked
    }
}

enum LevelStatus {
    case locked
    case unlocked
    case completed(stars: Int)
}
