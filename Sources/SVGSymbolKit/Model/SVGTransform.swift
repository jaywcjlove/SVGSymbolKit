import CoreGraphics

/// A single SVG transform operation.
public enum SVGTransformOperation: Equatable, Sendable {
    case matrix(a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat)
    case translate(x: CGFloat, y: CGFloat)
    case scale(x: CGFloat, y: CGFloat)
    case rotate(angle: CGFloat, cx: CGFloat?, cy: CGFloat?)
    case skewX(angle: CGFloat)
    case skewY(angle: CGFloat)
}

/// A chain of SVG transform operations applied in order.
public struct SVGTransform: Equatable, Sendable {
    public var operations: [SVGTransformOperation]

    public init(operations: [SVGTransformOperation] = []) {
        self.operations = operations
    }

    public static let identity = SVGTransform()

    public var isIdentity: Bool {
        operations.isEmpty
    }

    public func applying(to point: CGPoint) -> CGPoint {
        var result = point
        for operation in operations {
            result = operation.apply(to: result)
        }
        return result
    }

    public var affineTransform: CGAffineTransform {
        operations.reduce(.identity) { partial, operation in
            partial.concatenating(operation.affineTransform)
        }
    }
}

public extension SVGTransformOperation {
    func apply(to point: CGPoint) -> CGPoint {
        point.applying(affineTransform)
    }

    var affineTransform: CGAffineTransform {
        switch self {
        case let .matrix(a, b, c, d, tx, ty):
            return CGAffineTransform(a: a, b: b, c: c, d: d, tx: tx, ty: ty)
        case let .translate(x, y):
            return CGAffineTransform(translationX: x, y: y)
        case let .scale(x, y):
            return CGAffineTransform(scaleX: x, y: y)
        case let .rotate(angle, cx, cy):
            let radians = angle * .pi / 180
            if let cx, let cy {
                var transform = CGAffineTransform(translationX: cx, y: cy)
                transform = transform.rotated(by: radians)
                transform = transform.translatedBy(x: -cx, y: -cy)
                return transform
            }
            return CGAffineTransform(rotationAngle: radians)
        case let .skewX(angle):
            let radians = tan(angle * .pi / 180)
            return CGAffineTransform(a: 1, b: 0, c: radians, d: 1, tx: 0, ty: 0)
        case let .skewY(angle):
            let radians = tan(angle * .pi / 180)
            return CGAffineTransform(a: 1, b: radians, c: 0, d: 1, tx: 0, ty: 0)
        }
    }
}