import Foundation

final class BuilderViewModel: ObservableObject {
    @Published var selectedFuselage: Part
    @Published var selectedWing: Part
    @Published var selectedTail: Part
    @Published var currentConfig: PaperPlaneConfig

    private var ownedPartIDs: Set<String>

    var availableFuselages: [Part] {
        Part.parts(of: .fuselage).filter { ownedPartIDs.contains($0.id) }
    }

    var availableWings: [Part] {
        Part.parts(of: .wing).filter { ownedPartIDs.contains($0.id) }
    }

    var availableTails: [Part] {
        Part.parts(of: .tail).filter { ownedPartIDs.contains($0.id) }
    }

    var configSummary: ConfigSummary {
        ConfigSummary(
            weight: currentConfig.totalWeight,
            lift: currentConfig.totalLiftCoefficient,
            drag: currentConfig.totalDragCoefficient,
            stability: currentConfig.totalStability,
            rarity: rarityDescription
        )
    }

    private var rarityDescription: String {
        let score = currentConfig.totalRarityScore
        if score >= 7 { return "传说级" }
        if score >= 5 { return "史诗级" }
        if score >= 3 { return "稀有级" }
        return "普通级"
    }

    init(playerData: PlayerData) {
        self.ownedPartIDs = playerData.ownedPartIDs
        let config = playerData.selectedConfig
        self.selectedFuselage = config.fuselage
        self.selectedWing = config.wing
        self.selectedTail = config.tail
        self.currentConfig = config
    }

    func selectFuselage(_ part: Part) {
        selectedFuselage = part
        updateConfig()
    }

    func selectWing(_ part: Part) {
        selectedWing = part
        updateConfig()
    }

    func selectTail(_ part: Part) {
        selectedTail = part
        updateConfig()
    }

    func applyRecommended() {
        let fuselages = availableFuselages
        let wings = availableWings
        let tails = availableTails

        let lightFuselage = fuselages.min(by: { $0.weight < $1.weight })
        let highLiftWing = wings.max(by: { $0.liftCoefficient < $1.liftCoefficient })
        let stableTail = tails.max(by: { $0.stability < $1.stability })

        if let f = lightFuselage { selectedFuselage = f }
        if let w = highLiftWing { selectedWing = w }
        if let t = stableTail { selectedTail = t }
        updateConfig()
    }

    func update(with playerData: PlayerData) {
        self.ownedPartIDs = playerData.ownedPartIDs
        let config = playerData.selectedConfig
        self.selectedFuselage = config.fuselage
        self.selectedWing = config.wing
        self.selectedTail = config.tail
        self.currentConfig = config
    }

    func isOwned(_ partID: String) -> Bool {
        ownedPartIDs.contains(partID)
    }

    private func updateConfig() {
        currentConfig = PaperPlaneConfig(
            fuselage: selectedFuselage,
            wing: selectedWing,
            tail: selectedTail
        )
    }
}

struct ConfigSummary {
    let weight: CGFloat
    let lift: CGFloat
    let drag: CGFloat
    let stability: CGFloat
    let rarity: String

    var weightRating: Int {
        if weight < 1.2 { return 5 }
        if weight < 1.5 { return 4 }
        if weight < 1.8 { return 3 }
        if weight < 2.2 { return 2 }
        return 1
    }

    var liftRating: Int {
        if lift > 2.0 { return 5 }
        if lift > 1.5 { return 4 }
        if lift > 1.0 { return 3 }
        if lift > 0.5 { return 2 }
        return 1
    }

    var dragRating: Int {
        if drag < 0.5 { return 5 }
        if drag < 0.7 { return 4 }
        if drag < 0.9 { return 3 }
        if drag < 1.2 { return 2 }
        return 1
    }

    var stabilityRating: Int {
        if stability > 0.8 { return 5 }
        if stability > 0.6 { return 4 }
        if stability > 0.4 { return 3 }
        if stability > 0.2 { return 2 }
        return 1
    }
}
