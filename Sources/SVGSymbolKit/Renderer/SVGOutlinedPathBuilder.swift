import CoreGraphics

/// Builds display-ready paths by merging fills and outlined strokes.
enum SVGOutlinedPathBuilder {
    static func makePath(from document: SVGDocument, hiddenLayerIDs: Set<String> = []) -> CGPath {
        let resolved = document.resolved()
        let builder = CGPathBuilder()
        appendOutlinedPaths(
            from: resolved.children,
            to: builder,
            inherited: resolved.defaultAttributes,
            hiddenLayerIDs: hiddenLayerIDs,
            pathPrefix: ""
        )
        return builder.makePath()
    }

    /// Returns one outlined path per visible SVG shape, preserving layer boundaries.
    static func makeIndividualPaths(
        from document: SVGDocument,
        hiddenLayerIDs: Set<String> = []
    ) -> [CGPath] {
        let resolved = document.resolved()
        var result: [CGPath] = []
        appendIndividualPaths(
            from: resolved.children,
            inherited: resolved.defaultAttributes,
            hiddenLayerIDs: hiddenLayerIDs,
            pathPrefix: "",
            into: &result
        )
        return result
    }

    static func appendOutlinedPaths(
        from nodes: [SVGNode],
        to builder: CGPathBuilder,
        inherited: SVGAttributes,
        hiddenLayerIDs: Set<String> = [],
        pathPrefix: String
    ) {
        let options = SFSymbolConversionOptions.default

        for (index, node) in nodes.enumerated() {
            let layerID = pathPrefix.isEmpty ? "\(index)" : "\(pathPrefix).\(index)"
            if SVGLayerTreeBuilder.isHidden(layerID: layerID, hiddenLayerIDs: hiddenLayerIDs) {
                continue
            }

            let attributes = node.attributes.merged(with: inherited)

            switch node {
            case .use:
                break
            case let .group(group):
                appendOutlinedPaths(
                    from: group.children.map(\.asNode),
                    to: builder,
                    inherited: attributes,
                    hiddenLayerIDs: hiddenLayerIDs,
                    pathPrefix: layerID
                )
            default:
                builder.addPath(
                    outlinedPath(for: node, inherited: inherited, options: options)
                )
            }
        }
    }

    private static func appendIndividualPaths(
        from nodes: [SVGNode],
        inherited: SVGAttributes,
        hiddenLayerIDs: Set<String>,
        pathPrefix: String,
        into result: inout [CGPath]
    ) {
        let options = SFSymbolConversionOptions.default

        for (index, node) in nodes.enumerated() {
            let layerID = pathPrefix.isEmpty ? "\(index)" : "\(pathPrefix).\(index)"
            if SVGLayerTreeBuilder.isHidden(layerID: layerID, hiddenLayerIDs: hiddenLayerIDs) {
                continue
            }

            let attributes = node.attributes.merged(with: inherited)

            switch node {
            case .use:
                break
            case let .group(group):
                appendIndividualPaths(
                    from: group.children.map(\.asNode),
                    inherited: attributes,
                    hiddenLayerIDs: hiddenLayerIDs,
                    pathPrefix: layerID,
                    into: &result
                )
            default:
                let path = outlinedPath(for: node, inherited: inherited, options: options)
                if !path.isEmpty {
                    result.append(path)
                }
            }
        }
    }

    private static func outlinedPath(
        for node: SVGNode,
        inherited: SVGAttributes,
        options: SFSymbolConversionOptions
    ) -> CGPath {
        let attributes = node.attributes.merged(with: inherited)
        let builder = CGPathBuilder()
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

        return builder.makePath()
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