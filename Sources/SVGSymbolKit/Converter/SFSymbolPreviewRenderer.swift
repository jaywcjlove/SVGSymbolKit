import CoreGraphics
import SwiftUI

/// Renders SVG artwork using the same margin placement rules as ``SFSymbolRenderer``.
public enum SFSymbolPreviewRenderer {
    public static func makePath(
        document: SVGDocument,
        insets: SFSymbolInsets = .init(),
        hiddenLayerIDs: Set<String> = [],
        size: CGSize
    ) -> CGPath? {
        let paths = SVGOutlinedPathBuilder.makeIndividualPaths(
            from: document,
            hiddenLayerIDs: hiddenLayerIDs
        )
        guard !paths.isEmpty, size.width > 0, size.height > 0 else { return nil }

        let artwork = scalingBounds(document: document)
        let margin = marginBounds(document: document, artworkBounds: artwork, insets: insets)
        let destination = CGRect(origin: .zero, size: size)

        guard artwork.width > 0, artwork.height > 0, margin.width > 0, margin.height > 0 else {
            return nil
        }

        let fitScale = min(margin.width / artwork.width, margin.height / artwork.height)
        let fittedSize = CGSize(width: artwork.width * fitScale, height: artwork.height * fitScale)
        let fittedArtwork = CGRect(
            x: margin.midX - fittedSize.width / 2,
            y: margin.midY - fittedSize.height / 2,
            width: fittedSize.width,
            height: fittedSize.height
        )

        let artworkToMargin = previewFittingTransform(from: artwork, to: fittedArtwork)
        let marginToDestination = previewFittingTransform(from: margin, to: destination)
        var transform = artworkToMargin.concatenating(marginToDestination)

        let builder = CGPathBuilder()
        for path in paths {
            if let transformed = path.copy(using: &transform) {
                builder.addPath(transformed)
            }
        }
        return builder.makePath()
    }

    public static func makePath(
        url: URL,
        insets: SFSymbolInsets = .init(),
        hiddenLayerIDs: Set<String> = [],
        size: CGSize
    ) -> CGPath? {
        guard let document = try? SVGParser.parse(url: url) else { return nil }
        return makePath(
            document: document,
            insets: insets,
            hiddenLayerIDs: hiddenLayerIDs,
            size: size
        )
    }

    private static func scalingBounds(document: SVGDocument) -> CGRect {
        let fullBounds = document.artworkBounds(hiddenLayerIDs: [])
        if !fullBounds.isNull, fullBounds.width > 0, fullBounds.height > 0 {
            return fullBounds
        }
        return document.contentBounds
    }

    private static func marginBounds(
        document: SVGDocument,
        artworkBounds: CGRect,
        insets: SFSymbolInsets
    ) -> CGRect {
        let canvas = document.contentBounds
        let artwork = artworkBounds.isNull ? canvas : artworkBounds

        let width = Double(canvas.width)
        let height = Double(canvas.height)
        let top = insets.top ?? Double(artwork.minY - canvas.minY)
        let left = insets.left ?? Double(artwork.minX - canvas.minX)
        let bottom = insets.bottom ?? Double(canvas.maxY - artwork.maxY)
        let right = insets.right ?? Double(canvas.maxX - artwork.maxX)

        if insets.isEmpty {
            return artwork
        }

        return CGRect(
            x: canvas.minX + CGFloat(left),
            y: canvas.minY + CGFloat(top),
            width: CGFloat(width - left - right),
            height: CGFloat(height - top - bottom)
        )
    }

    private static func previewFittingTransform(from source: CGRect, to destination: CGRect) -> CGAffineTransform {
        guard source.width > 0, source.height > 0 else {
            return .identity
        }

        let scale = min(destination.width / source.width, destination.height / source.height)
        let tx = destination.midX - source.midX * scale
        let ty = destination.midY - source.midY * scale
        return CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: tx, ty: ty)
    }
}

/// SwiftUI view that previews SVG artwork using SF Symbol margin placement.
public struct SFSymbolPreviewView: View {
    public let url: URL
    public var size: CGSize
    public var insets: SFSymbolInsets
    public var hiddenLayerIDs: Set<String>
    public var tint: Color

    public init(
        contentsOf url: URL,
        size: CGSize = CGSize(width: 16, height: 16),
        insets: SFSymbolInsets = .init(),
        hiddenLayerIDs: Set<String> = [],
        tint: Color = .primary
    ) {
        self.url = url
        self.size = size
        self.insets = insets
        self.hiddenLayerIDs = hiddenLayerIDs
        self.tint = tint
    }

    public var body: some View {
        let reloadToken = "\(url.path)|\(insets.top ?? -1)|\(insets.left ?? -1)|\(insets.bottom ?? -1)|\(insets.right ?? -1)|\(hiddenLayerIDs.sorted().joined(separator: ","))|\(size.width)x\(size.height)"
        let path = SFSymbolPreviewRenderer.makePath(
            url: url,
            insets: insets,
            hiddenLayerIDs: hiddenLayerIDs,
            size: size
        )

        Group {
            if let path, !path.isEmpty {
                Path(path)
                    .fill(tint)
            }
        }
        .frame(width: size.width, height: size.height)
        .id(reloadToken)
    }
}