import CoreGraphics

/// Marker protocol for all SVG elements in the document tree.
public protocol SVGElement: Sendable {
    var kind: SVGElementKind { get }
    var attributes: SVGAttributes { get }
}

public enum SVGElementKind: String, Sendable {
    case svg
    case group
    case path
    case rect
    case circle
    case ellipse
    case line
    case polyline
    case polygon
    case use
}

public struct SVGPathElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var d: String

    public var kind: SVGElementKind { .path }

    public init(attributes: SVGAttributes = .empty, d: String) {
        self.attributes = attributes
        self.d = d
    }
}

public struct SVGRectElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var x: CGFloat
    public var y: CGFloat
    public var width: CGFloat
    public var height: CGFloat
    public var rx: CGFloat?
    public var ry: CGFloat?

    public var kind: SVGElementKind { .rect }

    public init(
        attributes: SVGAttributes = .empty,
        x: CGFloat = 0,
        y: CGFloat = 0,
        width: CGFloat,
        height: CGFloat,
        rx: CGFloat? = nil,
        ry: CGFloat? = nil
    ) {
        self.attributes = attributes
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.rx = rx
        self.ry = ry
    }
}

public struct SVGCircleElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var cx: CGFloat
    public var cy: CGFloat
    public var r: CGFloat

    public var kind: SVGElementKind { .circle }

    public init(attributes: SVGAttributes = .empty, cx: CGFloat, cy: CGFloat, r: CGFloat) {
        self.attributes = attributes
        self.cx = cx
        self.cy = cy
        self.r = r
    }
}

public struct SVGEllipseElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var cx: CGFloat
    public var cy: CGFloat
    public var rx: CGFloat
    public var ry: CGFloat

    public var kind: SVGElementKind { .ellipse }

    public init(attributes: SVGAttributes = .empty, cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) {
        self.attributes = attributes
        self.cx = cx
        self.cy = cy
        self.rx = rx
        self.ry = ry
    }
}

public struct SVGLineElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var x1: CGFloat
    public var y1: CGFloat
    public var x2: CGFloat
    public var y2: CGFloat

    public var kind: SVGElementKind { .line }

    public init(
        attributes: SVGAttributes = .empty,
        x1: CGFloat,
        y1: CGFloat,
        x2: CGFloat,
        y2: CGFloat
    ) {
        self.attributes = attributes
        self.x1 = x1
        self.y1 = y1
        self.x2 = x2
        self.y2 = y2
    }
}

public struct SVGPolylineElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var points: [CGPoint]

    public var kind: SVGElementKind { .polyline }

    public init(attributes: SVGAttributes = .empty, points: [CGPoint]) {
        self.attributes = attributes
        self.points = points
    }
}

public struct SVGPolygonElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var points: [CGPoint]

    public var kind: SVGElementKind { .polygon }

    public init(attributes: SVGAttributes = .empty, points: [CGPoint]) {
        self.attributes = attributes
        self.points = points
    }
}

public struct SVGGroupElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var children: [any SVGElement]

    public var kind: SVGElementKind { .group }

    public init(attributes: SVGAttributes = .empty, children: [any SVGElement] = []) {
        self.attributes = attributes
        self.children = children
    }

    public static func == (lhs: SVGGroupElement, rhs: SVGGroupElement) -> Bool {
        lhs.attributes == rhs.attributes
            && lhs.children.count == rhs.children.count
            && zip(lhs.children, rhs.children).allSatisfy { left, right in
                left.kind == right.kind
            }
    }
}

public enum SVGNode: Equatable, Sendable {
    case path(SVGPathElement)
    case rect(SVGRectElement)
    case circle(SVGCircleElement)
    case ellipse(SVGEllipseElement)
    case line(SVGLineElement)
    case polyline(SVGPolylineElement)
    case polygon(SVGPolygonElement)
    case group(SVGGroupElement)
    case use(SVGUseElement)

    public var element: any SVGElement {
        switch self {
        case let .path(value): value
        case let .rect(value): value
        case let .circle(value): value
        case let .ellipse(value): value
        case let .line(value): value
        case let .polyline(value): value
        case let .polygon(value): value
        case let .group(value): value
        case let .use(value): value
        }
    }

    public var kind: SVGElementKind {
        element.kind
    }

    public var attributes: SVGAttributes {
        element.attributes
    }
}