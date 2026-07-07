import Foundation

public enum SVGParserError: Error, LocalizedError {
    case invalidStringEncoding
    case emptyInput

    public var errorDescription: String? {
        switch self {
        case .invalidStringEncoding:
            return "The SVG string could not be encoded as UTF-8 data."
        case .emptyInput:
            return "The SVG input is empty."
        }
    }
}

/// Parses SVG XML into a structured `SVGDocument` model.
public enum SVGParser {
    public static func parse(string: String) throws -> SVGDocument {
        guard !string.isEmpty else { throw SVGParserError.emptyInput }
        guard let data = string.data(using: .utf8) else { throw SVGParserError.invalidStringEncoding }
        return try parse(data: data)
    }

    public static func parse(data: Data) throws -> SVGDocument {
        guard !data.isEmpty else { throw SVGParserError.emptyInput }
        let delegate = SVGXMLParserDelegate()
        return try delegate.parse(data: data)
    }

    public static func parse(url: URL) throws -> SVGDocument {
        let data = try Data(contentsOf: url)
        return try parse(data: data)
    }
}