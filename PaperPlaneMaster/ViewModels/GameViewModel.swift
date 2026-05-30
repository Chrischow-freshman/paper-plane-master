import Foundation
import Combine
import GameKit

final class GameViewModel: ObservableObject {
    @Published var playerData: PlayerData
    @Published var currentRoute: AppRoute = .mainMenu
    @Published var selectedLevel: Level?
    @Published var flightResult: FlightResult?
    @Published var flightDistance: CGFloat = 0
    @Published var flightAltitude: CGFloat = 0
    @Published var flightPhase: FlightPhase = .launching
    @Published var isFlying: Bool = false
    @Published var isLaunching: Bool = false
    @Published var launchAngle: CGFloat = 35
    @Published var launchForce: CGFloat = 400
    @Published var showAdRewardPrompt: Bool = false

    var currentConfig: PaperPlaneConfig {
        playerData.selectedConfig
    }

    private let gameDataService: GameDataService
    private var cancellables = Set<AnyCancellable>()

    init(gameDataService: GameDataService = GameDataService()) {
        self.gameDataService = gameDataService
        self.playerData = gameDataService.loadPlayerData()
    }

    func navigate(to route: AppRoute) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            currentRoute = route
        }
    }

    func selectLevel(_ level: Level) {
        selectedLevel = level
        navigate(to: .builder)
    }

    func setLaunchParameters(angle: CGFloat, force: CGFloat) {
        launchAngle = angle
        launchForce = force
    }

    func startFlight() {
        guard playerData.consumeEnergy() else { return }
        isFlying = true
        isLaunching = true
        flightDistance = 0
        flightAltitude = 0
    }

    func updateFlight(distance: CGFloat, altitude: CGFloat, phase: FlightPhase) {
        flightDistance = distance
        flightAltitude = altitude
        flightPhase = phase
        if phase != .launching {
            isLaunching = false
        }
    }

    func completeFlight(distance: CGFloat) {
        isFlying = false
        isLaunching = false

        guard let level = selectedLevel else { return }

        let stars = level.starCount(for: distance)
        let coinReward = playerData.completeLevel(level, distance: distance)

        let passed = stars >= 1
        flightResult = FlightResult(
            distance: distance,
            targetDistance: level.targetDistance,
            stars: stars,
            coinReward: coinReward,
            passed: passed
        )

        if passed {
            showAdRewardPrompt = true
        }

        saveData()

        if let nextLevel = Level.level(with: level.id + 1), passed {
            playerData.currentLevel = max(playerData.currentLevel, nextLevel.id)
        }
    }

    func claimAdReward() {
        var data = playerData
        data.coins += (flightResult?.coinReward ?? 0)
        data.energy = min(data.maxEnergy, data.energy + 3)
        playerData = data
        showAdRewardPrompt = false
        saveData()
    }

    func dismissAdReward() {
        showAdRewardPrompt = false
    }

    func retryLevel() {
        flightResult = nil
        flightDistance = 0
        flightAltitude = 0
        navigate(to: .launch)
    }

    func nextLevel() {
        guard let level = selectedLevel,
              let next = Level.level(with: level.id + 1) else {
            navigate(to: .levelSelect)
            return
        }
        selectedLevel = next
        flightResult = nil
        flightDistance = 0
        navigate(to: .builder)
    }

    func saveData() {
        gameDataService.savePlayerData(playerData)
    }

    func authenticateGameCenter() {
        GKLocalPlayer.local.authenticateHandler = { _, _ in }
    }

    func submitScore(_ distance: CGFloat) {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        GKLeaderboard.submitScore(
            Int(distance * 100),
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: ["paper_plane_distance"]
        ) { error in
            if let error = error {
                print("GameCenter submit failed: \(error.localizedDescription)")
            }
        }
    }
}

enum AppRoute: Equatable {
    case mainMenu
    case levelSelect
    case builder
    case launch
    case flight
    case result
    case store
    case settings
    case partsCollection
}

struct FlightResult: Equatable {
    let distance: CGFloat
    let targetDistance: CGFloat
    let stars: Int
    let coinReward: Int
    let passed: Bool
}
