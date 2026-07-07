import Foundation

public enum SymbolsetExporterError: Error, LocalizedError {
    case failedToCreateDirectory
    case failedToWriteFile
    case invalidSymbolName

    public var errorDescription: String? {
        switch self {
        case .failedToCreateDirectory:
            return "Failed to create the symbolset directory."
        case .failedToWriteFile:
            return "Failed to write symbolset files to disk."
        case .invalidSymbolName:
            return "The symbol name must contain at least one alphanumeric character."
        }
    }
}

/// Options for exporting an Xcode-compatible `.symbolset` bundle.
public struct SymbolsetExportOptions: Sendable {
    public var symbolName: String
    public var preservesVectorRepresentation: Bool
    public var templateRenderingIntent: Bool

    public init(
        symbolName: String,
        preservesVectorRepresentation: Bool = true,
        templateRenderingIntent: Bool = true
    ) {
        self.symbolName = symbolName
        self.preservesVectorRepresentation = preservesVectorRepresentation
        self.templateRenderingIntent = templateRenderingIntent
    }
}

/// Exports SF Symbol style assets as Xcode Asset Catalog `.symbolset` bundles.
public enum SymbolsetExporter {
    /// Exports a converted symbol asset into `{name}.symbolset` at the given directory.
    public static func export(
        asset: SFSymbolAsset,
        options: SymbolsetExportOptions,
        to directory: URL
    ) throws -> URL {
        let sanitized = sanitize(options.symbolName)
        guard !sanitized.isEmpty else { throw SymbolsetExporterError.invalidSymbolName }

        let symbolsetURL = directory.appendingPathComponent("\(sanitized).symbolset", isDirectory: true)
        let fileManager = FileManager.default

        do {
            try fileManager.createDirectory(at: symbolsetURL, withIntermediateDirectories: true)
        } catch {
            throw SymbolsetExporterError.failedToCreateDirectory
        }

        let svgFilename = "\(sanitized).svg"
        let svgURL = symbolsetURL.appendingPathComponent(svgFilename)
        let svg = SVGExporter.exportSymbolSVG(asset: asset, name: sanitized)

        do {
            try svg.write(to: svgURL, atomically: true, encoding: .utf8)
            try writeContentsJSON(
                to: symbolsetURL.appendingPathComponent("Contents.json"),
                svgFilename: svgFilename,
                options: options
            )
        } catch {
            throw SymbolsetExporterError.failedToWriteFile
        }

        return symbolsetURL
    }

    /// Parses SVG, converts to SF Symbol style, and exports a `.symbolset` in one step.
    public static func export(
        document: SVGDocument,
        options: SymbolsetExportOptions,
        conversionOptions: SFSymbolConversionOptions = .default,
        to directory: URL
    ) throws -> URL {
        let asset = SFSymbolConverter.convert(document: document, options: conversionOptions)
        return try export(asset: asset, options: options, to: directory)
    }

    private static func sanitize(_ name: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let scalars = name.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
        return String(scalars)
            .replacingOccurrences(of: "--", with: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_"))
    }

    private static func writeContentsJSON(
        to url: URL,
        svgFilename: String,
        options: SymbolsetExportOptions
    ) throws {
        var properties: [String: Any] = [:]
        if options.preservesVectorRepresentation {
            properties["preserves-vector-representation"] = true
        }
        if options.templateRenderingIntent {
            properties["template-rendering-intent"] = "template"
        }

        var payload: [String: Any] = [
            "info": [
                "author": "SVGSymbolKit",
                "version": 1,
            ],
            "symbols": [
                [
                    "filename": svgFilename,
                    "idiom": "universal",
                ],
            ],
        ]

        if !properties.isEmpty {
            payload["properties"] = properties
        }

        let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: url, options: .atomic)
    }
}