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
    public var fitting: SVGRenderFitting

    public init(
        document: SVGDocument,
        viewportSize: CGSize? = nil,
        resolveReferences: Bool = true,
        fitting: SVGRenderFitting = .viewBox
    ) {
        self.document = resolveReferences ? document.resolved() : document
        self.viewportSize = viewportSize
        self.fitting = fitting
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

        let viewportTransform = viewportTransform(for: targetSize)

        #if canImport(AppKit)
        let pixelsWide = max(1, Int(targetSize.width.rounded()))
        let pixelsHigh = max(1, Int(targetSize.height.rounded()))
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelsWide,
            pixelsHigh: pixelsHigh,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 32
        ) else {
            return nil
        }

        bitmap.size = targetSize
        guard let context = NSGraphicsContext(bitmapImageRep: bitmap)?.cgContext else { return nil }

        context.clear(CGRect(origin: .zero, size: targetSize))
        var flip = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: targetSize.height)
        context.concatenate(flip)
        SVGSceneRenderer.render(document: document, in: context, viewportTransform: viewportTransform)

        let image = NSImage(size: targetSize)
        image.addRepresentation(bitmap)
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

    public func viewportTransform(for targetSize: CGSize) -> CGAffineTransform {
        let bounds = fittingBounds()
        let scaleX = targetSize.width / bounds.width
        let scaleY = targetSize.height / bounds.height
        let scale = min(scaleX, scaleY)
        var transform = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)
        transform = transform.scaledBy(x: scale, y: scale)
        transform = transform.translatedBy(
            x: (targetSize.width - bounds.width * scale) / 2,
            y: (targetSize.height - bounds.height * scale) / 2
        )
        return transform
    }

    private func fittingBounds() -> CGRect {
        switch fitting {
        case .viewBox:
            return document.contentBounds
        case .artwork:
            let pathBounds = cgPath.boundingBox
            guard !pathBounds.isNull, pathBounds.width > 0, pathBounds.height > 0 else {
                return document.contentBounds
            }
            return pathBounds
        }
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