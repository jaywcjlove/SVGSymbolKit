import CoreGraphics
import Foundation

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

public enum SVGExporterError: Error, LocalizedError {
    case failedToCreateImage
    case failedToCreatePDFContext
    case failedToWriteFile

    public var errorDescription: String? {
        switch self {
        case .failedToCreateImage:
            return "Failed to render the SVG into an image."
        case .failedToCreatePDFContext:
            return "Failed to create a PDF graphics context."
        case .failedToWriteFile:
            return "Failed to write exported data to disk."
        }
    }
}

/// Exports SVG documents and converted symbol assets to common formats.
public enum SVGExporter {
    public static func exportPNG(
        document: SVGDocument,
        size: CGSize,
        to url: URL,
        scale: CGFloat = 2
    ) throws {
        let renderer = SVGRenderer(document: document)
        let pixelSize = CGSize(width: size.width * scale, height: size.height * scale)
        guard let image = renderer.render(size: pixelSize) else {
            throw SVGExporterError.failedToCreateImage
        }

        #if canImport(AppKit)
        guard
            let tiff = image.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiff),
            let data = bitmap.representation(using: .png, properties: [:])
        else {
            throw SVGExporterError.failedToWriteFile
        }
        #elseif canImport(UIKit)
        guard let data = image.pngData() else {
            throw SVGExporterError.failedToWriteFile
        }
        #else
        throw SVGExporterError.failedToWriteFile
        #endif

        try data.write(to: url, options: .atomic)
    }

    public static func exportPDF(
        document: SVGDocument,
        size: CGSize,
        to url: URL
    ) throws {
        let renderer = SVGRenderer(document: document)
        let bounds = document.contentBounds

        var mediaBox = CGRect(origin: .zero, size: size)
        guard let context = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else {
            throw SVGExporterError.failedToCreatePDFContext
        }

        context.beginPDFPage(nil)
        context.clear(CGRect(origin: .zero, size: size))

        let scaleX = size.width / bounds.width
        let scaleY = size.height / bounds.height
        let scale = min(scaleX, scaleY)
        var transform = CGAffineTransform(translationX: -bounds.minX, y: -bounds.minY)
        transform = transform.scaledBy(x: scale, y: scale)
        transform = transform.translatedBy(
            x: (size.width - bounds.width * scale) / 2,
            y: (size.height - bounds.height * scale) / 2
        )

        SVGSceneRenderer.render(document: renderer.document, in: context, viewportTransform: transform)
        context.endPDFPage()
        context.closePDF()
    }

    public static func exportSymbolPDF(
        asset: SFSymbolAsset,
        to url: URL
    ) throws {
        var mediaBox = CGRect(origin: .zero, size: asset.canvasSize)
        guard let context = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else {
            throw SVGExporterError.failedToCreatePDFContext
        }

        context.beginPDFPage(nil)
        context.addPath(asset.path)
        context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
        context.fillPath()
        context.endPDFPage()
        context.closePDF()
    }

    public static func exportSymbolSVG(
        asset: SFSymbolAsset,
        name: String = "symbol"
    ) -> String {
        let pathString = CGPathExporter.svgPathData(from: asset.path)
        let width = Int(asset.canvasSize.width)
        let height = Int(asset.canvasSize.height)

        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 \(width) \(height)" width="\(width)" height="\(height)">
          <path d="\(pathString)" fill="currentColor"/>
        </svg>
        """
    }
}