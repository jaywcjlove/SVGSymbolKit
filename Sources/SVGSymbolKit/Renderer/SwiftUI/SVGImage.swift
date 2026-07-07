import SwiftUI

/// SwiftUI view that renders an SVG document as a template-style symbol.
public struct SVGImage: View {
    public let document: SVGDocument
    public var size: CGSize?

    public init(document: SVGDocument, size: CGSize? = nil) {
        self.document = document
        self.size = size
    }

    public init(contentsOf url: URL, size: CGSize? = nil) throws {
        self.document = try SVGParser.parse(url: url)
        self.size = size
    }

    public init(svgString: String, size: CGSize? = nil) throws {
        self.document = try SVGParser.parse(string: svgString)
        self.size = size
    }

    public var body: some View {
        GeometryReader { proxy in
            let targetSize = size ?? proxy.size
            if let path = renderedPath(size: targetSize) {
                Path(path)
                    .fill(Color.primary)
            }
        }
        .aspectRatio(contentAspectRatio, contentMode: .fit)
    }

    private var contentAspectRatio: CGFloat? {
        let bounds = document.contentBounds
        guard bounds.height > 0 else { return nil }
        return bounds.width / bounds.height
    }

    private func renderedPath(size: CGSize) -> CGPath? {
        let renderer = SVGRenderer(document: document, viewportSize: size)
        let path = renderer.cgPath
        let bounds = document.contentBounds
        guard bounds.width > 0, bounds.height > 0 else { return path }

        let scaleX = size.width / bounds.width
        let scaleY = size.height / bounds.height
        let scale = min(scaleX, scaleY)
        var transform = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)
        transform = transform.scaledBy(x: scale, y: scale)
        transform = transform.translatedBy(
            x: (size.width - bounds.width * scale) / 2,
            y: (size.height - bounds.height * scale) / 2
        )

        return path.copy(using: &transform)
    }
}