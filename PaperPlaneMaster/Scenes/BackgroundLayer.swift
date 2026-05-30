import SpriteKit

enum BackgroundLayer {
    static func createThemeBackground(theme: String, size: CGSize) -> [SKNode] {
        switch theme {
        case "park":
            return createParkBackground(size: size)
        case "beach":
            return createBeachBackground(size: size)
        case "valley":
            return createValleyBackground(size: size)
        case "snow":
            return createSnowBackground(size: size)
        case "cloud":
            return createCloudBackground(size: size)
        default:
            return createParkBackground(size: size)
        }
    }

    private static func createParkBackground(size: CGSize) -> [SKNode] {
        var nodes: [SKNode] = []

        let skyGradient = createGradientNode(
            colors: [
                SKColor(red: 0.40, green: 0.75, blue: 0.95, alpha: 1.0),
                SKColor(red: 0.60, green: 0.85, blue: 0.98, alpha: 1.0),
                SKColor(red: 0.75, green: 0.90, blue: 1.0, alpha: 1.0)
            ],
            size: size
        )
        nodes.append(skyGradient)

        for _ in 0..<4 {
            let building = createBuilding()
            building.position = CGPoint(x: CGFloat.random(in: -size.width...size.width),
                                         y: PhysicsConfig.groundY + 20)
            nodes.append(building)
        }

        return nodes
    }

    private static func createBeachBackground(size: CGSize) -> [SKNode] {
        var nodes: [SKNode] = []

        let skyGradient = createGradientNode(
            colors: [
                SKColor(red: 0.20, green: 0.60, blue: 0.90, alpha: 1.0),
                SKColor(red: 0.40, green: 0.75, blue: 0.95, alpha: 1.0),
                SKColor(red: 0.65, green: 0.85, blue: 0.98, alpha: 1.0)
            ],
            size: size
        )
        nodes.append(skyGradient)

        return nodes
    }

    private static func createValleyBackground(size: CGSize) -> [SKNode] {
        var nodes: [SKNode] = []

        let skyGradient = createGradientNode(
            colors: [
                SKColor(red: 0.55, green: 0.60, blue: 0.85, alpha: 1.0),
                SKColor(red: 0.65, green: 0.72, blue: 0.90, alpha: 1.0),
                SKColor(red: 0.75, green: 0.80, blue: 0.95, alpha: 1.0)
            ],
            size: size
        )
        nodes.append(skyGradient)

        let mountains = createMountains()
        mountains.position = CGPoint(x: 0, y: PhysicsConfig.groundY + 40)
        nodes.append(mountains)

        return nodes
    }

    private static func createSnowBackground(size: CGSize) -> [SKNode] {
        var nodes: [SKNode] = []

        let skyGradient = createGradientNode(
            colors: [
                SKColor(red: 0.70, green: 0.85, blue: 0.95, alpha: 1.0),
                SKColor(red: 0.85, green: 0.92, blue: 0.98, alpha: 1.0),
                SKColor(red: 0.92, green: 0.96, blue: 1.0, alpha: 1.0)
            ],
            size: size
        )
        nodes.append(skyGradient)

        return nodes
    }

    private static func createCloudBackground(size: CGSize) -> [SKNode] {
        var nodes: [SKNode] = []

        let skyGradient = createGradientNode(
            colors: [
                SKColor(red: 0.15, green: 0.25, blue: 0.55, alpha: 1.0),
                SKColor(red: 0.25, green: 0.40, blue: 0.70, alpha: 1.0),
                SKColor(red: 0.40, green: 0.55, blue: 0.80, alpha: 1.0)
            ],
            size: size
        )
        nodes.append(skyGradient)

        return nodes
    }

    private static func createGradientNode(colors: [SKColor], size: CGSize) -> SKSpriteNode {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            guard let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors.map { $0.cgColor } as CFArray,
                locations: nil
            ) else { return }

            ctx.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: size.width / 2, y: size.height),
                end: CGPoint(x: size.width / 2, y: 0),
                options: []
            )
        }

        let node = SKSpriteNode(texture: SKTexture(image: image))
        node.position = .zero
        node.zPosition = -20
        return node
    }

    private static func createBuilding() -> SKNode {
        let building = SKNode()
        let width = CGFloat.random(in: 30...80)
        let height = CGFloat.random(in: 40...120)
        let color: SKColor = [
            SKColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 0.6),
            SKColor(red: 0.8, green: 0.75, blue: 0.7, alpha: 0.6),
            SKColor(red: 0.65, green: 0.65, blue: 0.7, alpha: 0.6)
        ].randomElement()!

        let rect = SKShapeNode(rect: CGRect(x: -width/2, y: 0, width: width, height: height))
        rect.fillColor = color
        rect.strokeColor = .clear
        building.addChild(rect)

        for row in 0..<Int(height / 15) {
            for col in 0..<Int(width / 12) {
                let window = SKShapeNode(rect: CGRect(x: CGFloat(col) * 12 - width/2 + 6,
                                                       y: CGFloat(row) * 15 + 5,
                                                       width: 8, height: 10))
                window.fillColor = SKColor.white.withAlphaComponent(CGFloat.random(in: 0.3...0.7))
                window.strokeColor = .clear
                building.addChild(window)
            }
        }

        return building
    }

    private static func createMountains() -> SKNode {
        let container = SKNode()

        for i in 0..<3 {
            let path = CGMutablePath()
            let startX = CGFloat(i - 1) * 250
            let peakHeight = CGFloat.random(in: 80...180)

            path.move(to: CGPoint(x: startX, y: 0))
            path.addCurve(
                to: CGPoint(x: startX + 200, y: 0),
                control1: CGPoint(x: startX + 60, y: peakHeight),
                control2: CGPoint(x: startX + 140, y: peakHeight)
            )

            let mountain = SKShapeNode(path: path)
            mountain.fillColor = SKColor(red: 0.5, green: 0.6, blue: 0.7, alpha: 0.5)
            mountain.strokeColor = .clear
            container.addChild(mountain)
        }

        return container
    }
}
