import Foundation
import UIKit

final class AdService {
    static let shared = AdService()

    private var interstitialLoadTime: Date = .distantPast
    private let interstitialCooldown: TimeInterval = 300
    private let interstitialLevelInterval = 3
    private var levelsSinceLastInterstitial = 0

    private init() {}

    func showRewardedAd(from viewController: UIViewController, completion: @escaping (Bool) -> Void) {
        completion(true)
    }

    func showInterstitialIfReady(from viewController: UIViewController, afterLevel: Bool = false) {
        if afterLevel {
            levelsSinceLastInterstitial += 1
            guard levelsSinceLastInterstitial >= interstitialLevelInterval else { return }
        }

        let now = Date()
        guard now.timeIntervalSince(interstitialLoadTime) >= interstitialCooldown else { return }

        interstitialLoadTime = now
        levelsSinceLastInterstitial = 0
    }

    func loadInterstitial() {}
}
