import CoreGraphics

/// Presentation and geometry attributes shared by SVG elements.
public struct SVGAttributes: Equatable, Sendable {
    public var id: String?
    public var fill: SVGPaint?
    public var stroke: SVGPaint?
    public var strokeWidth: CGFloat?
    public var strokeLineCap: CGLineCap?
    public var strokeLineJoin: CGLineJoin?
    public var strokeMiterLimit: CGFloat?
    public var strokeDasharray: [CGFloat]?
    public var strokeDashoffset: CGFloat?
    public var opacity: CGFloat?
    public var fillOpacity: CGFloat?
    public var strokeOpacity: CGFloat?
    public var transform: SVGTransform

    public init(
        id: String? = nil,
        fill: SVGPaint? = nil,
        stroke: SVGPaint? = nil,
        strokeWidth: CGFloat? = nil,
        strokeLineCap: CGLineCap? = nil,
        strokeLineJoin: CGLineJoin? = nil,
        strokeMiterLimit: CGFloat? = nil,
        strokeDasharray: [CGFloat]? = nil,
        strokeDashoffset: CGFloat? = nil,
        opacity: CGFloat? = nil,
        fillOpacity: CGFloat? = nil,
        strokeOpacity: CGFloat? = nil,
        transform: SVGTransform = .identity
    ) {
        self.id = id
        self.fill = fill
        self.stroke = stroke
        self.strokeWidth = strokeWidth
        self.strokeLineCap = strokeLineCap
        self.strokeLineJoin = strokeLineJoin
        self.strokeMiterLimit = strokeMiterLimit
        self.strokeDasharray = strokeDasharray
        self.strokeDashoffset = strokeDashoffset
        self.opacity = opacity
        self.fillOpacity = fillOpacity
        self.strokeOpacity = strokeOpacity
        self.transform = transform
    }

    public static let empty = SVGAttributes()

    public func merged(with inherited: SVGAttributes) -> SVGAttributes {
        SVGAttributes(
            id: id ?? inherited.id,
            fill: fill ?? inherited.fill,
            stroke: stroke ?? inherited.stroke,
            strokeWidth: strokeWidth ?? inherited.strokeWidth,
            strokeLineCap: strokeLineCap ?? inherited.strokeLineCap,
            strokeLineJoin: strokeLineJoin ?? inherited.strokeLineJoin,
            strokeMiterLimit: strokeMiterLimit ?? inherited.strokeMiterLimit,
            strokeDasharray: strokeDasharray ?? inherited.strokeDasharray,
            strokeDashoffset: strokeDashoffset ?? inherited.strokeDashoffset,
            opacity: opacity ?? inherited.opacity,
            fillOpacity: fillOpacity ?? inherited.fillOpacity,
            strokeOpacity: strokeOpacity ?? inherited.strokeOpacity,
            transform: inherited.transform.concatenating(transform)
        )
    }
}

public extension SVGAttributes {
    func concatenating(_ other: SVGTransform) -> SVGAttributes {
        var copy = self
        copy.transform = transform.concatenating(other)
        return copy
    }
}

public extension SVGTransform {
    func concatenating(_ other: SVGTransform) -> SVGTransform {
        SVGTransform(operations: operations + other.operations)
    }
}