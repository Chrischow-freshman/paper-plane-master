import Foundation

final class GameDataService {
    private let defaults = UserDefaults.standard
    private let playerDataKey = "player_data_v1"

    func loadPlayerData() -> PlayerData {
        guard let data = defaults.data(forKey: playerDataKey) else {
            return PlayerData()
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(PlayerData.self, from: data)
        } catch {
            print("Failed to decode player data: \(error)")
            return PlayerData()
        }
    }

    func savePlayerData(_ data: PlayerData) {
        do {
            let encoder = JSONEncoder()
            let encoded = try encoder.encode(data)
            defaults.set(encoded, forKey: playerDataKey)
        } catch {
            print("Failed to encode player data: \(error)")
        }
    }

    func resetPlayerData() {
        defaults.removeObject(forKey: playerDataKey)
    }

    func hasExistingSave() -> Bool {
        defaults.data(forKey: playerDataKey) != nil
    }
}
