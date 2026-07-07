import CoreGraphics

#if canImport(AppKit)
import AppKit
public typealias PlatformImage = NSImage
#elseif canImport(UIKit)
import UIKit
public typealias PlatformImage = UIImage
#endif

/// Renders parsed SVG documents into Core Graphics paths and platform images.
public struct SVGRenderer {
    public let document: SVGDocument
    public var viewportSize: CGSize?

    public init(document: SVGDocument, viewportSize: CGSize? = nil, resolveReferences: Bool = true) {
        self.document = resolveReferences ? document.resolved() : document
        self.viewportSize = viewportSize
    }

    /// Combined vector path for the entire document in SVG coordinates.
    public var cgPath: CGPath {
        let builder = CGPathBuilder()
        var context = SVGRenderContext(inheritedAttributes: document.defaultAttributes)

        for node in document.children {
            append(node: node, to: builder, context: &context)
        }

        return builder.makePath()
    }

    /// Renders the SVG into a platform image with fills, strokes, and gradients.
    public func render(size: CGSize? = nil) -> PlatformImage? {
        let targetSize = size ?? viewportSize ?? defaultViewportSize
        guard targetSize.width > 0, targetSize.height > 0 else { return nil }

        let bounds = document.contentBounds
        let scaleX = targetSize.width / bounds.width
        let scaleY = targetSize.height / bounds.height
        let scale = min(scaleX, scaleY)
        var viewportTransform = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)
        viewportTransform = viewportTransform.scaledBy(x: scale, y: scale)
        viewportTransform = viewportTransform.translatedBy(
            x: (targetSize.width - bounds.width * scale) / 2,
            y: (targetSize.height - bounds.height * scale) / 2
        )

        #if canImport(AppKit)
        let image = NSImage(size: targetSize)
        image.lockFocus()
        defer { image.unlockFocus() }

        guard let context = NSGraphicsContext.current?.cgContext else { return nil }
        context.clear(CGRect(origin: .zero, size: targetSize))
        SVGSceneRenderer.render(document: document, in: context, viewportTransform: viewportTransform)
        return image
        #elseif canImport(UIKit)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { ctx in
            let context = ctx.cgContext
            context.clear(CGRect(origin: .zero, size: targetSize))
            SVGSceneRenderer.render(document: document, in: context, viewportTransform: viewportTransform)
        }
        #else
        return nil
        #endif
    }

    private var defaultViewportSize: CGSize {
        if let width = document.width, let height = document.height {
            return CGSize(width: width, height: height)
        }
        let bounds = document.contentBounds
        return CGSize(width: bounds.width, height: bounds.height)
    }

    private func append(node: SVGNode, to builder: CGPathBuilder, context: inout SVGRenderContext) {
        var mergedContext = context.merging(node.attributes)

        switch node {
        case .use:
            break
        case let .group(group):
            for child in group.children {
                append(node: child.asNode, to: builder, context: &mergedContext)
            }
        default:
            let path = SVGPathFactory.path(for: node)
            let transform = mergedContext.inheritedAttributes.transform.affineTransform
            builder.addPath(path, transform: transform)
        }
    }
}