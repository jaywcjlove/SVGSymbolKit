import Foundation

/// Symbol scales to include in an exported SF Symbol template SVG.
public struct SFSymbolExportScales: OptionSet, Sendable, Hashable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let small = SFSymbolExportScales(rawValue: 1 << 0)
    public static let medium = SFSymbolExportScales(rawValue: 1 << 1)
    public static let large = SFSymbolExportScales(rawValue: 1 << 2)
}