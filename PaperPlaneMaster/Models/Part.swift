import Foundation

enum PartType: String, Codable, CaseIterable {
    case fuselage
    case wing
    case tail
}

enum Rarity: String, Codable, Comparable {
    case common
    case rare
    case epic
    case legendary

    var order: Int {
        switch self {
        case .common: return 0
        case .rare: return 1
        case .epic: return 2
        case .legendary: return 3
        }
    }

    static func < (lhs: Rarity, rhs: Rarity) -> Bool {
        lhs.order < rhs.order
    }
}

struct Part: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let type: PartType
    let rarity: Rarity
    let weight: CGFloat
    let liftCoefficient: CGFloat
    let dragCoefficient: CGFloat
    let stability: CGFloat
    let cost: Int

    init(
        id: String,
        name: String,
        type: PartType,
        rarity: Rarity,
        weight: CGFloat,
        liftCoefficient: CGFloat,
        dragCoefficient: CGFloat,
        stability: CGFloat,
        cost: Int
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.rarity = rarity
        self.weight = weight
        self.liftCoefficient = liftCoefficient
        self.dragCoefficient = dragCoefficient
        self.stability = stability
        self.cost = cost
    }

    static let defaultFuselage = Part(
        id: "fuselage_basic",
        name: "基础机身",
        type: .fuselage,
        rarity: .common,
        weight: 1.0,
        liftCoefficient: 0,
        dragCoefficient: 0.6,
        stability: 0,
        cost: 0
    )

    static let defaultWing = Part(
        id: "wing_basic",
        name: "标准机翼",
        type: .wing,
        rarity: .common,
        weight: 0.5,
        liftCoefficient: 1.2,
        dragCoefficient: 0.8,
        stability: 0,
        cost: 0
    )

    static let defaultTail = Part(
        id: "tail_basic",
        name: "标准尾翼",
        type: .tail,
        rarity: .common,
        weight: 0.2,
        liftCoefficient: 0,
        dragCoefficient: 0.4,
        stability: 0.5,
        cost: 0
    )

    static let allParts: [Part] = [
        .defaultFuselage,
        Part(id: "fuselage_light", name: "轻量机身", type: .fuselage, rarity: .common,
             weight: 0.7, liftCoefficient: 0, dragCoefficient: 0.5, stability: 0, cost: 100),
        Part(id: "fuselage_aero", name: "流线机身", type: .fuselage, rarity: .rare,
             weight: 0.9, liftCoefficient: 0, dragCoefficient: 0.35, stability: 0, cost: 300),
        Part(id: "fuselage_heavy", name: "重型机身", type: .fuselage, rarity: .rare,
             weight: 1.5, liftCoefficient: 0, dragCoefficient: 0.55, stability: 0, cost: 300),
        Part(id: "fuselage_carbon", name: "碳纤机身", type: .fuselage, rarity: .epic,
             weight: 0.5, liftCoefficient: 0, dragCoefficient: 0.3, stability: 0, cost: 800),

        .defaultWing,
        Part(id: "wing_wide", name: "宽幅机翼", type: .wing, rarity: .common,
             weight: 0.7, liftCoefficient: 1.6, dragCoefficient: 1.0, stability: 0, cost: 150),
        Part(id: "wing_swept", name: "后掠翼", type: .wing, rarity: .rare,
             weight: 0.45, liftCoefficient: 1.1, dragCoefficient: 0.55, stability: 0, cost: 350),
        Part(id: "wing_delta", name: "三角翼", type: .wing, rarity: .rare,
             weight: 0.55, liftCoefficient: 1.8, dragCoefficient: 0.9, stability: 0, cost: 350),
        Part(id: "wing_glider", name: "滑翔翼", type: .wing, rarity: .epic,
             weight: 0.6, liftCoefficient: 2.2, dragCoefficient: 0.7, stability: 0, cost: 900),

        .defaultTail,
        Part(id: "tail_large", name: "大型尾翼", type: .tail, rarity: .common,
             weight: 0.3, liftCoefficient: 0, dragCoefficient: 0.5, stability: 0.7, cost: 120),
        Part(id: "tail_split", name: "双垂尾", type: .tail, rarity: .rare,
             weight: 0.25, liftCoefficient: 0, dragCoefficient: 0.45, stability: 0.8, cost: 320),
        Part(id: "tail_t", name: "T型尾翼", type: .tail, rarity: .rare,
             weight: 0.22, liftCoefficient: 0, dragCoefficient: 0.35, stability: 0.75, cost: 320),
        Part(id: "tail_v", name: "V型尾翼", type: .tail, rarity: .epic,
             weight: 0.18, liftCoefficient: 0, dragCoefficient: 0.25, stability: 0.9, cost: 850),
    ]

    static func parts(of type: PartType) -> [Part] {
        allParts.filter { $0.type == type }
    }
}
