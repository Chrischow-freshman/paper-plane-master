import SpriteKit

enum ParticleEffects {

    static func createSuccessExplosion(at position: CGPoint, in scene: SKScene) {
        let colors: [SKColor] = [.yellow, .orange, .red, .white, .green, .blue]

        for _ in 0..<30 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...6))
            particle.fillColor = colors.randomElement()!
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 50
            scene.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 50...200)
            let dx = cos(angle) * speed
            let dy = sin(angle) * speed

            let move = SKAction.move(by: CGVector(dx: dx, dy: dy), duration: TimeInterval(CGFloat.random(in: 1.0...2.0)))
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 1.5)
            let scale = SKAction.scale(to: 0, duration: 1.5)
            let group = SKAction.group([move, fade, scale])
            let remove = SKAction.removeFromParent()
            particle.run(SKAction.sequence([group, remove]))
        }

        for _ in 0..<5 {
            let star = SKLabelNode(text: "⭐")
            star.fontSize = 24
            star.position = position
            star.zPosition = 51
            scene.addChild(star)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 80...150)
            let move = SKAction.move(
                by: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                duration: 1.5
            )
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 1.0)
            let remove = SKAction.removeFromParent()
            star.run(SKAction.sequence([SKAction.group([move, fade]), remove]))
        }
    }

    static func createCoinCollectEffect(at position: CGPoint, in scene: SKScene, completion: @escaping () -> Void) {
        for i in 0..<5 {
            let delay = Double(i) * 0.1

            let coin = SKLabelNode(text: "🪙")
            coin.fontSize = 20
            coin.position = CGPoint(x: position.x + CGFloat.random(in: -30...30),
                                     y: position.y + CGFloat.random(in: -10...10))
            coin.zPosition = 50
            coin.alpha = 0
            scene.addChild(coin)

            let appear = SKAction.fadeIn(withDuration: 0.1)
            let moveUp = SKAction.moveBy(x: CGFloat.random(in: -20...20), y: 60, duration: 0.8)
            moveUp.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.3)
            let remove = SKAction.removeFromParent()
            let sequence = SKAction.sequence([appear, SKAction.group([moveUp, fade]), remove])

            coin.run(SKAction.sequence([SKAction.wait(forDuration: delay), sequence]))
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: completion)
    }

    static func createWindLine(at position: CGPoint, direction: CGVector, in scene: SKScene) {
        let path = CGMutablePath()
        let length: CGFloat = direction.magnitude * 3
        path.move(to: position)
        path.addLine(to: CGPoint(x: position.x + direction.dx * 3, y: position.y + direction.dy * 3))

        let line = SKShapeNode(path: path)
        line.strokeColor = SKColor.white.withAlphaComponent(0.3)
        line.lineWidth = 1.5
        line.zPosition = 5
        scene.addChild(line)

        let fade = SKAction.fadeOut(withDuration: 1.0)
        let remove = SKAction.removeFromParent()
        line.run(SKAction.sequence([fade, remove]))
    }

    static func createDustPuff(at position: CGPoint, in scene: SKScene) {
        for _ in 0..<8 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            particle.fillColor = SKColor.brown.withAlphaComponent(0.5)
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 15
            scene.addChild(particle)

            let dx = CGFloat.random(in: -30...30)
            let dy = CGFloat.random(in: 10...40)
            let move = SKAction.move(by: CGVector(dx: dx, dy: dy), duration: 0.8)
            let fade = SKAction.fadeOut(withDuration: 0.6)
            let remove = SKAction.removeFromParent()
            particle.run(SKAction.sequence([SKAction.group([move, fade]), remove]))
        }
    }
}
