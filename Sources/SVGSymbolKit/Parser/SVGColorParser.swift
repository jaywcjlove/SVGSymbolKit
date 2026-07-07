import CoreGraphics
import Foundation

enum SVGColorParser {
    static func cgColor(fromHex hex: String) -> CGColor? {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") {
            value.removeFirst()
        }

        guard !value.isEmpty else { return nil }

        if value.count == 3 {
            value = value.map { String(repeating: $0, count: 2) }.joined()
        }

        guard value.count == 6 || value.count == 8 else { return nil }

        var number: UInt64 = 0
        guard Scanner(string: value).scanHexInt64(&number) else { return nil }

        let hasAlpha = value.count == 8
        let alpha = hasAlpha ? CGFloat((number & 0xFF)) / 255 : 1
        let red = CGFloat((number >> (hasAlpha ? 24 : 16)) & 0xFF) / 255
        let green = CGFloat((number >> (hasAlpha ? 16 : 8)) & 0xFF) / 255
        let blue = CGFloat((number >> (hasAlpha ? 8 : 0)) & 0xFF) / 255

        return CGColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    static func paint(from value: String?) -> SVGPaint? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        switch trimmed {
        case "none":
            return SVGPaint.none
        case "currentcolor":
            return .currentColor
        case let hex where hex.hasPrefix("#"):
            return .hex(hex)
        case let rgb where rgb.hasPrefix("rgb"):
            return parseRGB(trimmed)
        case let url where url.hasPrefix("url("):
            return parseURL(trimmed)
        default:
            return .hex(trimmed)
        }
    }

    private static func parseURL(_ value: String) -> SVGPaint? {
        guard
            let start = value.firstIndex(of: "("),
            let end = value.lastIndex(of: ")"),
            start < end
        else { return nil }

        let reference = value[value.index(after: start)..<end]
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !reference.isEmpty else { return nil }
        return .url(reference)
    }

    private static func parseRGB(_ value: String) -> SVGPaint? {
        let numbers = value
            .replacingOccurrences(of: "rgba(", with: "")
            .replacingOccurrences(of: "rgb(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .split(separator: ",")
            .compactMap { part -> CGFloat? in
                let trimmed = part.trimmingCharacters(in: .whitespaces)
                if trimmed.hasSuffix("%") {
                    let percent = trimmed.dropLast()
                    guard let value = Double(percent) else { return nil }
                    return CGFloat(value / 100)
                }
                guard let value = Double(trimmed) else { return nil }
                return CGFloat(value > 1 ? value / 255 : value)
            }

        guard numbers.count == 3 || numbers.count == 4 else { return nil }
        let alpha = numbers.count == 4 ? numbers[3] : 1
        return .color(red: numbers[0], green: numbers[1], blue: numbers[2], alpha: alpha)
    }
}