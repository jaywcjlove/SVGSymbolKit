import CoreGraphics

/// Mutable Core Graphics path builder used by parsers and renderers.
public final class CGPathBuilder {
    private var path = CGMutablePath()

    public init() {}

    public func move(to point: CGPoint) {
        path.move(to: point)
    }

    public func addLine(to point: CGPoint) {
        path.addLine(to: point)
    }

    public func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        path.addCurve(to: end, control1: control1, control2: control2)
    }

    public func addQuadCurve(to end: CGPoint, control: CGPoint) {
        path.addQuadCurve(to: end, control: control)
    }

    public func closeSubpath() {
        path.closeSubpath()
    }

    public func addPath(_ other: CGPath, transform: CGAffineTransform = .identity) {
        path.addPath(other, transform: transform)
    }

    public func addRect(_ rect: CGRect, cornerRadius: CGFloat = 0) {
        if cornerRadius > 0 {
            path.addRoundedRect(in: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius)
        } else {
            path.addRect(rect)
        }
    }

    public func addEllipse(in rect: CGRect) {
        path.addEllipse(in: rect)
    }

    public func makePath() -> CGPath {
        path.copy() ?? CGMutablePath()
    }
}