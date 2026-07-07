import CoreGraphics

/// Root SVG document model produced by the parser.
public struct SVGDocument: Equatable, Sendable {
    public var width: CGFloat?
    public var height: CGFloat?
    public var viewBox: SVGViewBox?
    public var children: [SVGNode]
    public var definitions: [String: SVGNode]
    public var gradients: [String: SVGGradient]
    public var defaultAttributes: SVGAttributes

    public init(
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        viewBox: SVGViewBox? = nil,
        children: [SVGNode] = [],
        definitions: [String: SVGNode] = [:],
        gradients: [String: SVGGradient] = [:],
        defaultAttributes: SVGAttributes = .empty
    ) {
        self.width = width
        self.height = height
        self.viewBox = viewBox
        self.children = children
        self.definitions = definitions
        self.gradients = gradients
        self.defaultAttributes = defaultAttributes
    }

    /// Returns a copy with `<use>` references expanded into concrete geometry.
    public func resolved() -> SVGDocument {
        SVGUseResolver.resolve(document: self)
    }

    /// Effective bounds used for rendering and normalization.
    public var contentBounds: CGRect {
        if let viewBox {
            return viewBox.rect
        }
        if let width, let height {
            return CGRect(x: 0, y: 0, width: width, height: height)
        }
        return CGRect(x: 0, y: 0, width: 100, height: 100)
    }
}