import CoreGraphics

/// Resolved stroke styling applied during rendering.
public struct SVGStrokeStyle: Equatable, Sendable {
    public var width: CGFloat
    public var lineCap: CGLineCap
    public var lineJoin: CGLineJoin
    public var miterLimit: CGFloat
    public var dashPattern: [CGFloat]
    public var dashOffset: CGFloat
    public var opacity: CGFloat

    public init(
        width: CGFloat = 1,
        lineCap: CGLineCap = .butt,
        lineJoin: CGLineJoin = .miter,
        miterLimit: CGFloat = 4,
        dashPattern: [CGFloat] = [],
        dashOffset: CGFloat = 0,
        opacity: CGFloat = 1
    ) {
        self.width = width
        self.lineCap = lineCap
        self.lineJoin = lineJoin
        self.miterLimit = miterLimit
        self.dashPattern = dashPattern
        self.dashOffset = dashOffset
        self.opacity = opacity
    }

    public static func resolved(from attributes: SVGAttributes, defaultWidth: CGFloat = 1) -> SVGStrokeStyle? {
        guard let stroke = attributes.stroke else { return nil }
        if case .none = stroke { return nil }

        let elementOpacity = attributes.opacity ?? 1
        let strokeOpacity = attributes.strokeOpacity ?? 1

        return SVGStrokeStyle(
            width: attributes.strokeWidth ?? defaultWidth,
            lineCap: attributes.strokeLineCap ?? .butt,
            lineJoin: attributes.strokeLineJoin ?? .miter,
            miterLimit: attributes.strokeMiterLimit ?? 4,
            dashPattern: attributes.strokeDasharray ?? [],
            dashOffset: attributes.strokeDashoffset ?? 0,
            opacity: elementOpacity * strokeOpacity
        )
    }
}