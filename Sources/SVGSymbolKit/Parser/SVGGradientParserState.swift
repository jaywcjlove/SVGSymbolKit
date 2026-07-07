import CoreGraphics

struct SVGGradientParserState {
    enum Kind {
        case linear(
            x1: CGFloat,
            y1: CGFloat,
            x2: CGFloat,
            y2: CGFloat,
            units: SVGGradientUnits,
            transform: SVGTransform
        )
        case radial(
            cx: CGFloat,
            cy: CGFloat,
            r: CGFloat,
            fx: CGFloat?,
            fy: CGFloat?,
            units: SVGGradientUnits,
            transform: SVGTransform
        )
    }

    var id: String?
    var kind: Kind
    var stops: [SVGGradientStop]

    func makeGradient() -> SVGGradient? {
        guard !stops.isEmpty else { return nil }

        switch kind {
        case let .linear(x1, y1, x2, y2, units, transform):
            return .linear(SVGLinearGradient(
                id: id,
                x1: x1,
                y1: y1,
                x2: x2,
                y2: y2,
                units: units,
                transform: transform,
                stops: stops
            ))
        case let .radial(cx, cy, r, fx, fy, units, transform):
            return .radial(SVGRadialGradient(
                id: id,
                cx: cx,
                cy: cy,
                r: r,
                fx: fx,
                fy: fy,
                units: units,
                transform: transform,
                stops: stops
            ))
        }
    }
}