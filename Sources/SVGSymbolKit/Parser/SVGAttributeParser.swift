import CoreGraphics

enum SVGAttributeParser {
    static func attributes(from attributeDict: [String: String]) -> SVGAttributes {
        var attributes = SVGAttributes.empty
        attributes.id = attributeDict["id"]

        if let style = attributeDict["style"] {
            applyInlineStyle(style, to: &attributes)
        }

        if let fill = attributeDict["fill"] {
            attributes.fill = SVGColorParser.paint(from: fill)
        }
        if let stroke = attributeDict["stroke"] {
            attributes.stroke = SVGColorParser.paint(from: stroke)
        }
        if let strokeWidth = attributeDict["stroke-width"].flatMap(parseLength) {
            attributes.strokeWidth = strokeWidth
        }
        if let lineCap = attributeDict["stroke-linecap"] {
            attributes.strokeLineCap = parseLineCap(lineCap)
        }
        if let lineJoin = attributeDict["stroke-linejoin"] {
            attributes.strokeLineJoin = parseLineJoin(lineJoin)
        }
        if let miterLimit = attributeDict["stroke-miterlimit"].flatMap(Double.init).map({ CGFloat($0) }) {
            attributes.strokeMiterLimit = miterLimit
        }
        if let dasharray = attributeDict["stroke-dasharray"] {
            attributes.strokeDasharray = parseDashArray(dasharray)
        }
        if let dashoffset = attributeDict["stroke-dashoffset"].flatMap(parseLength) {
            attributes.strokeDashoffset = dashoffset
        }
        if let opacity = attributeDict["opacity"].flatMap(Double.init).map({ CGFloat($0) }) {
            attributes.opacity = opacity
        }
        if let fillOpacity = attributeDict["fill-opacity"].flatMap(Double.init).map({ CGFloat($0) }) {
            attributes.fillOpacity = fillOpacity
        }
        if let strokeOpacity = attributeDict["stroke-opacity"].flatMap(Double.init).map({ CGFloat($0) }) {
            attributes.strokeOpacity = strokeOpacity
        }
        if let transform = attributeDict["transform"] {
            attributes.transform = SVGTransformParser.parse(transform)
        }

        return attributes
    }

    static func applyInlineStyle(_ style: String, to attributes: inout SVGAttributes) {
        for declaration in style.split(separator: ";") {
            let parts = declaration.split(separator: ":", maxSplits: 1)
            guard parts.count == 2 else { continue }

            let key = parts[0].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let value = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { continue }

            switch key {
            case "fill":
                attributes.fill = SVGColorParser.paint(from: value)
            case "stroke":
                attributes.stroke = SVGColorParser.paint(from: value)
            case "stroke-width":
                attributes.strokeWidth = parseLength(value)
            case "stroke-linecap":
                attributes.strokeLineCap = parseLineCap(value)
            case "stroke-linejoin":
                attributes.strokeLineJoin = parseLineJoin(value)
            case "stroke-miterlimit":
                attributes.strokeMiterLimit = CGFloat(Double(value) ?? 0)
            case "stroke-dasharray":
                attributes.strokeDasharray = parseDashArray(value)
            case "stroke-dashoffset":
                attributes.strokeDashoffset = parseLength(value)
            case "opacity":
                attributes.opacity = CGFloat(Double(value) ?? 1)
            case "fill-opacity":
                attributes.fillOpacity = CGFloat(Double(value) ?? 1)
            case "stroke-opacity":
                attributes.strokeOpacity = CGFloat(Double(value) ?? 1)
            default:
                break
            }
        }
    }

    static func parseLength(_ value: String) -> CGFloat? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let numberPart = trimmed.filter { ("0"..."9").contains($0) || $0 == "." || $0 == "-" }
        guard let number = Double(numberPart) else { return nil }
        return CGFloat(number)
    }

    static func parsePoints(_ value: String) -> [CGPoint] {
        let numbers = value
            .replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .compactMap { Double($0) }
            .map { CGFloat($0) }

        guard numbers.count >= 2 else { return [] }

        var points: [CGPoint] = []
        var index = 0
        while index + 1 < numbers.count {
            points.append(CGPoint(x: numbers[index], y: numbers[index + 1]))
            index += 2
        }
        return points
    }

    private static func parseLineCap(_ value: String) -> CGLineCap? {
        switch value.lowercased() {
        case "butt": return .butt
        case "round": return .round
        case "square": return .square
        default: return nil
        }
    }

    private static func parseLineJoin(_ value: String) -> CGLineJoin? {
        switch value.lowercased() {
        case "miter": return .miter
        case "round": return .round
        case "bevel": return .bevel
        default: return nil
        }
    }

    static func parseGradientCoordinate(_ value: String?, defaultValue: CGFloat = 0) -> CGFloat {
        guard let value else { return defaultValue }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasSuffix("%") {
            let number = trimmed.dropLast()
            return CGFloat(Double(number) ?? 0) / 100
        }
        return parseLength(trimmed) ?? defaultValue
    }

    static func parseGradientUnits(_ value: String?) -> SVGGradientUnits {
        guard let value else { return .objectBoundingBox }
        return value == "userSpaceOnUse" ? .userSpaceOnUse : .objectBoundingBox
    }

    static func parseStopOffset(_ value: String?) -> CGFloat {
        guard let value else { return 0 }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasSuffix("%") {
            return CGFloat(Double(trimmed.dropLast()) ?? 0) / 100
        }
        return CGFloat(Double(trimmed) ?? 0)
    }

    private static func parseDashArray(_ value: String) -> [CGFloat]? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed == "none" { return [] }

        let numbers = trimmed
            .replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .compactMap { parseLength(String($0)) }

        return numbers.isEmpty ? nil : numbers
    }
}