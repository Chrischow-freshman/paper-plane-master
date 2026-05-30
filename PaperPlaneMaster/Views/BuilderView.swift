import SwiftUI

struct BuilderView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @StateObject private var builderVM: BuilderViewModel
    @State private var selectedSlot: PartType = .fuselage
    @State private var showDetail: Part? = nil

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)

    init() {
        _builderVM = StateObject(wrappedValue: BuilderViewModel(playerData: PlayerData()))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.86, green: 0.93, blue: 1.0),
                         Color(red: 0.95, green: 0.97, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationBar
                planePreview
                configSummaryBar
                slotSelector
                partsGrid
            }
        }
        .onAppear {
            builderVM.update(with: gameVM.playerData)
        }
        .sheet(item: $showDetail) { part in
            PartDetailView(part: part, isOwned: builderVM.isOwned(part.id))
        }
    }

    private var navigationBar: some View {
        HStack {
            Button(action: { gameVM.navigate(to: .levelSelect) }) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("组装纸飞机")
                .font(.system(.headline, design: .rounded).weight(.bold))

            Spacer()

            Button(action: {
                gameVM.navigate(to: .launch)
            }) {
                HStack(spacing: 6) {
                    Text("发射")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    Image(systemName: "arrow.up.forward")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.blue)
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 8)
    }

    private var planePreview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.53, green: 0.81, blue: 0.98),
                                 Color(red: 0.75, green: 0.90, blue: 1.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 160)
                .padding(.horizontal, 20)

            PaperPlaneDrawing(config: builderVM.currentConfig)
                .frame(width: 180, height: 80)

            VStack {
                HStack {
                    Spacer()
                    Button(action: { builderVM.applyRecommended() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "wand.and.stars")
                                .font(.caption)
                            Text("推荐")
                                .font(.system(.caption, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.orange.opacity(0.6))
                        )
                    }
                    .padding(.trailing, 36)
                    .padding(.top, 16)
                }
                Spacer()
            }
            .frame(height: 160)
        }
    }

    private var configSummaryBar: some View {
        let summary = builderVM.configSummary
        return HStack(spacing: 0) {
            StatPill(label: "重量", value: String(format: "%.1f", summary.weight), rating: summary.weightRating)
            StatPill(label: "升力", value: String(format: "%.1f", summary.lift), rating: summary.liftRating)
            StatPill(label: "阻力", value: String(format: "%.1f", summary.drag), rating: summary.dragRating, inverted: true)
            StatPill(label: "稳定", value: String(format: "%.1f", summary.stability), rating: summary.stabilityRating)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }

    private var slotSelector: some View {
        HStack(spacing: 12) {
            SlotButton(title: "机身", type: .fuselage, selectedSlot: $selectedSlot)
            SlotButton(title: "机翼", type: .wing, selectedSlot: $selectedSlot)
            SlotButton(title: "尾翼", type: .tail, selectedSlot: $selectedSlot)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private var partsGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                let parts = selectedSlot == .fuselage ? builderVM.availableFuselages :
                           selectedSlot == .wing ? builderVM.availableWings :
                           builderVM.availableTails

                ForEach(parts) { part in
                    PartCard(
                        part: part,
                        isSelected: isPartSelected(part),
                        isOwned: builderVM.isOwned(part.id)
                    ) {
                        selectPart(part)
                    }
                    .onTapGesture {
                        showDetail = part
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func isPartSelected(_ part: Part) -> Bool {
        switch part.type {
        case .fuselage: return part.id == builderVM.selectedFuselage.id
        case .wing: return part.id == builderVM.selectedWing.id
        case .tail: return part.id == builderVM.selectedTail.id
        }
    }

    private func selectPart(_ part: Part) {
        switch part.type {
        case .fuselage: builderVM.selectFuselage(part)
        case .wing: builderVM.selectWing(part)
        case .tail: builderVM.selectTail(part)
        }
        gameVM.playerData.selectedFuselageID = builderVM.selectedFuselage.id
        gameVM.playerData.selectedWingID = builderVM.selectedWing.id
        gameVM.playerData.selectedTailID = builderVM.selectedTail.id
        gameVM.saveData()
    }
}


struct PaperPlaneDrawing: View {
    let config: PaperPlaneConfig

    var body: some View {
        Canvas { context, size in
            let centerX = size.width / 2
            let centerY = size.height / 2
            let scale = size.width / 120

            var path = Path()
            path.move(to: CGPoint(x: centerX + 40 * scale, y: centerY))
            path.addLine(to: CGPoint(x: centerX - 20 * scale, y: centerY - 15 * scale))
            path.addLine(to: CGPoint(x: centerX - 30 * scale, y: centerY))
            path.addLine(to: CGPoint(x: centerX - 20 * scale, y: centerY + 15 * scale))
            path.closeSubpath()

            context.fill(path, with: .color(.white))
            context.stroke(path, with: .color(.gray.opacity(0.5)), lineWidth: 2)

            var foldPath = Path()
            foldPath.move(to: CGPoint(x: centerX, y: centerY - 15 * scale))
            foldPath.addLine(to: CGPoint(x: centerX, y: centerY + 15 * scale))
            context.stroke(foldPath, with: .color(.gray.opacity(0.3)), lineWidth: 1)

            var wingFold = Path()
            wingFold.move(to: CGPoint(x: centerX - 10 * scale, y: centerY - 10 * scale))
            wingFold.addLine(to: CGPoint(x: centerX + 10 * scale, y: centerY - 4 * scale))
            wingFold.addLine(to: CGPoint(x: centerX + 10 * scale, y: centerY + 4 * scale))
            wingFold.addLine(to: CGPoint(x: centerX - 10 * scale, y: centerY + 10 * scale))
            context.stroke(wingFold, with: .color(.gray.opacity(0.2)), lineWidth: 0.5)
        }
    }
}

struct StatPill: View {
    let label: String
    let value: String
    let rating: Int
    var inverted: Bool = false

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
            Text(value)
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundColor(.primary)
            HStack(spacing: 1) {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(barColor(for: i))
                        .frame(width: 4, height: 4)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func barColor(for index: Int) -> Color {
        let effectiveIndex = inverted ? (4 - index) : index
        if effectiveIndex < rating {
            switch rating {
            case 5: return .green
            case 4: return .mint
            case 3: return .yellow
            case 2: return .orange
            default: return .red
            }
        }
        return .gray.opacity(0.3)
    }
}

struct SlotButton: View {
    let title: String
    let type: PartType
    @Binding var selectedSlot: PartType

    var body: some View {
        Button(action: { selectedSlot = type }) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundColor(selectedSlot == type ? .white : .gray)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(selectedSlot == type ? Color.blue : Color.gray.opacity(0.1))
                )
        }
    }
}

struct PartCard: View {
    let part: Part
    let isSelected: Bool
    let isOwned: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    RarityBadge(rarity: part.rarity)
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.blue)
                            .font(.subheadline)
                    }
                }

                Text(part.name)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundColor(.primary)

                HStack(spacing: 12) {
                    Label(String(format: "%.1f", part.weight), systemImage: "scalemass")
                    Label(String(format: "%.1f", part.liftCoefficient), systemImage: "arrow.up")
                    Label(String(format: "%.1f", part.stability), systemImage: "equal.circle")
                }
                .font(.system(size: 10))
                .foregroundColor(.secondary)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.9))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct RarityBadge: View {
    let rarity: Rarity

    var body: some View {
        Text(rarityLabel)
            .font(.system(size: 9).weight(.bold))
            .foregroundColor(rarityColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Capsule()
                    .fill(rarityColor.opacity(0.15))
            )
    }

    private var rarityLabel: String {
        switch rarity {
        case .common: return "普通"
        case .rare: return "稀有"
        case .epic: return "史诗"
        case .legendary: return "传说"
        }
    }

    private var rarityColor: Color {
        switch rarity {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .orange
        }
    }
}

