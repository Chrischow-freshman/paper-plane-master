import Foundation
import CoreGraphics

enum FlightPhase {
    case launching
    case climbing
    case transitioning
    case gliding
    case stalled
    case landed
}

struct PhysicsState {
    var position: CGPoint
    var velocity: CGVector
    var acceleration: CGVector
    var rotation: CGFloat
    var angularVelocity: CGFloat
    var elapsedTime: TimeInterval
    var distanceFlown: CGFloat
    var phase: FlightPhase
    var altitude: CGFloat
    var hasLanded: Bool

    var speed: CGFloat {
        velocity.magnitude
    }

    var pitchAngle: CGFloat {
        atan2(velocity.dy, velocity.dx)
    }
}

final class PhysicsSystem {
    var wind: CGVector = .zero
    var windTimer: TimeInterval = 0

    private let config = PhysicsConfig.self

    func resetWind() {
        wind = .zero
        windTimer = 0
    }

    func updateWind(deltaTime: TimeInterval) {
        windTimer += deltaTime
        let dampingFactor: CGFloat = 0.95
        wind = wind * dampingFactor

        if CGFloat.random(in: 0...1) < config.windGustChance {
            let gust = CGFloat.random(in: -config.windGustStrength...config.windGustStrength)
            wind.dx += gust
        }

        wind.dx = max(-config.windGustStrength * 2, min(config.windGustStrength * 2, wind.dx))
    }

    func computeForces(state: inout PhysicsState,
                       weight: CGFloat,
                       liftCoefficient: CGFloat,
                       dragCoefficient: CGFloat,
                       stability: CGFloat,
                       deltaTime: TimeInterval) {

        let speed = state.speed

        let gravityForce = CGVector(dx: 0, dy: -config.scaledGravity * weight)

        var liftForce: CGVector = .zero
        if speed > config.stallVelocity {
            let velocityDirection = state.velocity.normalized
            let liftDirection: CGVector
            if velocityDirection.dx >= 0 {
                liftDirection = CGVector(dx: -velocityDirection.dy, dy: velocityDirection.dx)
            } else {
                liftDirection = CGVector(dx: velocityDirection.dy, dy: -velocityDirection.dx)
            }

            let liftMagnitude = 0.5 * config.airDensity * speed * speed * liftCoefficient * 0.01
            liftForce = liftDirection * liftMagnitude

            if speed < config.minLiftVelocity {
                let reductionFactor = (speed - config.stallVelocity) / (config.minLiftVelocity - config.stallVelocity)
                liftForce = liftForce * max(config.stallLiftMultiplier, reductionFactor)
            }
        }

        let dragDirection = state.velocity.normalized * (-1)
        let dragMagnitude = 0.5 * config.airDensity * speed * speed * dragCoefficient * 0.01
        let dragForce = dragDirection * dragMagnitude

        let windForce = wind * (speed * 0.05)

        let totalForce = gravityForce + liftForce + dragForce + windForce
        state.acceleration = totalForce / weight
    }

    func integrate(state: inout PhysicsState, deltaTime: TimeInterval) {
        let dt = CGFloat(min(deltaTime, 0.05))

        state.velocity += state.acceleration * dt
        state.position.x += state.velocity.dx * dt
        state.position.y += state.velocity.dy * dt

        let previousPhase = state.phase
        updateFlightPhase(state: &state)

        updateRotation(state: &state, deltaTime: dt)
        updateWobble(state: &state, deltaTime: dt)

        let dx = state.velocity.dx * dt
        let dy = state.velocity.dy * dt
        let stepDistance = sqrt(dx * dx + dy * dy) * 0.8
        state.distanceFlown += stepDistance
        state.elapsedTime += TimeInterval(dt)
        state.altitude = state.position.y

        checkLanding(state: &state)

        if previousPhase != state.phase {
            onPhaseChanged(from: previousPhase, to: state.phase, state: state)
        }
    }

    private func updateFlightPhase(state: inout PhysicsState) {
        if state.hasLanded {
            state.phase = .landed
            return
        }

        let speed = state.speed

        if speed <= config.stallVelocity {
            state.phase = .stalled
        } else if state.elapsedTime < 1.5 {
            state.phase = .climbing
        } else if state.elapsedTime < 3.0 {
            state.phase = .transitioning
        } else {
            state.phase = .gliding
        }
    }

    private func updateRotation(state: inout PhysicsState, deltaTime: CGFloat) {
        let targetRotation = atan2(state.velocity.dy, state.velocity.dx)
        let delta = targetRotation - state.rotation

        var shortestDelta = delta
        while shortestDelta > .pi { shortestDelta -= 2 * .pi }
        while shortestDelta < -.pi { shortestDelta += 2 * .pi }

        state.angularVelocity = shortestDelta * config.rotationSmoothing * 15.0
        state.rotation += state.angularVelocity * deltaTime

        state.rotation = max(-config.maxTiltAngle * .pi / 180,
                             min(config.maxTiltAngle * .pi / 180, state.rotation))
    }

    private func updateWobble(state: inout PhysicsState, deltaTime: CGFloat) {
        if state.phase == .gliding || state.phase == .transitioning {
            let wobbleAngle = sin(CGFloat(state.elapsedTime) * config.wobbleFrequency) * config.wobbleAmplitude * .pi / 180
            state.rotation += wobbleAngle * deltaTime
        }
    }

    private func checkLanding(state: inout PhysicsState) {
        if state.position.y <= config.groundY && state.velocity.dy < 0 {
            state.position.y = config.groundY
            state.velocity = .zero
            state.acceleration = .zero
            state.angularVelocity = 0
            state.hasLanded = true
            state.phase = .landed
        }
    }

    private func onPhaseChanged(from: FlightPhase, to: FlightPhase, state: PhysicsState) {}

    func createInitialState(launchAngle: CGFloat, launchForce: CGFloat, startPosition: CGPoint) -> PhysicsState {
        let radians = launchAngle * .pi / 180
        let dx = cos(radians) * launchForce * config.worldScale
        let dy = sin(radians) * launchForce * config.worldScale

        return PhysicsState(
            position: startPosition,
            velocity: CGVector(dx: dx, dy: dy),
            acceleration: .zero,
            rotation: radians,
            angularVelocity: 0,
            elapsedTime: 0,
            distanceFlown: 0,
            phase: .launching,
            altitude: startPosition.y,
            hasLanded: false
        )
    }
}
