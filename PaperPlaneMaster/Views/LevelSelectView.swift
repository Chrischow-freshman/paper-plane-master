import SwiftUI

struct LevelSelectView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @StateObject private var viewModel: LevelViewModel

    init() {
        _viewModel = StateObject(wrappedValue: LevelViewModel(playerData: PlayerData()))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.45, green: 0.72, blue: 0.95),
                         Color(red: 0.70, green: 0.88, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                headerView
                chapterSelector
                levelGrid
            }
        }
        .onAppear {
            viewModel.update(with: gameVM.playerData)
        }
    }

    private var headerView: some View {
        HStack {
            Button(action: { gameVM.navigate(to: .mainMenu) }) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Circle().fill(Color.white.opacity(0.2)))
            }

            Spacer()

            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(.yellow)
                    Text("\(viewModel.totalStars)/\(viewModel.totalPossibleStars)")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundColor(.white)
                }

                ProgressView(value: viewModel.starProgress)
                    .tint(.yellow)
                    .frame(width: 120)
            }

            Spacer()

            Button(action: {}) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 8)
    }

    private var chapterSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.chapters) { chapter in
                    ChapterCell(
                        chapter: chapter,
                        isSelected: viewModel.selectedChapter == chapter.id
                    ) {
                        viewModel.selectChapter(chapter.id)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    private var levelGrid: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3), spacing: 16) {
                ForEach(viewModel.currentChapterLevels) { level in
                    LevelCell(
                        level: level,
                        status: viewModel.statusForLevel(level),
                        onTap: {
                            if viewModel.isLevelAccessible(level) {
                                gameVM.selectLevel(level)
                            }
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
}

struct ChapterCell: View {
    let chapter: Chapter
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: chapterIcon)
                    .font(.title2)
                Text(chapter.name)
                    .font(.system(.caption, design: .rounded).weight(.medium))
            }
            .foregroundColor(isSelected ? .white : .white.opacity(0.6))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.blue.opacity(0.4) : Color.white.opacity(0.1))
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.white.opacity(0.5) : Color.clear, lineWidth: 1)
            )
        }
    }

    private var chapterIcon: String {
        switch chapter.theme {
        case "park": return "building.2.fill"
        case "beach": return "water.waves"
        case "valley": return "mountain.2.fill"
        case "snow": return "snowflake"
        case "cloud": return "cloud.fill"
        default: return "map.fill"
        }
    }
}

struct LevelCell: View {
    let level: Level
    let status: LevelStatus
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(backgroundColor)
                        .frame(width: 56, height: 56)

                    switch status {
                    case .locked:
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.6))
                    case .unlocked:
                        Text("\(level.id)")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundColor(.white)
                    case .completed(let stars):
                        VStack(spacing: 2) {
                            Text("\(level.id)")
                                .font(.system(.caption2, design: .rounded).weight(.bold))
                                .foregroundColor(.white)
                            HStack(spacing: 1) {
                                ForEach(0..<3) { i in
                                    Image(systemName: i < stars ? "star.fill" : "star")
                                        .font(.system(size: 8))
                                        .foregroundColor(.yellow)
                                }
                            }
                        }
                    }
                }

                Text(level.name)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(1)

                Text("\(Int(level.targetDistance))m")
                    .font(.system(.caption2, design: .rounded).weight(.medium))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(isEnabled ? 0.15 : 0.05))
            )
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }

    private var isEnabled: Bool {
        switch status {
        case .locked: return false
        default: return true
        }
    }

    private var backgroundColor: Color {
        switch status {
        case .locked: return Color.gray.opacity(0.4)
        case .unlocked: return Color.blue.opacity(0.5)
        case .completed(let stars):
            if stars >= 3 { return Color.yellow.opacity(0.6) }
            if stars >= 2 { return Color.orange.opacity(0.5) }
            return Color.green.opacity(0.5)
        }
    }
}