struct PartDetailView: View {
    let part: Part
    let isOwned: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()

                VStack(spacing: 20) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.blue.opacity(0.1))
                        .frame(height: 160)
                        .overlay(
                            Image(systemName: partIcon)
                                .font(.system(size: 60))
                                .foregroundColor(partTypeColor)
                        )
                        .padding(.horizontal, 20)

                    VStack(spacing: 8) {
                        Text(part.name)
                            .font(.title2.weight(.bold))
                        RarityBadge(rarity: part.rarity)
                    }

                    HStack(spacing: 30) {
                        StatItem(label: "重量", value: String(format: "%.1f", part.weight))
                        StatItem(label: "升力", value: String(format: "%.1f", part.liftCoefficient))
                        StatItem(label: "阻力", value: String(format: "%.1f", part.dragCoefficient))
                        StatItem(label: "稳定", value: String(format: "%.1f", part.stability))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.white)
                    )
                    .padding(.horizontal, 20)

                    if !isOwned {
                        HStack {
                            Image(systemName: "bitcoinsign.circle.fill")
                                .foregroundColor(.yellow)
                            Text("\(part.cost) 金币")
                                .font(.headline)
                        }
                    } else {
                        Label("已拥有", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }

                    Spacer()
                }
            }
            .navigationTitle("部件详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private var partIcon: String {
        switch part.type {
        case .fuselage: return "rectangle.roundedtop"
        case .wing: return "arrow.left.and.right"
        case .tail: return "arrow.up.and.down"
        }
    }

    private var partTypeColor: Color {
        switch part.type {
        case .fuselage: return .orange
        case .wing: return .blue
        case .tail: return .green
        }
    }
}

struct StatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold))
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
        }
    }
}
