import CoreGraphics

/// References reusable SVG content via `href` / `xlink:href`.
public struct SVGUseElement: SVGElement, Equatable {
    public var attributes: SVGAttributes
    public var href: String
    public var x: CGFloat
    public var y: CGFloat
    public var width: CGFloat?
    public var height: CGFloat?

    public var kind: SVGElementKind { .use }

    public init(
        attributes: SVGAttributes = .empty,
        href: String,
        x: CGFloat = 0,
        y: CGFloat = 0,
        width: CGFloat? = nil,
        height: CGFloat? = nil
    ) {
        self.attributes = attributes
        self.href = href
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// Normalized fragment identifier, e.g. `#icon` → `icon`.
    public var fragmentID: String? {
        let trimmed = href.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("#"), trimmed.count > 1 else { return nil }
        return String(trimmed.dropFirst())
    }
}