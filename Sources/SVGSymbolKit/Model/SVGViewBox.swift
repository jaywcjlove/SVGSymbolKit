import CoreGraphics

/// Describes the coordinate system of an SVG viewport.
public struct SVGViewBox: Equatable, Sendable {
    public var x: CGFloat
    public var y: CGFloat
    public var width: CGFloat
    public var height: CGFloat

    public init(x: CGFloat = 0, y: CGFloat = 0, width: CGFloat, height: CGFloat) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public var rect: CGRect {
        CGRect(x: x, y: y, width: width, height: height)
    }

    /// Parses `min-x min-y width height` from a viewBox attribute value.
    public static func parse(_ value: String) -> SVGViewBox? {
        let parts = value
            .split(whereSeparator: { $0 == " " || $0 == "," })
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }

        guard parts.count == 4 else { return nil }

        return SVGViewBox(
            x: CGFloat(parts[0]),
            y: CGFloat(parts[1]),
            width: CGFloat(parts[2]),
            height: CGFloat(parts[3])
        )
    }
}