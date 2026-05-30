import SwiftUI

struct ResultView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var showStars = false
    @State private var showDistance = false
    @State private var showButtons = false

    var body: some View {
        ZStack {
            if let result = gameVM.flightResult {
                resultBackground(result: result)

                VStack(spacing: 0) {
                    Spacer()

                    VStack(spacing: 8) {
                        Text(result.passed ? "🎉" : "💪")
                            .font(.system(size: 60))

                        Text(resultTitle(result: result))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                    }
                    .opacity(showDistance ? 1 : 0)
                    .offset(y: showDistance ? 0 : 30)

                    Spacer().frame(height: 24)

                    HStack(spacing: 6) {
                        ForEach(0..<3) { index in
                            Image(systemName: index < result.stars ? "star.fill" : "star")
                                .font(.title)
                                .foregroundColor(index < result.stars ? .yellow : .white.opacity(0.3))
                                .scaleEffect(showStars ? 1.0 : 0.3)
                                .rotationEffect(showStars ? .zero : .degrees(180))
                                .animation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.2 + Double(index) * 0.15), value: showStars)
                        }
                    }

                    Spacer().frame(height: 32)

                    VStack(spacing: 16) {
                        resultDistanceRow(result: result)
                        resultTargetRow(result: result)
                        if result.coinReward > 0 {
                            resultCoinRow(coins: result.coinReward)
                        }
                    }
                    .opacity(showDistance ? 1 : 0)

                    Spacer()

                    if result.passed && gameVM.showAdRewardPrompt {
                        adRewardBanner
                            .padding(.bottom, 16)
                    }

                    HStack(spacing: 16) {
                        ResultButton(title: "重试", icon: "arrow.counterclockwise",
                                     color: .white.opacity(0.2)) {
                            gameVM.retryLevel()
                        }

                        if result.passed {
                            ResultButton(title: "下一关", icon: "arrow.right",
                                         color: .green) {
                                gameVM.nextLevel()
                            }
                        }
                    }
                    .opacity(showButtons ? 1 : 0)
                    .offset(y: showButtons ? 0 : 40)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { showDistance = true }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.4).delay(0.3)) { showStars = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.6)) { showButtons = true }
        }
    }

    private func resultBackground(result: FlightResult) -> some View {
        Group {
            if result.passed {
                LinearGradient(
                    colors: [Color(red: 0.2, green: 0.5, blue: 0.8),
                             Color(red: 0.4, green: 0.7, blue: 0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else {
                LinearGradient(
                    colors: [Color(red: 0.4, green: 0.5, blue: 0.7),
                             Color(red: 0.3, green: 0.4, blue: 0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }

    private func resultTitle(result: FlightResult) -> String {
        if result.stars >= 3 { return "完美飞行!" }
        if result.stars >= 2 { return "非常出色!" }
        if result.passed { return "成功过关!" }
        return "再试一次!"
    }

    private func resultDistanceRow(result: FlightResult) -> some View {
        HStack {
            Text("飞行距离")
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text(String(format: "%.1f m", result.distance))
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 20)
    }

    private func resultTargetRow(result: FlightResult) -> some View {
        HStack {
            Text("目标距离")
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text(String(format: "%.1f m", result.targetDistance))
                .font(.system(.body, design: .rounded).weight(.medium))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 20)
    }

    private func resultCoinRow(coins: Int) -> some View {
        HStack {
            HStack(spacing: 4) {
                Image(systemName: "bitcoinsign.circle.fill")
                    .foregroundColor(.yellow)
                Text("金币奖励")
                    .font(.system(.subheadline, design: .rounded))
            }
            .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text("+\(coins)")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundColor(.yellow)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 20)
    }

    private var adRewardBanner: some View {
        HStack {
            Button(action: { gameVM.dismissAdReward() }) {
                Image(systemName: "xmark")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
                    .padding(8)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("观看广告获得双倍奖励")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                Text("金币翻倍 + 3点能量")
                    .font(.caption)
            }
            .foregroundColor(.white)

            Spacer()

            Button(action: { gameVM.claimAdReward() }) {
                Image(systemName: "play.rectangle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.orange)
                    )
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.15))
        )
        .padding(.horizontal, 20)
    }
}

struct ResultButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.medium))
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color)
            )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.2), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
