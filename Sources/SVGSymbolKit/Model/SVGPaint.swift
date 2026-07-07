import CoreGraphics

/// A paint value used for fill or stroke.
public enum SVGPaint: Equatable, Sendable {
    case none
    case currentColor
    case color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)
    case hex(String)
    case url(String)
}

public extension SVGPaint {
    var cgColor: CGColor? {
        switch self {
        case .none, .url:
            return nil
        case .currentColor:
            return CGColor(red: 0, green: 0, blue: 0, alpha: 1)
        case let .color(red, green, blue, alpha):
            return CGColor(red: red, green: green, blue: blue, alpha: alpha)
        case let .hex(hex):
            return SVGColorParser.cgColor(fromHex: hex)
        }
    }

    /// Fragment identifier for `url(#id)` paints.
    var fragmentID: String? {
        guard case let .url(value) = self else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("#"), trimmed.count > 1 else { return nil }
        return String(trimmed.dropFirst())
    }

    var isGradientReference: Bool {
        fragmentID != nil
    }
}