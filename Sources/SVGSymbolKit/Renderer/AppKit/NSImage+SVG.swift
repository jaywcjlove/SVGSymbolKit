#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit

public extension NSImage {
    /// Creates an image by rasterizing an SVG file at its intrinsic size.
    @objc(initWithContentsOfSVGFile:)
    convenience init?(contentsOfSVGFile path: String) {
        let url = URL(fileURLWithPath: path)
        guard
            let document = try? SVGParser.parse(url: url),
            let rendered = SVGRenderer(document: document).render(),
            let cgImage = rendered.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else {
            return nil
        }
        self.init(cgImage: cgImage, size: rendered.size)
    }
}
#endif