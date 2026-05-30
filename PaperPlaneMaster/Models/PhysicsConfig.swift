import Foundation

enum PhysicsConfig {
    static let gravity: CGFloat = 9.8
    static let airDensity: CGFloat = 1.225

    static let worldScale: CGFloat = 50.0
    static let scaledGravity: CGFloat = gravity * worldScale

    static let minLiftVelocity: CGFloat = 30.0
    static let stallVelocity: CGFloat = 15.0
    static let stallLiftMultiplier: CGFloat = 0.15

    static let maxLaunchForce: CGFloat = 800.0
    static let minLaunchForce: CGFloat = 100.0
    static let maxLaunchAngle: CGFloat = 70.0
    static let minLaunchAngle: CGFloat = 5.0

    static let groundY: CGFloat = -300.0
    static let skyCeiling: CGFloat = 600.0

    static let windBaseStrength: CGFloat = 0.0
    static let windGustChance: CGFloat = 0.05
    static let windGustStrength: CGFloat = 30.0

    static let rotationSmoothing: CGFloat = 0.08
    static let maxTiltAngle: CGFloat = 60.0
    static let wobbleAmplitude: CGFloat = 1.5
    static let wobbleFrequency: CGFloat = 2.0

    static func scaledDistance(from meters: CGFloat) -> CGFloat {
        meters * worldScale
    }

    static func meters(from scaledDistance: CGFloat) -> CGFloat {
        scaledDistance / worldScale
    }

    static func computeTotalWeight(fuselageWeight: CGFloat, wingWeight: CGFloat, tailWeight: CGFloat) -> CGFloat {
        fuselageWeight + wingWeight + tailWeight
    }

    static func computeTotalLiftCoefficient(wingCl: CGFloat, tailStability: CGFloat) -> CGFloat {
        wingCl * (1.0 + tailStability * 0.3)
    }

    static func computeTotalDragCoefficient(fuselageCd: CGFloat, wingCd: CGFloat, tailCd: CGFloat) -> CGFloat {
        (fuselageCd + wingCd + tailCd) / 3.0
    }
}
