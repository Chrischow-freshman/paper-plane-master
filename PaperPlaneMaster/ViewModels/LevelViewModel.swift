import Foundation

final class LevelViewModel: ObservableObject {
    @Published var chapters: [Chapter]
    @Published var levels: [Int: [Level]]
    @Published var levelStatuses: [Int: LevelStatus]
    @Published var selectedChapter: Int = 1

    private var playerData: PlayerData

    init(playerData: PlayerData) {
        self.playerData = playerData
        self.chapters = Chapter.allChapters

        var levelMap: [Int: [Level]] = [:]
        for chapter in Chapter.allChapters {
            levelMap[chapter.id] = Level.levels(for: chapter.id)
        }
        self.levels = levelMap

        var statuses: [Int: LevelStatus] = [:]
        for level in Level.allLevels {
            statuses[level.id] = playerData.levelStatus(for: level)
        }
        self.levelStatuses = statuses
    }

    func update(with playerData: PlayerData) {
        self.playerData = playerData
        for level in Level.allLevels {
            levelStatuses[level.id] = playerData.levelStatus(for: level)
        }
    }

    func selectChapter(_ chapterId: Int) {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedChapter = chapterId
        }
    }

    var currentChapterLevels: [Level] {
        levels[selectedChapter] ?? []
    }

    var totalStars: Int {
        playerData.levelStars.values.reduce(0, +)
    }

    var totalPossibleStars: Int {
        Level.allLevels.count * 3
    }

    var starProgress: CGFloat {
        guard totalPossibleStars > 0 else { return 0 }
        return CGFloat(totalStars) / CGFloat(totalPossibleStars)
    }

    var completedLevels: Int {
        playerData.levelStars.count
    }

    func statusForLevel(_ level: Level) -> LevelStatus {
        levelStatuses[level.id] ?? .locked
    }

    func isLevelAccessible(_ level: Level) -> Bool {
        switch statusForLevel(level) {
        case .locked: return false
        case .unlocked, .completed: return true
        }
    }
}
