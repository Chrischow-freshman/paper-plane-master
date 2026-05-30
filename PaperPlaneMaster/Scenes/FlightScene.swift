import SpriteKit
import SwiftUI

protocol FlightSceneDelegate: AnyObject {
    func flightSceneDidLand(distance: CGFloat)
    func flightSceneDidUpdate(distance: CGFloat, altitude: CGFloat, phase: FlightPhase)
}

final class FlightScene: SKScene {

    weak var flightDelegate: FlightSceneDelegate?

    private var planeNode: SKSpriteNode!
    private var groundNode: SKSpriteNode!
    private var distanceLabel: SKLabelNode!
    private var altitudeLabel: SKLabelNode!

    private var backgroundNodes: [SKSpriteNode] = []
    private var cloudNodes: [SKSpriteNode] = []

    private var trailEmitter: SKEmitterNode?
    private var windLines: [SKShapeNode] = []

    private let physicsSystem = PhysicsSystem()
    private var physicsState: PhysicsState!
    private var lastUpdateTime: TimeInterval = 0

    var launchAngle: CGFloat = 35
    var launchForce: CGFloat = 400
    var fuselageWeight: CGFloat = 1.0
    var wingLiftCoefficient: CGFloat = 1.2
    var wingDragCoefficient: CGFloat = 0.8
    var fuselageDragCoefficient: CGFloat = 0.6
    var tailDragCoefficient: CGFloat = 0.4
    var tailStability: CGFloat = 0.5

