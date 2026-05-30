import Foundation

final class StoreViewModel: ObservableObject {
    @Published var playerCoins: Int
    @Published var playerGems: Int
    @Published var ownedPartIDs: Set<String>
    @Published var selectedCategory: PartType = .fuselage

    private var playerData: PlayerData

    var availableParts: [Part] {
        Part.allParts.filter { $0.type == selectedCategory }
    }

    init(playerData: PlayerData) {
        self.playerData = playerData
        self.playerCoins = playerData.coins
        self.playerGems = playerData.gems
        self.ownedPartIDs = playerData.ownedPartIDs
    }

    func update(with playerData: PlayerData) {
        self.playerData = playerData
        self.playerCoins = playerData.coins
        self.playerGems = playerData.gems
        self.ownedPartIDs = playerData.ownedPartIDs
    }

    func isOwned(_ part: Part) -> Bool {
        ownedPartIDs.contains(part.id)
    }

    func canAfford(_ part: Part) -> Bool {
        playerCoins >= part.cost
    }

    func purchase(_ part: Part) -> Bool {
        guard !isOwned(part) else { return false }
        guard canAfford(part) else { return false }

        var data = playerData
        let success = data.purchasePart(part)
        if success {
            playerData = data
            playerCoins = data.coins
            ownedPartIDs = data.ownedPartIDs
        }
        return success
    }

    func selectCategory(_ type: PartType) {
        withAnimation(.easeInOut(duration: 0.25)) {
            selectedCategory = type
        }
    }

    var ownedCount: Int {
        ownedPartIDs.count
    }

    var totalPartsCount: Int {
        Part.allParts.count
    }

    var collectionProgress: CGFloat {
        guard totalPartsCount > 0 else { return 0 }
        return CGFloat(ownedCount) / CGFloat(totalPartsCount)
    }
}
