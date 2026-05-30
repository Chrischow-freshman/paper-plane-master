import Foundation

struct Chapter: Identifiable, Codable {
    let id: Int
    let name: String
    let description: String
    let theme: String
    let startLevel: Int
    let endLevel: Int

    static let allChapters: [Chapter] = [
        Chapter(id: 1, name: "城市公园", description: "在城市的天空下开始你的飞行之旅",
                theme: "park", startLevel: 1, endLevel: 10),
        Chapter(id: 2, name: "海边沙滩", description: "海风为你的纸飞机增添动力",
                theme: "beach", startLevel: 11, endLevel: 20),
        Chapter(id: 3, name: "山谷丘陵", description: "穿越山谷，借助上升气流飞得更远",
                theme: "valley", startLevel: 21, endLevel: 30),
        Chapter(id: 4, name: "雪峰高原", description: "在稀薄空气中挑战极限距离",
                theme: "snow", startLevel: 31, endLevel: 40),
        Chapter(id: 5, name: "云端之上", description: "征服最高最远的天空",
                theme: "cloud", startLevel: 41, endLevel: 50),
    ]
}

struct Level: Identifiable, Codable {
    let id: Int
    let chapter: Int
    let name: String
    let targetDistance: CGFloat
    let starThresholds: StarThresholds
    let backgroundTheme: String
    let windStrength: CGFloat
    let unlockRequirement: Int

    struct StarThresholds: Codable {
        let twoStar: CGFloat
        let threeStar: CGFloat
    }

    var isUnlockable: Bool {
        unlockRequirement == 0
    }

    func starCount(for distance: CGFloat) -> Int {
        if distance >= targetDistance * starThresholds.threeStar { return 3 }
        if distance >= targetDistance * starThresholds.twoStar { return 2 }
        if distance >= targetDistance { return 1 }
        return 0
    }

    static let allLevels: [Level] = {
        var levels: [Level] = []
        var levelId = 1

        let chapterConfigs: [(chapter: Int, range: ClosedRange<CGFloat>, name: String, theme: String, wind: CGFloat)] = [
            (1, 10...50, "城市公园", "park", 0),
            (2, 55...100, "海边沙滩", "beach", 5),
            (3, 105...160, "山谷丘陵", "valley", 8),
            (4, 165...220, "雪峰高原", "snow", 12),
            (5, 225...300, "云端之上", "cloud", 15),
        ]

        for config in chapterConfigs {
            let count = 10
            let step = (config.range.upperBound - config.range.lowerBound) / CGFloat(count - 1)

            for i in 0..<count {
                let target = config.range.lowerBound + step * CGFloat(i)
                let twoStar = target * 1.2
                let threeStar = target * 1.5
                let unlockReq = (i == 0 && config.chapter == 1) ? 0 : levelId - 1

                levels.append(Level(
                    id: levelId,
                    chapter: config.chapter,
                    name: "\(config.name) \(i + 1)",
                    targetDistance: target,
                    starThresholds: .init(twoStar: twoStar, threeStar: threeStar),
                    backgroundTheme: config.theme,
                    windStrength: config.wind,
                    unlockRequirement: unlockReq
                ))
                levelId += 1
            }
        }

        return levels
    }()

    static func level(with id: Int) -> Level? {
        allLevels.first { $0.id == id }
    }

    static func levels(for chapter: Int) -> [Level] {
        allLevels.filter { $0.chapter == chapter }
    }
}
