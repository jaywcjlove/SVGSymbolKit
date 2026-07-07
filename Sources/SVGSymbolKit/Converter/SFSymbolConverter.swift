import CoreGraphics

/// Options controlling SVG to SF Symbol style conversion.
public struct SFSymbolConversionOptions: Sendable {
    /// Target canvas size. SF Symbols typically use a 100×100 design grid.
    public var canvasSize: CGSize

    /// Optional override for the source bounds used during normalization.
    public var viewBox: SVGViewBox?

    /// When true, strokes are outlined and merged into filled paths.
    public var outlineStrokes: Bool

    /// Default line width used when outlining strokes without explicit width.
    public var defaultStrokeWidth: CGFloat

    /// Padding ratio applied around the normalized symbol (0.0 – 0.5).
    public var paddingRatio: CGFloat

    public init(
        canvasSize: CGSize = CGSize(width: 100, height: 100),
        viewBox: SVGViewBox? = nil,
        outlineStrokes: Bool = true,
        defaultStrokeWidth: CGFloat = 2,
        paddingRatio: CGFloat = 0.08
    ) {
        self.canvasSize = canvasSize
        self.viewBox = viewBox
        self.outlineStrokes = outlineStrokes
        self.defaultStrokeWidth = defaultStrokeWidth
        self.paddingRatio = paddingRatio
    }

    public static let `default` = SFSymbolConversionOptions()
}

/// Output of SVG → SF Symbol style conversion.
public struct SFSymbolAsset {
    public var path: CGPath
    public var viewBox: SVGViewBox
    public var canvasSize: CGSize
    public var sourceDocument: SVGDocument

    public init(path: CGPath, viewBox: SVGViewBox, canvasSize: CGSize, sourceDocument: SVGDocument) {
        self.path = path
        self.viewBox = viewBox
        self.canvasSize = canvasSize
        self.sourceDocument = sourceDocument
    }
}

/// Converts SVG documents into SF Symbol compatible vector assets.
public enum SFSymbolConverter {
    public static func convert(
        document: SVGDocument,
        options: SFSymbolConversionOptions = .default
    ) -> SFSymbolAsset {
        let normalizedViewBox = SVGViewBox(
            x: 0,
            y: 0,
            width: options.canvasSize.width,
            height: options.canvasSize.height
        )

        let resolved = document.resolved()
        let builder = CGPathBuilder()
        if options.outlineStrokes {
            appendOutlinedPaths(from: resolved.children, to: builder, options: options)
        } else {
            let renderer = SVGRenderer(document: resolved, resolveReferences: false)
            builder.addPath(renderer.cgPath)
        }

        let sourcePath = builder.makePath()
        let bounds = options.viewBox?.rect
            ?? (sourcePath.boundingBox.isNull ? document.contentBounds : sourcePath.boundingBox)

        guard bounds.width > 0, bounds.height > 0 else {
            return SFSymbolAsset(
                path: sourcePath,
                viewBox: normalizedViewBox,
                canvasSize: options.canvasSize,
                sourceDocument: document
            )
        }

        var fitTransform = fittingTransform(
            for: bounds,
            canvasSize: options.canvasSize,
            paddingRatio: options.paddingRatio
        )
        let fittedPath = sourcePath.copy(using: &fitTransform) ?? sourcePath

        return SFSymbolAsset(
            path: fittedPath,
            viewBox: normalizedViewBox,
            canvasSize: options.canvasSize,
            sourceDocument: document
        )
    }

    private static func fittingTransform(
        for bounds: CGRect,
        canvasSize: CGSize,
        paddingRatio: CGFloat
    ) -> CGAffineTransform {
        let inset = canvasSize.width * paddingRatio
        let available = CGSize(
            width: canvasSize.width - inset * 2,
            height: canvasSize.height - inset * 2
        )
        let scale = min(available.width / bounds.width, available.height / bounds.height)
        let scaledSize = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        let offsetX = inset + (available.width - scaledSize.width) / 2 - bounds.minX * scale
        let offsetY = inset + (available.height - scaledSize.height) / 2 - bounds.minY * scale
        return CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: offsetX, ty: offsetY)
    }

    private static func appendOutlinedPaths(
        from nodes: [SVGNode],
        to builder: CGPathBuilder,
        options: SFSymbolConversionOptions,
        inherited: SVGAttributes = .empty
    ) {
        for node in nodes {
            let attributes = node.attributes.merged(with: inherited)

            switch node {
            case .use:
                break
            case let .group(group):
                appendOutlinedPaths(
                    from: group.children.map(\.asNode),
                    to: builder,
                    options: options,
                    inherited: attributes
                )

            default:
                let geometry = SVGPathFactory.path(for: node)
                var localTransform = attributes.transform.affineTransform

                if shouldFill(attributes: attributes) {
                    if let path = geometry.copy(using: &localTransform) {
                        builder.addPath(path)
                    }
                }

                if shouldStroke(attributes: attributes) {
                    let strokeStyle = SVGStrokeStyle.resolved(
                        from: attributes,
                        defaultWidth: options.defaultStrokeWidth
                    ) ?? SVGStrokeStyle(width: options.defaultStrokeWidth)
                    let stroked = geometry.copy(
                        strokingWithWidth: strokeStyle.width,
                        lineCap: strokeStyle.lineCap,
                        lineJoin: strokeStyle.lineJoin,
                        miterLimit: strokeStyle.miterLimit
                    )
                    var strokeTransform = attributes.transform.affineTransform
                    if let path = stroked.copy(using: &strokeTransform) {
                        builder.addPath(path)
                    }
                }
            }
        }
    }

    private static func shouldFill(attributes: SVGAttributes) -> Bool {
        guard let fill = attributes.fill else { return true }
        if case .none = fill { return false }
        return true
    }

    private static func shouldStroke(attributes: SVGAttributes) -> Bool {
        guard let stroke = attributes.stroke else { return false }
        if case .none = stroke { return false }
        return true
    }
}