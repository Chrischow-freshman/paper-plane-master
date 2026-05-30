import Foundation

struct PaperPlaneConfig: Codable, Equatable {
    var fuselage: Part
    var wing: Part
    var tail: Part

    var totalWeight: CGFloat {
        fuselage.weight + wing.weight + tail.weight
    }

    var totalLiftCoefficient: CGFloat {
        PhysicsConfig.computeTotalLiftCoefficient(
            wingCl: wing.liftCoefficient,
            tailStability: tail.stability
        )
    }

    var totalDragCoefficient: CGFloat {
        PhysicsConfig.computeTotalDragCoefficient(
            fuselageCd: fuselage.dragCoefficient,
            wingCd: wing.dragCoefficient,
            tailCd: tail.dragCoefficient
        )
    }

    var totalStability: CGFloat {
        tail.stability
    }

    var totalRarityScore: Int {
        fuselage.rarity.order + wing.rarity.order + tail.rarity.order
    }

    var displayName: String {
        "\(fuselage.name) + \(wing.name) + \(tail.name)"
    }

    static let `default` = PaperPlaneConfig(
        fuselage: .defaultFuselage,
        wing: .defaultWing,
        tail: .defaultTail
    )
}
