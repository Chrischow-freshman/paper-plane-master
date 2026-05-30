import CoreGraphics

extension CGVector {

    var magnitude: CGFloat {
        sqrt(dx * dx + dy * dy)
    }

    var normalized: CGVector {
        let mag = magnitude
        guard mag > 0 else { return .zero }
        return CGVector(dx: dx / mag, dy: dy / mag)
    }

    var perpendicular: CGVector {
        CGVector(dx: -dy, dy: dx)
    }

    var angle: CGFloat {
        atan2(dy, dx)
    }

    static func *(lhs: CGVector, rhs: CGFloat) -> CGVector {
        CGVector(dx: lhs.dx * rhs, dy: lhs.dy * rhs)
    }

    static func /(lhs: CGVector, rhs: CGFloat) -> CGVector {
        guard rhs != 0 else { return .zero }
        return CGVector(dx: lhs.dx / rhs, dy: lhs.dy / rhs)
    }

    static func +(lhs: CGVector, rhs: CGVector) -> CGVector {
        CGVector(dx: lhs.dx + rhs.dx, dy: lhs.dy + rhs.dy)
    }

    static func -(lhs: CGVector, rhs: CGVector) -> CGVector {
        CGVector(dx: lhs.dx - rhs.dx, dy: lhs.dy - rhs.dy)
    }

    static func +=(lhs: inout CGVector, rhs: CGVector) {
        lhs = lhs + rhs
    }

    static func *(lhs: CGVector, rhs: CGVector) -> CGVector {
        CGVector(dx: lhs.dx * rhs.dx, dy: lhs.dy * rhs.dy)
    }

    static func dot(_ a: CGVector, _ b: CGVector) -> CGFloat {
        a.dx * b.dx + a.dy * b.dy
    }

    static func cross(_ a: CGVector, _ b: CGVector) -> CGFloat {
        a.dx * b.dy - a.dy * b.dx
    }

    func rotated(by radians: CGFloat) -> CGVector {
        let cosA = cos(radians)
        let sinA = sin(radians)
        return CGVector(
            dx: dx * cosA - dy * sinA,
            dy: dx * sinA + dy * cosA
        )
    }
}
