import CoreGraphics

/// Coordinate system used by gradient definitions.
public enum SVGGradientUnits: String, Equatable, Sendable {
    case objectBoundingBox
    case userSpaceOnUse
}

/// A single color stop inside a gradient.
public struct SVGGradientStop: Equatable, Sendable {
    public var offset: CGFloat
    public var color: SVGPaint
    public var opacity: CGFloat?

    public init(offset: CGFloat, color: SVGPaint, opacity: CGFloat? = nil) {
        self.offset = offset
        self.color = color
        self.opacity = opacity
    }
}

/// Linear gradient definition.
public struct SVGLinearGradient: Equatable, Sendable {
    public var id: String?
    public var x1: CGFloat
    public var y1: CGFloat
    public var x2: CGFloat
    public var y2: CGFloat
    public var units: SVGGradientUnits
    public var transform: SVGTransform
    public var stops: [SVGGradientStop]

    public init(
        id: String? = nil,
        x1: CGFloat = 0,
        y1: CGFloat = 0,
        x2: CGFloat = 1,
        y2: CGFloat = 0,
        units: SVGGradientUnits = .objectBoundingBox,
        transform: SVGTransform = .identity,
        stops: [SVGGradientStop] = []
    ) {
        self.id = id
        self.x1 = x1
        self.y1 = y1
        self.x2 = x2
        self.y2 = y2
        self.units = units
        self.transform = transform
        self.stops = stops
    }
}

/// Radial gradient definition.
public struct SVGRadialGradient: Equatable, Sendable {
    public var id: String?
    public var cx: CGFloat
    public var cy: CGFloat
    public var r: CGFloat
    public var fx: CGFloat?
    public var fy: CGFloat?
    public var units: SVGGradientUnits
    public var transform: SVGTransform
    public var stops: [SVGGradientStop]

    public init(
        id: String? = nil,
        cx: CGFloat = 0.5,
        cy: CGFloat = 0.5,
        r: CGFloat = 0.5,
        fx: CGFloat? = nil,
        fy: CGFloat? = nil,
        units: SVGGradientUnits = .objectBoundingBox,
        transform: SVGTransform = .identity,
        stops: [SVGGradientStop] = []
    ) {
        self.id = id
        self.cx = cx
        self.cy = cy
        self.r = r
        self.fx = fx
        self.fy = fy
        self.units = units
        self.transform = transform
        self.stops = stops
    }
}

/// Parsed SVG gradient.
public enum SVGGradient: Equatable, Sendable {
    case linear(SVGLinearGradient)
    case radial(SVGRadialGradient)

    public var id: String? {
        switch self {
        case let .linear(value): value.id
        case let .radial(value): value.id
        }
    }

    public var stops: [SVGGradientStop] {
        switch self {
        case let .linear(value): value.stops
        case let .radial(value): value.stops
        }
    }
}