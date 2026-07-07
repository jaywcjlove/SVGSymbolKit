import Foundation

/// Alignment insets used when placing SVG artwork into the SF Symbol template grid.
public struct SFSymbolInsets: Equatable, Sendable {
    public var top: Double?
    public var left: Double?
    public var bottom: Double?
    public var right: Double?

    public init(
        top: Double? = nil,
        left: Double? = nil,
        bottom: Double? = nil,
        right: Double? = nil
    ) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }

    public var isEmpty: Bool {
        top == nil && left == nil && bottom == nil && right == nil
    }
}