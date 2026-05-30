import UIKit

enum HapticService {

    private static let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private static let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private static let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private static let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private static let softGenerator = UIImpactFeedbackGenerator(style: .soft)
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    private static let selectionGenerator = UISelectionFeedbackGenerator()

    static func prepareAll() {
        lightGenerator.prepare()
        mediumGenerator.prepare()
        heavyGenerator.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
    }

    static func light() {
        lightGenerator.impactOccurred()
    }

    static func medium() {
        mediumGenerator.impactOccurred()
    }

    static func heavy() {
        heavyGenerator.impactOccurred()
    }

    static func rigid() {
        rigidGenerator.impactOccurred()
    }

    static func soft() {
        softGenerator.impactOccurred()
    }

    static func selection() {
        selectionGenerator.selectionChanged()
    }

    static func success() {
        notificationGenerator.notificationOccurred(.success)
    }

    static func warning() {
        notificationGenerator.notificationOccurred(.warning)
    }

    static func error() {
        notificationGenerator.notificationOccurred(.error)
    }

    static func buttonTap() {
        lightGenerator.impactOccurred(intensity: 0.5)
    }

    static func partAttach() {
        lightGenerator.impactOccurred(intensity: 0.3)
    }

    static func launchCharge(progress: CGFloat) {
        mediumGenerator.impactOccurred(intensity: min(1.0, max(0.1, progress)))
    }

    static func planeLaunch() {
        heavyGenerator.impactOccurred(intensity: 1.0)
    }

    static func levelComplete() {
        success()
    }

    static func levelFail() {
        notificationGenerator.notificationOccurred(.warning)
    }

    static func coinEarned() {
        selectionGenerator.selectionChanged()
    }
}
