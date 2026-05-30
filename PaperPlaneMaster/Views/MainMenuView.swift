import SwiftUI
import GameKit

struct MainMenuView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var isAnimating = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.53, green: 0.81, blue: 0.98),
                         Color(red: 0.75, green: 0.90, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 8) {
                    Text("Paper Plane")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(radius: 4)

                    Text("Master")
                        .font(.system(size: 36, weight: .light, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                        .shadow(radius: 3)
                }
                .scaleEffect(isAnimating ? 1.0 : 0.8)
                .opacity(isAnimating ? 1 : 0)

                Spacer().frame(height: 60)

                VStack(spacing: 16) {
                    MenuButton(title: "开始游戏", icon: "play.fill", color: .blue) {
                        gameVM.navigate(to: .levelSelect)
                    }

                    MenuButton(title: "我的飞机", icon: "airplane", color: .orange) {
                        gameVM.navigate(to: .partsCollection)
                    }

                    MenuButton(title: "商店", icon: "cart.fill", color: .green) {
                        gameVM.navigate(to: .store)
                    }

                    MenuButton(title: "排行榜", icon: "trophy.fill", color: .yellow) {
                        showGameCenter()
                    }
                }

                Spacer()

                HStack(spacing: 20) {
                    ResourceBadge(icon: "bitcoinsign.circle.fill", value: "\(gameVM.playerData.coins)", color: .yellow)
                    ResourceBadge(icon: "bolt.fill", value: "\(gameVM.playerData.energy)/10", color: .blue)
                }
                .padding(.bottom, 8)

                Button(action: { showSettings = true }) {
                    Image(systemName: "gearshape.fill")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                isAnimating = true
            }
            gameVM.authenticateGameCenter()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    private func showGameCenter() {
        guard let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first else {
            return
        }
        let gcVC = GKGameCenterViewController()
        gcVC.gameCenterDelegate = GameCenterDelegate()
        rootVC.present(gcVC, animated: true)
    }
}

struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .frame(width: 28)
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .opacity(0.5)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: 280)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(color.opacity(0.3))
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

struct ResourceBadge: View {
    let icon: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(color.opacity(0.25))
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
        )
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var gameVM: GameViewModel
    @State private var soundEnabled = true
    @State private var musicEnabled = true
    @State private var hapticEnabled = true

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.53, green: 0.81, blue: 0.98),
                             Color(red: 0.85, green: 0.93, blue: 1.0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    SettingsToggleRow(title: "音效", icon: "speaker.wave.2.fill",
                                      isOn: $soundEnabled) { gameVM.playerData.settings.soundEnabled = $0 }
                    SettingsToggleRow(title: "音乐", icon: "music.note",
                                      isOn: $musicEnabled) { gameVM.playerData.settings.musicEnabled = $0 }
                    SettingsToggleRow(title: "触觉反馈", icon: "hand.tap.fill",
                                      isOn: $hapticEnabled) { gameVM.playerData.settings.hapticEnabled = $0 }

                    Divider().background(Color.white.opacity(0.3)).padding(.horizontal, 20)

                    Button(role: .destructive, action: {}) {
                        Label("重置全部进度", systemImage: "trash")
                    }
                    .padding(.top, 20)

                    Spacer()
                }
                .padding(.top, 20)
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    var onChanged: (Bool) -> Void = { _ in }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundColor(.white)
            Text(title)
                .foregroundColor(.white)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.blue)
                .onChange(of: isOn) { newValue in
                    onChanged(newValue)
                }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
}

class GameCenterDelegate: NSObject, GKGameCenterControllerDelegate {
    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}