    private var isLaunched = false
    private var currentPhase: FlightPhase = .launching
    private var cloudSpawnTimer: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.53, green: 0.81, blue: 0.98, alpha: 1.0)
        physicsWorld.gravity = .zero

        setupGround()
        setupBackgroundLayers()
        setupPlane()
        setupHUD()
        setupTrailEmitter()
        physicsSystem.resetWind()
    }

    private func setupGround() {
        groundNode = SKSpriteNode(color: SKColor(red: 0.35, green: 0.75, blue: 0.35, alpha: 1.0),
                                   size: CGSize(width: size.width * 3, height: 120))
        groundNode.position = CGPoint(x: 0, y: PhysicsConfig.groundY - 60)
        groundNode.zPosition = -1
        addChild(groundNode)

        let groundLine = SKShapeNode(rect: CGRect(x: -size.width * 1.5, y: PhysicsConfig.groundY - 2,
                                                    width: size.width * 3, height: 4))
        groundLine.fillColor = SKColor(red: 0.25, green: 0.55, blue: 0.25, alpha: 1.0)
        groundLine.strokeColor = .clear
        groundLine.zPosition = 0
        addChild(groundLine)
    }

    private func setupBackgroundLayers() {
        for i in 0..<3 {
            let bgNode = SKSpriteNode(color: .clear, size: CGSize(width: size.width * 2, height: size.height))
            bgNode.position = CGPoint(x: 0, y: 0)
            bgNode.zPosition = -10 + CGFloat(i)

            for _ in 0..<6 {
                let cloud = createCloud()
                cloud.position = CGPoint(x: CGFloat.random(in: -size.width...size.width),
                                          y: CGFloat.random(in: 50...size.height * 0.7))
                bgNode.addChild(cloud)
            }

            backgroundNodes.append(bgNode)
            addChild(bgNode)
        }
    }

    private func createCloud() -> SKNode {
        let cloud = SKNode()
        let baseRadius: CGFloat = CGFloat.random(in: 20...50)

        for i in 0..<Int.random(in: 3...6) {
            let circle = SKShapeNode(circleOfRadius: baseRadius * CGFloat.random(in: 0.5...1.0))
            circle.fillColor = SKColor.white.withAlphaComponent(CGFloat.random(in: 0.5...0.85))
            circle.strokeColor = .clear
            circle.position = CGPoint(x: CGFloat.random(in: -baseRadius...baseRadius),
                                       y: CGFloat.random(in: -baseRadius * 0.3...baseRadius * 0.3))
            circle.zPosition = CGFloat(i)
            cloud.addChild(circle)
        }

        return cloud
    }

    private func setupPlane() {
        planeNode = SKSpriteNode(color: .white, size: CGSize(width: 50, height: 20))
        planeNode.position = CGPoint(x: -size.width * 0.3, y: size.height * 0.25)
        planeNode.zPosition = 10

        let planePath = CGMutablePath()
        planePath.move(to: CGPoint(x: 25, y: 0))
        planePath.addLine(to: CGPoint(x: -15, y: 10))
        planePath.addLine(to: CGPoint(x: -20, y: 0))
        planePath.addLine(to: CGPoint(x: -15, y: -10))
        planePath.closeSubpath()

        let planeShape = SKShapeNode(path: planePath)
        planeShape.fillColor = SKColor(red: 0.95, green: 0.95, blue: 0.9, alpha: 1.0)
        planeShape.strokeColor = SKColor(red: 0.7, green: 0.7, blue: 0.65, alpha: 1.0)
        planeShape.lineWidth = 1.5
        planeNode.addChild(planeShape)

        let foldLine = SKShapeNode()
        let foldPath = CGMutablePath()
        foldPath.move(to: CGPoint(x: 0, y: -10))
        foldPath.addLine(to: CGPoint(x: 0, y: 10))
        foldLine.path = foldPath
        foldLine.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.75, alpha: 0.5)
        foldLine.lineWidth = 1.0
        planeNode.addChild(foldLine)

        addChild(planeNode)

        let floatUp = SKAction.moveBy(x: 0, y: 8, duration: 1.5)
        floatUp.timingMode = .easeInEaseOut
        let floatDown = SKAction.moveBy(x: 0, y: -8, duration: 1.5)
        floatDown.timingMode = .easeInEaseOut
        planeNode.run(SKAction.repeatForever(SKAction.sequence([floatUp, floatDown])))
    }

    private func setupHUD() {
        distanceLabel = SKLabelNode(text: "0.0 m")
        distanceLabel.fontName = "HelveticaNeue-Bold"
        distanceLabel.fontSize = 28
        distanceLabel.fontColor = SKColor.white
        distanceLabel.position = CGPoint(x: 0, y: size.height * 0.4)
        distanceLabel.zPosition = 100
        distanceLabel.alpha = 0
        addChild(distanceLabel)

        altitudeLabel = SKLabelNode(text: "")
        altitudeLabel.fontName = "HelveticaNeue-Light"
        altitudeLabel.fontSize = 18
        altitudeLabel.fontColor = SKColor.white.withAlphaComponent(0.8)
        altitudeLabel.position = CGPoint(x: size.width * 0.3, y: size.height * 0.35)
        altitudeLabel.zPosition = 100
        altitudeLabel.alpha = 0
        addChild(altitudeLabel)
    }

    private func setupTrailEmitter() {
        guard let trail = SKEmitterNode(fileNamed: "PlaneTrail") else {
            let trail = SKEmitterNode()
            trail.particleBirthRate = 60
            trail.particleLifetime = 0.6
            trail.particleAlpha = 0.5
            trail.particleAlphaSpeed = -1.0
            trail.particleScale = 0.3
            trail.particleScaleSpeed = -0.2
            trail.particleColor = .white
            trail.particleColorBlendFactor = 0.3
            trail.particleBlendMode = .alpha
            trail.emissionAngle = 0
            trail.emissionAngleRange = .pi * 0.1
            trail.particleSpeed = 20
            trail.particleSpeedRange = 10
            trail.targetNode = self
            trail.position = .zero
            trail.zPosition = 5
            trail.particleAlpha = 0
            trailEmitter = trail
            planeNode.addChild(trail)
            return
        }
        trailEmitter = trail
        planeNode.addChild(trail)
    }

    func launch(angle: CGFloat, force: CGFloat) {
        guard !isLaunched else { return }

        isLaunched = true
        launchAngle = angle
        launchForce = force

        let startPos = planeNode.position
        physicsState = physicsSystem.createInitialState(
            launchAngle: angle,
            launchForce: force,
            startPosition: startPos
        )

        planeNode.removeAllActions()

        distanceLabel.run(SKAction.fadeIn(withDuration: 0.3))
        altitudeLabel.run(SKAction.fadeIn(withDuration: 0.3))

        if let trail = trailEmitter {
            trail.particleAlpha = 0.6
            trail.particleBirthRate = 80
            trail.particleColor = .white
        }

        let scaleUp = SKAction.scale(to: 1.15, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.15)
        planeNode.run(SKAction.sequence([scaleUp, scaleDown]))
    }

    func reset() {
        isLaunched = false
        planeNode.position = CGPoint(x: -size.width * 0.3, y: size.height * 0.25)
        planeNode.zRotation = 0
        physicsState = nil
        currentPhase = .launching

        distanceLabel.alpha = 0
        altitudeLabel.alpha = 0

        if let trail = trailEmitter {
            trail.particleAlpha = 0
            trail.particleBirthRate = 0
        }

        physicsSystem.resetWind()
        windLines.forEach { $0.removeFromParent() }
        windLines.removeAll()

        let floatUp = SKAction.moveBy(x: 0, y: 8, duration: 1.5)
        floatUp.timingMode = .easeInEaseOut
        let floatDown = SKAction.moveBy(x: 0, y: -8, duration: 1.5)
        floatDown.timingMode = .easeInEaseOut
        planeNode.run(SKAction.repeatForever(SKAction.sequence([floatUp, floatDown])))
    }

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }

        let deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        guard isLaunched, var state = physicsState, !state.hasLanded else { return }

        physicsSystem.updateWind(deltaTime: deltaTime)

        physicsSystem.computeForces(
            state: &state,
            weight: PhysicsConfig.computeTotalWeight(
                fuselageWeight: fuselageWeight,
                wingWeight: 0.5,
                tailWeight: 0.2
            ),
            liftCoefficient: PhysicsConfig.computeTotalLiftCoefficient(
                wingCl: wingLiftCoefficient,
                tailStability: tailStability
            ),
            dragCoefficient: PhysicsConfig.computeTotalDragCoefficient(
                fuselageCd: fuselageDragCoefficient,
                wingCd: wingDragCoefficient,
                tailCd: tailDragCoefficient
            ),
            stability: tailStability,
            deltaTime: deltaTime
        )

        physicsSystem.integrate(state: &state, deltaTime: deltaTime)
        physicsState = state

        planeNode.position = state.position
        planeNode.zRotation = state.rotation

        updateCamera(on: state)

        let meters = PhysicsConfig.meters(from: state.distanceFlown)
        distanceLabel.text = String(format: "%.1f m", meters)
        altitudeLabel.text = String(format: "%.1f m", PhysicsConfig.meters(from: state.altitude))

        if state.phase != currentPhase {
            currentPhase = state.phase
            updateTrailForPhase(state.phase)
        }

        updateClouds(deltaTime: deltaTime)
        updateWindVisuals(state: state)

        flightDelegate?.flightSceneDidUpdate(
            distance: meters,
            altitude: PhysicsConfig.meters(from: state.altitude),
            phase: state.phase
        )

        if state.hasLanded {
            onLanding(distance: meters)
        }
    }

    private func updateCamera(on state: PhysicsState) {
        let targetX = -state.position.x * 0.3
        camera?.position.x += (targetX - (camera?.position.x ?? 0)) * 0.1
        camera?.position.y += (-state.position.y * 0.1 - (camera?.position.y ?? 0)) * 0.1
    }

    private func updateTrailForPhase(_ phase: FlightPhase) {
        guard let trail = trailEmitter else { return }
        switch phase {
        case .climbing:
            trail.particleColor = SKColor(red: 1.0, green: 0.9, blue: 0.8, alpha: 1.0)
            trail.particleBirthRate = 80
        case .transitioning:
            trail.particleColor = SKColor(red: 0.9, green: 0.95, blue: 1.0, alpha: 1.0)
            trail.particleBirthRate = 60
        case .gliding:
            trail.particleColor = SKColor.white
            trail.particleBirthRate = 40
        case .stalled:
            trail.particleColor = SKColor(red: 1.0, green: 0.5, blue: 0.3, alpha: 1.0)
            trail.particleBirthRate = 20
        default:
            break
        }
    }

    private func updateClouds(deltaTime: TimeInterval) {
        cloudSpawnTimer += deltaTime
        for (index, bgNode) in backgroundNodes.enumerated() {
            let parallaxSpeed = CGFloat(index + 1) * 15.0
            bgNode.position.x -= parallaxSpeed * CGFloat(deltaTime)
            if bgNode.position.x < -size.width {
                bgNode.position.x += size.width
            }
        }

        if cloudSpawnTimer > 3.0 && isLaunched {
            cloudSpawnTimer = 0
            let cloud = createCloud()
            cloud.position = CGPoint(x: size.width * 0.6, y: CGFloat.random(in: 50...size.height * 0.6))
            cloud.zPosition = -5
            addChild(cloud)

            let moveAction = SKAction.moveBy(x: -size.width * 1.5, y: 0, duration: 20)
            let removeAction = SKAction.removeFromParent()
            cloud.run(SKAction.sequence([moveAction, removeAction]))
        }
    }

    private func updateWindVisuals(state: PhysicsState) {
        if abs(physicsSystem.wind.dx) > 10 && windLines.isEmpty {
            for _ in 0..<3 {
                let line = SKShapeNode()
                let path = CGMutablePath()
                let startY = CGFloat.random(in: 0...size.height)
                path.move(to: CGPoint(x: size.width * 0.5, y: startY))
                path.addLine(to: CGPoint(x: size.width * 0.5 + physicsSystem.wind.dx * 2, y: startY + CGFloat.random(in: -10...10)))
                line.path = path
                line.strokeColor = SKColor.white.withAlphaComponent(0.3)
                line.lineWidth = 1.5
                line.zPosition = 3
                addChild(line)
                windLines.append(line)

                let fadeOut = SKAction.fadeOut(withDuration: 1.5)
                let remove = SKAction.removeFromParent()
                line.run(SKAction.sequence([fadeOut, remove]))
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.windLines.removeAll()
            }
        }
    }

    private func onLanding(distance: CGFloat) {
        isLaunched = false

        if let trail = trailEmitter {
            trail.particleBirthRate = 0
            let fadeOut = SKAction.fadeOut(withDuration: 0.5)
            trail.run(fadeOut)
        }

        let landY = PhysicsConfig.groundY
        let bounceUp = SKAction.moveBy(x: 0, y: 15, duration: 0.1)
        bounceUp.timingMode = .easeOut
        let settleDown = SKAction.moveBy(x: 0, y: -10, duration: 0.15)
        settleDown.timingMode = .easeIn
        let landSequence = SKAction.sequence([bounceUp, settleDown])
        planeNode.run(landSequence)

        flightDelegate?.flightSceneDidLand(distance: distance)
    }

    func getCurrentDistance() -> CGFloat {
        guard let state = physicsState else { return 0 }
        return PhysicsConfig.meters(from: state.distanceFlown)
    }
}
