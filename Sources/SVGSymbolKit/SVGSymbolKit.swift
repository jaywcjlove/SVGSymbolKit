import Foundation

/// SVGSymbolKit entry points and version metadata.
public enum SVGSymbolKit {
    public static let version = "0.3.0"

    /// Parses SVG content from a UTF-8 string.
    public static func parse(_ svg: String) throws -> SVGDocument {
        try SVGParser.parse(string: svg)
    }

    /// Parses SVG content from raw data.
    public static func parse(data: Data) throws -> SVGDocument {
        try SVGParser.parse(data: data)
    }

    /// Parses SVG content from a file URL.
    public static func parse(url: URL) throws -> SVGDocument {
        try SVGParser.parse(url: url)
    }

    /// Renders a parsed document to a platform image.
    public static func render(_ document: SVGDocument, size: CGSize) -> PlatformImage? {
        SVGRenderer(document: document).render(size: size)
    }

    /// Converts a parsed document into an SF Symbol style asset.
    public static func convertToSFSymbol(
        _ document: SVGDocument,
        options: SFSymbolConversionOptions = .default
    ) -> SFSymbolAsset {
        SFSymbolConverter.convert(document: document, options: options)
    }

    /// Converts SVG and exports an Xcode `.symbolset` bundle.
    @discardableResult
    public static func exportSymbolset(
        _ document: SVGDocument,
        name: String,
        to directory: URL,
        conversionOptions: SFSymbolConversionOptions = .default
    ) throws -> URL {
        try SymbolsetExporter.export(
            document: document,
            options: SymbolsetExportOptions(symbolName: name),
            conversionOptions: conversionOptions,
            to: directory
        )
    }

    /// Renders regular, ultralight, and black SVG variants into an SF Symbol template SVG.
    public static func renderSFSymbolTemplate(
        regular: URL,
        ultralight: URL? = nil,
        black: URL? = nil,
        insets: SFSymbolInsets = .init(),
        insetsUltralight: SFSymbolInsets? = nil,
        insetsBlack: SFSymbolInsets? = nil,
        scales: SFSymbolExportScales = .small,
        precision: Int = 3
    ) throws -> String {
        let renderer = SFSymbolRenderer(
            insets: insets,
            insetsUltralight: insetsUltralight,
            insetsBlack: insetsBlack,
            scales: scales,
            precision: precision
        )
        return try renderer.render(regular: regular, ultralight: ultralight, black: black)
    }

    /// Normalizes SVG text by filling in missing `width` / `height` attributes.
    public static func normalizeSVG(at url: URL) throws -> String {
        try SVGNormalizer.normalize(url: url)
    }
}