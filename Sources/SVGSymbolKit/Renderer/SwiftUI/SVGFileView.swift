import SwiftUI

/// SwiftUI view that loads and renders an SVG file from disk.
///
/// Provides a drop-in replacement for `SVGView(contentsOf:)`.
public struct SVGFileView: View {
    public let url: URL
    public var size: CGSize?
    public var fitting: SVGRenderFitting
    public var contentMode: ContentMode
    public var scaleMode: SVGScaleMode?
    public var tint: Color
    public var hiddenLayerIDs: Set<String>

    private let document: SVGDocument?

    public init(
        contentsOf url: URL,
        size: CGSize? = nil,
        fitting: SVGRenderFitting = .artwork,
        contentMode: ContentMode = .fit,
        scaleMode: SVGScaleMode? = nil,
        tint: Color = .primary,
        hiddenLayerIDs: Set<String> = []
    ) {
        self.url = url
        self.size = size
        self.fitting = fitting
        self.contentMode = contentMode
        self.scaleMode = scaleMode
        self.tint = tint
        self.hiddenLayerIDs = hiddenLayerIDs
        self.document = try? SVGParser.parse(url: url)
    }

    public var body: some View {
        if let document {
            SVGImage(
                document: document,
                size: size,
                fitting: fitting,
                contentMode: contentMode,
                scaleMode: scaleMode,
                tint: tint,
                hiddenLayerIDs: hiddenLayerIDs
            )
        }
    }
}