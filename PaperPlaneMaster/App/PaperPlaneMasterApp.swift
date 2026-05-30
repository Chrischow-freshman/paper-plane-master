import SwiftUI

@main
struct PaperPlaneMasterApp: App {
    @StateObject private var gameViewModel = GameViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(gameViewModel)
                .preferredColorScheme(nil)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var gameVM: GameViewModel

    var body: some View {
        ZStack {
            switch gameVM.currentRoute {
            case .mainMenu:
                MainMenuView()
                    .transition(.opacity)

            case .levelSelect:
                LevelSelectView()
                    .transition(.move(edge: .trailing))

            case .builder:
                BuilderView()
                    .transition(.move(edge: .trailing))

            case .launch:
                LaunchView()
                    .transition(.opacity)

            case .flight:
                LaunchView()
                    .transition(.opacity)

            case .result:
                ResultView()
                    .transition(.move(edge: .bottom))

            case .store:
                StoreView()
                    .transition(.move(edge: .trailing))

            case .settings:
                MainMenuView()

            case .partsCollection:
                PartsCollectionView()
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: gameVM.currentRoute)
    }
}
