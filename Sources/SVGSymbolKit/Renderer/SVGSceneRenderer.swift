import CoreGraphics

/// Paints SVG scene nodes with fills, strokes, and gradients.
enum SVGSceneRenderer {
    static func render(
        document: SVGDocument,
        in context: CGContext,
        viewportTransform: CGAffineTransform
    ) {
        context.saveGState()
        context.concatenate(viewportTransform)

        var renderContext = SVGRenderContext(inheritedAttributes: document.defaultAttributes)
        for node in document.children {
            render(node: node, in: context, document: document, contextState: &renderContext)
        }

        context.restoreGState()
    }

    private static func render(
        node: SVGNode,
        in context: CGContext,
        document: SVGDocument,
        contextState: inout SVGRenderContext
    ) {
        var mergedContext = contextState.merging(node.attributes)
        let attributes = mergedContext.inheritedAttributes

        switch node {
        case .use:
            break

        case let .group(group):
            for child in group.children {
                render(node: child.asNode, in: context, document: document, contextState: &mergedContext)
            }

        default:
            let geometry = SVGPathFactory.path(for: node)
            var transform = attributes.transform.affineTransform
            guard let path = geometry.copy(using: &transform) else { return }
            paint(path: path, attributes: attributes, document: document, in: context)
        }
    }

    static func paint(
        path: CGPath,
        attributes: SVGAttributes,
        document: SVGDocument,
        in context: CGContext
    ) {
        let boundingRect = path.boundingBox

        if SVGPaintResolver.shouldFill(attributes) {
            context.saveGState()
            context.addPath(path)

            if let fill = attributes.fill,
               let gradient = SVGPaintResolver.gradient(for: fill, in: document.gradients) {
                context.clip()
                SVGGradientRenderer.draw(gradient, in: context, boundingRect: boundingRect)
            } else if let color = SVGPaintResolver.cgColor(
                for: attributes.fill,
                opacity: SVGPaintResolver.fillOpacity(for: attributes)
            ) {
                context.setFillColor(color)
                context.fillPath()
            } else {
                context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: SVGPaintResolver.fillOpacity(for: attributes)))
                context.fillPath()
            }

            context.restoreGState()
        }

        if SVGPaintResolver.shouldStroke(attributes), let strokeStyle = SVGStrokeStyle.resolved(from: attributes) {
            context.saveGState()
            context.addPath(path)
            SVGStrokeRenderer.apply(strokeStyle, to: context)

            if let stroke = attributes.stroke,
               let gradient = SVGPaintResolver.gradient(for: stroke, in: document.gradients) {
                context.replacePathWithStrokedPath()
                context.clip()
                SVGGradientRenderer.draw(gradient, in: context, boundingRect: boundingRect)
            } else if let color = SVGPaintResolver.cgColor(
                for: attributes.stroke,
                opacity: strokeStyle.opacity
            ) {
                context.setStrokeColor(color)
                context.strokePath()
            }

            context.restoreGState()
        }
    }
}