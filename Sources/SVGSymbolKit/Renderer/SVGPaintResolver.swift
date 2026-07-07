import CoreGraphics

enum SVGPaintResolver {
    static func gradient(for paint: SVGPaint?, in gradients: [String: SVGGradient]) -> SVGGradient? {
        guard let paint, let fragmentID = paint.fragmentID else { return nil }
        return gradients[fragmentID]
    }

    static func cgColor(
        for paint: SVGPaint?,
        opacity: CGFloat = 1,
        stopOpacity: CGFloat? = nil
    ) -> CGColor? {
        guard let paint else { return nil }
        if case .none = paint { return nil }
        if case .url = paint { return nil }

        let alphaScale = opacity * (stopOpacity ?? 1)
        guard let base = paint.cgColor else { return nil }
        guard alphaScale < 1, let components = base.components, components.count >= 3 else {
            return base
        }

        let alpha = (components.count > 3 ? components[3] : 1) * alphaScale
        return CGColor(red: components[0], green: components[1], blue: components[2], alpha: alpha)
    }

    static func shouldFill(_ attributes: SVGAttributes) -> Bool {
        guard let fill = attributes.fill else { return true }
        if case .none = fill { return false }
        return true
    }

    static func shouldStroke(_ attributes: SVGAttributes) -> Bool {
        guard let stroke = attributes.stroke else { return false }
        if case .none = stroke { return false }
        return true
    }

    static func fillOpacity(for attributes: SVGAttributes) -> CGFloat {
        (attributes.opacity ?? 1) * (attributes.fillOpacity ?? 1)
    }

    static func strokeOpacity(for attributes: SVGAttributes) -> CGFloat {
        (attributes.opacity ?? 1) * (attributes.strokeOpacity ?? 1)
    }
}