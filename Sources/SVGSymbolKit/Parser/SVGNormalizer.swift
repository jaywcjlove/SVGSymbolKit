import Foundation

/// Normalizes SVG source text for caching and export.
public enum SVGNormalizer {
    public static func normalize(
        url: URL,
        defaultWidth: String = "1em",
        defaultHeight: String = "1em"
    ) throws -> String {
        let original = try String(contentsOf: url, encoding: .utf8)
        return try normalize(string: original, defaultWidth: defaultWidth, defaultHeight: defaultHeight)
    }

    public static func normalize(
        string: String,
        defaultWidth: String = "1em",
        defaultHeight: String = "1em"
    ) throws -> String {
        _ = try SVGParser.parse(string: string)
        return injectMissingDimensions(
            into: string,
            defaultWidth: defaultWidth,
            defaultHeight: defaultHeight
        )
    }

    private static func injectMissingDimensions(
        into svg: String,
        defaultWidth: String,
        defaultHeight: String
    ) -> String {
        guard let openTagRange = svg.range(of: "<svg", options: .caseInsensitive) else {
            return svg
        }

        let startIndex = openTagRange.lowerBound
        guard let closeTagRange = svg[startIndex...].range(of: ">") else {
            return svg
        }

        let tag = String(svg[startIndex..<closeTagRange.upperBound])
        var updatedTag = tag

        if let svgNameRange = updatedTag.range(of: "<svg", options: .caseInsensitive) {
            var insertIndex = svgNameRange.upperBound
            if !updatedTag.contains("width=") {
                updatedTag.insert(contentsOf: " width=\"\(defaultWidth)\"", at: insertIndex)
                insertIndex = updatedTag.index(insertIndex, offsetBy: " width=\"\(defaultWidth)\"".count)
            }
            if !updatedTag.contains("height=") {
                updatedTag.insert(contentsOf: " height=\"\(defaultHeight)\"", at: insertIndex)
            }
        }

        guard updatedTag != tag else { return svg }

        var result = svg
        result.replaceSubrange(startIndex..<closeTagRange.upperBound, with: updatedTag)
        return result
    }
}