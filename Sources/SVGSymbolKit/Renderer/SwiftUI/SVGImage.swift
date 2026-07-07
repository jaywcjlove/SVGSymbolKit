import SwiftUI

/// SwiftUI view that renders an SVG document as a template-friendly vector path.
public struct SVGImage: View {
    public let document: SVGDocument
    public var size: CGSize?
    public var fitting: SVGRenderFitting
    public var contentMode: ContentMode
    public var scaleMode: SVGScaleMode?
    public var tint: Color
    public var hiddenLayerIDs: Set<String>

    public init(
        document: SVGDocument,
        size: CGSize? = nil,
        fitting: SVGRenderFitting = .artwork,
        contentMode: ContentMode = .fit,
        scaleMode: SVGScaleMode? = nil,
        tint: Color = .primary,
        hiddenLayerIDs: Set<String> = []
    ) {
        self.document = document
        self.size = size
        self.fitting = fitting
        self.contentMode = contentMode
        self.scaleMode = scaleMode
        self.tint = tint
        self.hiddenLayerIDs = hiddenLayerIDs
    }

    public init(
        contentsOf url: URL,
        size: CGSize? = nil,
        fitting: SVGRenderFitting = .artwork,
        contentMode: ContentMode = .fit,
        scaleMode: SVGScaleMode? = nil,
        tint: Color = .primary,
        hiddenLayerIDs: Set<String> = []
    ) throws {
        self.document = try SVGParser.parse(url: url)
        self.size = size
        self.fitting = fitting
        self.contentMode = contentMode
        self.scaleMode = scaleMode
        self.tint = tint
        self.hiddenLayerIDs = hiddenLayerIDs
    }

    public init(
        svgString: String,
        size: CGSize? = nil,
        fitting: SVGRenderFitting = .artwork,
        contentMode: ContentMode = .fit,
        scaleMode: SVGScaleMode? = nil,
        tint: Color = .primary,
        hiddenLayerIDs: Set<String> = []
    ) throws {
        self.document = try SVGParser.parse(string: svgString)
        self.size = size
        self.fitting = fitting
        self.contentMode = contentMode
        self.scaleMode = scaleMode
        self.tint = tint
        self.hiddenLayerIDs = hiddenLayerIDs
    }

    public var body: some View {
        if let size, size.width > 0, size.height > 0 {
            pathView(size: size)
        } else {
            GeometryReader { proxy in
                if proxy.size.width > 0, proxy.size.height > 0 {
                    pathView(size: proxy.size)
                }
            }
        }
    }

    @ViewBuilder
    private func pathView(size: CGSize) -> some View {
        if let path = displayPath(size: size), !path.isEmpty {
            Path(path)
                .fill(tint)
                .frame(width: size.width, height: size.height)
        }
    }

    private func displayPath(size: CGSize) -> CGPath? {
        let sourcePath = SVGOutlinedPathBuilder.makePath(from: document, hiddenLayerIDs: hiddenLayerIDs)
        guard !sourcePath.isEmpty else { return nil }

        let bounds = fittingBounds(for: sourcePath)
        guard bounds.width > 0, bounds.height > 0 else { return sourcePath }

        let scaleX = size.width / bounds.width
        let scaleY = size.height / bounds.height
        let resolvedScaleMode = scaleMode ?? (contentMode == .fill ? .aspectFill : .aspectFit)

        var transform = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)

        switch resolvedScaleMode {
        case .stretch:
            transform = transform.scaledBy(x: scaleX, y: scaleY)
        case .aspectFit, .aspectFill:
            let scale = resolvedScaleMode == .aspectFill
                ? max(scaleX, scaleY)
                : min(scaleX, scaleY)
            transform = transform.scaledBy(x: scale, y: scale)
            transform = transform.translatedBy(
                x: (size.width - bounds.width * scale) / 2,
                y: (size.height - bounds.height * scale) / 2
            )
        }

        return sourcePath.copy(using: &transform)
    }

    private func fittingBounds(for path: CGPath) -> CGRect {
        switch fitting {
        case .viewBox:
            return document.contentBounds
        case .artwork:
            let fullBounds = document.artworkBounds(hiddenLayerIDs: [])
            if !fullBounds.isNull, fullBounds.width > 0, fullBounds.height > 0 {
                return fullBounds
            }
            let pathBounds = path.boundingBox
            guard !pathBounds.isNull, pathBounds.width > 0, pathBounds.height > 0 else {
                return document.contentBounds
            }
            return pathBounds
        }
    }
}