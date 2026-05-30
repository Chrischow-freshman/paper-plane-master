import SwiftUI
import SpriteKit

struct LaunchView: View {
    @EnvironmentObject var gameVM: GameViewModel
    @State private var launchAngle: CGFloat = 35
    @State private var launchForce: CGFloat = 400
    @State private var isDraggingAngle = false
    @State private var isDraggingForce = false
    @State private var isCharging = false
    @State private var planeReady = false

    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            if gameVM.isFlying {
                FlightGameView(gameVM: gameVM)
                    .ignoresSafeArea()
                    .transition(.opacity)
            } else {
                preLaunchContent
            }
        }
        .animation(.easeInOut(duration: 0.4), value: gameVM.isFlying)
    }

    private var preLaunchContent: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.53, green: 0.81, blue: 0.98),
                         Color(red: 0.85, green: 0.93, blue: 1.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 16) {
                    Image(systemName: "airplane")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(-Double(launchAngle)))
                        .scaleEffect(isCharging ? 1.0 - launchForce / 3000 : 1.0)
                        .animation(.spring(response: 0.3), value: launchAngle)
                        .animation(.easeInOut(duration: 0.1), value: isCharging)
                }
                .padding(.bottom, 20)

                VStack(spacing: 4) {
                    Text("\(Int(launchAngle))°")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundColor(.white)

                    Text("发射角度")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.bottom, 12)

                angleSlider
                    .padding(.horizontal, 40)
                    .padding(.bottom, 24)

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)

                    Circle()
                        .trim(from: 0, to: forceProgress)
                        .stroke(
                            forceGradient,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 4) {
                        Text("\(Int(launchForce))")
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .foregroundColor(.white)
                        Text("力度")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .frame(width: 120, height: 120)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let dx = value.location.x - 60
                            let dy = value.location.y - 60
                            let distance = sqrt(dx * dx + dy * dy)
                            let normalized = min(max(distance / 60, 0), 1)
                            let newForce = PhysicsConfig.minLaunchForce + normalized * (PhysicsConfig.maxLaunchForce - PhysicsConfig.minLaunchForce)
                            launchForce = newForce
                            isCharging = normalized > 0.1
                            if normalized > 0.1 { haptic.impactOccurred(intensity: normalized) }

                        }
                        .onEnded { _ in
                            isCharging = false
                            haptic.prepare()
                        }
                )
                .padding(.bottom, 40)

                Button(action: launch) {
                    HStack(spacing: 8) {
                        Image(systemName: "paperplane.fill")
                            .rotationEffect(.degrees(45))
                        Text("发射!")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(Color.blue)
                    )
                    .shadow(color: .blue.opacity(0.4), radius: 10, y: 4)
                }
                .scaleEffect(planeReady ? 1.0 : 0.9)
                .animation(.spring(response: 0.5, dampingFraction: 0.5).repeatForever(autoreverses: true), value: planeReady)

                Spacer()

                HStack {
                    Button(action: { gameVM.navigate(to: .builder) }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("重新组装")
                        }
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "bolt.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                        Text("\(gameVM.playerData.energy)")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            planeReady = true
            haptic.prepare()
        }
    }

    private var angleSlider: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.6))
                        .frame(width: 4, height: 20)
                        .position(x: angleKnobPosition(in: geometry.size.width))
                }
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let ratio = max(0, min(1, value.location.x / geometry.size.width))
                            launchAngle = PhysicsConfig.minLaunchAngle + ratio * (PhysicsConfig.maxLaunchAngle - PhysicsConfig.minLaunchAngle)
                        }
                )
            }
            .frame(height: 24)

            HStack {
                Text("低")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
                Spacer()
                Text("高")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.horizontal, 4)
        }
    }

    private func angleKnobPosition(in width: CGFloat) -> CGFloat {
        let ratio = (launchAngle - PhysicsConfig.minLaunchAngle) / (PhysicsConfig.maxLaunchAngle - PhysicsConfig.minLaunchAngle)
        return width * ratio
    }

    private var forceProgress: CGFloat {
        let range = PhysicsConfig.maxLaunchForce - PhysicsConfig.minLaunchForce
        return (launchForce - PhysicsConfig.minLaunchForce) / range
    }

    private var forceGradient: AngularGradient {
        AngularGradient(
            colors: [.green, .yellow, .orange, .red],
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(270)
        )
    }

    private func launch() {
        guard gameVM.playerData.energy > 0 else { return }

        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()

        gameVM.setLaunchParameters(angle: launchAngle, force: launchForce)
        gameVM.startFlight()
    }
}

struct FlightGameView: UIViewRepresentable {
    let gameVM: GameViewModel

    func makeUIView(context: Context) -> SKView {
        let skView = SKView()
        skView.preferredFramesPerSecond = 60
        skView.ignoresSiblingOrder = true
        skView.allowsTransparency = true

        let scene = FlightScene(size: UIScreen.main.bounds.size)
        scene.scaleMode = .resizeFill
        scene.flightDelegate = context.coordinator

        let config = gameVM.currentConfig
        scene.fuselageWeight = config.totalWeight
        scene.wingLiftCoefficient = config.totalLiftCoefficient
        scene.wingDragCoefficient = config.wing.dragCoefficient
        scene.fuselageDragCoefficient = config.fuselage.dragCoefficient
        scene.tailDragCoefficient = config.tail.dragCoefficient
        scene.tailStability = config.totalStability

        skView.presentScene(scene)
        context.coordinator.scene = scene

        return skView
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        if gameVM.isFlying, let scene = context.coordinator.scene {
            scene.launch(angle: gameVM.launchAngle, force: gameVM.launchForce)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(gameVM: gameVM)
    }

    class Coordinator: NSObject, FlightSceneDelegate {
        var scene: FlightScene?
        let gameVM: GameViewModel

        init(gameVM: GameViewModel) {
            self.gameVM = gameVM
        }

        func flightSceneDidUpdate(distance: CGFloat, altitude: CGFloat, phase: FlightPhase) {
            gameVM.updateFlight(distance: distance, altitude: altitude, phase: phase)
        }

        func flightSceneDidLand(distance: CGFloat) {
            DispatchQueue.main.async {
                self.gameVM.completeFlight(distance: distance)
                self.gameVM.submitScore(distance)
            }
        }
    }
}
