import SwiftUI

struct StoreView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @StateObject private var storeVM: StoreViewModel
    @State private var selectedPartForBuy: Part? = nil
    @State private var showPurchaseAlert = false
    @State private var purchaseSuccess = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)

    init() {
        _storeVM = StateObject(wrappedValue: StoreViewModel(playerData: PlayerData()))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.92, green: 0.95, blue: 0.98),
                         Color(red: 0.98, green: 0.99, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                navigationBar
                playerResources
                categorySelector
                partsGrid
            }
        }
        .onAppear {
            storeVM.update(with: gameVM.playerData)
        }
        .alert("购买部件", isPresented: $showPurchaseAlert) {
            Button("取消", role: .cancel) {}
            Button("确认购买") {
                if let part = selectedPartForBuy, storeVM.purchase(part) {
                    purchaseSuccess = true
                    var data = gameVM.playerData
                    data.coins = storeVM.playerCoins
                    data.ownedPartIDs = storeVM.ownedPartIDs
                    gameVM.playerData = data
                    gameVM.saveData()
                }
            }
        } message: {
            if let part = selectedPartForBuy {
                Text("确定花费 \(part.cost) 金币购买「\(part.name)」吗？")
            }
        }
        .alert("购买成功", isPresented: $purchaseSuccess) {
            Button("好的") {}
        } message: {
            Text("新部件已加入你的收藏!")
        }
    }

    private var navigationBar: some View {
        HStack {
            Button(action: { gameVM.navigate(to: .mainMenu) }) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("商店")
                .font(.system(.headline, design: .rounded).weight(.bold))

            Spacer()

            Text("\(storeVM.ownedCount)/\(storeVM.totalPartsCount)")
                .font(.system(.caption, design: .rounded).weight(.medium))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 8)
    }

    private var playerResources: some View {
        HStack(spacing: 20) {
            HStack(spacing: 6) {
                Image(systemName: "bitcoinsign.circle.fill")
                    .foregroundColor(.yellow)
                    .font(.title3)
                Text("\(storeVM.playerCoins)")
                    .font(.system(.headline, design: .rounded).weight(.bold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
            )

            Spacer()

            ProgressView(value: storeVM.collectionProgress)
                .tint(.blue)
                .frame(width: 80)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private var categorySelector: some View {
        HStack(spacing: 8) {
            ForEach(PartType.allCases, id: \.self) { type in
                Button(action: { storeVM.selectCategory(type) }) {
                    HStack(spacing: 4) {
                        Image(systemName: iconFor(type))
                            .font(.caption)
                        Text(labelFor(type))
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                    }
                    .foregroundColor(storeVM.selectedCategory == type ? .white : .gray)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(storeVM.selectedCategory == type ? Color.blue : Color.gray.opacity(0.1))
                    )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private var partsGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(storeVM.availableParts) { part in
                    StorePartCard(
                        part: part,
                        isOwned: storeVM.isOwned(part),
                        canAfford: storeVM.canAfford(part),
                        onBuy: {
                            selectedPartForBuy = part
                            showPurchaseAlert = true
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func iconFor(_ type: PartType) -> String {
        switch type {
        case .fuselage: return "rectangle.roundedtop.fill"
        case .wing: return "arrow.left.and.right"
        case .tail: return "arrow.up.and.down"
        }
    }

    private func labelFor(_ type: PartType) -> String {
        switch type {
        case .fuselage: return "机身"
        case .wing: return "机翼"
        case .tail: return "尾翼"
        }
    }
}

struct StorePartCard: View {
    let part: Part
    let isOwned: Bool
    let canAfford: Bool
    let onBuy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                RarityBadge(rarity: part.rarity)
                Spacer()
                if isOwned {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }

            Text(part.name)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))

            HStack(spacing: 12) {
                Label(String(format: "%.1f", part.weight), systemImage: "scalemass")
                Label(String(format: "%.1f", part.liftCoefficient), systemImage: "arrow.up")
                Label(String(format: "%.1f", part.stability), systemImage: "equal.circle")
            }
            .font(.system(size: 10))
            .foregroundColor(.secondary)

            if !isOwned {
                Button(action: onBuy) {
                    HStack(spacing: 4) {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .font(.caption)
                        Text("\(part.cost)")
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(canAfford ? Color.blue : Color.gray.opacity(0.4))
                    )
                }
                .disabled(!canAfford)
            } else {
                Label("已拥有", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        )
    }
}

struct PartsCollectionView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var selectedType: PartType = .fuselage

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.92, green: 0.95, blue: 0.98),
                         Color(red: 0.98, green: 0.99, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: { gameVM.navigate(to: .mainMenu) }) {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("我的飞机")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                    Spacer()
                    Button(action: { gameVM.navigate(to: .store) }) {
                        Image(systemName: "cart.fill")
                            .font(.title3)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)

                Picker("类型", selection: $selectedType) {
                    Text("机身").tag(PartType.fuselage)
                    Text("机翼").tag(PartType.wing)
                    Text("尾翼").tag(PartType.tail)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                        let ownedParts = gameVM.playerData.ownedParts.filter { $0.type == selectedType }
                        ForEach(ownedParts) { part in
                            PartCard(
                                part: part,
                                isSelected: isCurrentlyEquipped(part),
                                isOwned: true,
                                onSelect: {}
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    private func isCurrentlyEquipped(_ part: Part) -> Bool {
        switch part.type {
        case .fuselage: return part.id == gameVM.playerData.selectedFuselageID
        case .wing: return part.id == gameVM.playerData.selectedWingID
        case .tail: return part.id == gameVM.playerData.selectedTailID
        }
    }
}
