import CoreGraphics
import Foundation

public enum SFSymbolTemplateRendererError: Error, LocalizedError {
    case noContent
    case invalidInsets

    public var errorDescription: String? {
        switch self {
        case .noContent:
            return "No valid SVG content found."
        case .invalidInsets:
            return "Invalid alignment insets."
        }
    }
}

/// Renders one or more SVG variants into Apple's SF Symbol template SVG format.
public struct SFSymbolRenderer {
    public var insets: SFSymbolInsets
    public var insetsUltralight: SFSymbolInsets
    public var insetsBlack: SFSymbolInsets
    public var scales: SFSymbolExportScales
    public var precision: Int
    public var attributionURL: String
    public var hiddenLayerIDs: Set<String>

    public init(
        insets: SFSymbolInsets = .init(),
        insetsUltralight: SFSymbolInsets? = nil,
        insetsBlack: SFSymbolInsets? = nil,
        scales: SFSymbolExportScales = .small,
        precision: Int = 3,
        attributionURL: String = "https://wangchujiang.com/#/app",
        hiddenLayerIDs: Set<String> = []
    ) {
        self.insets = insets
        self.insetsUltralight = insetsUltralight ?? insets
        self.insetsBlack = insetsBlack ?? insets
        self.scales = scales
        self.precision = precision
        self.attributionURL = attributionURL
        self.hiddenLayerIDs = hiddenLayerIDs
    }

    public func render(regular: URL, ultralight: URL?, black: URL?) throws -> String {
        let regularDocument = try SVGParser.parse(url: regular)
        let ultralightDocument = try ultralight.map { try SVGParser.parse(url: $0) }
        let blackDocument = try black.map { try SVGParser.parse(url: $0) }
        return try render(
            regular: regularDocument,
            ultralight: ultralightDocument,
            black: blackDocument
        )
    }

    public func render(
        regular: SVGDocument,
        ultralight: SVGDocument?,
        black: SVGDocument?
    ) throws -> String {
        let regularPaths = try extractPaths(from: regular)
        guard !regularPaths.isEmpty else {
            throw SFSymbolTemplateRendererError.noContent
        }

        var template = SFSymbolTemplateDocument.make(attributionURL: attributionURL)
        let enabledScales = SFSymbolTemplateScale.enabled(from: scales)

        let ultralightPaths = try ultralight.map { try extractPaths(from: $0) } ?? regularPaths
        let blackPaths = try black.map { try extractPaths(from: $0) } ?? regularPaths

        let placements: [(weight: SFSymbolTemplateWeight, paths: [SFSymbolTemplatePath], document: SVGDocument, insets: SFSymbolInsets)] = [
            (.ultralight, ultralightPaths, ultralight ?? regular, insetsUltralight),
            (.regular, regularPaths, regular, insets),
            (.black, blackPaths, black ?? regular, insetsBlack),
        ]

        for placement in placements {
            let scalingBounds = scalingBounds(
                document: placement.document,
                visiblePaths: placement.paths
            )
            let marginBounds = try makeMarginBounds(
                document: placement.document,
                artworkBounds: scalingBounds,
                insets: placement.insets
            )

            for scale in enabledScales {
                let slot = SFSymbolTemplateSlot(weight: placement.weight, scale: scale)
                template.place(
                    paths: placement.paths,
                    artwork: scalingBounds,
                    margin: marginBounds,
                    in: slot,
                    precision: precision
                )
            }
        }

        return template.xml(precision: precision, scales: scales)
    }

    private func extractPaths(from document: SVGDocument) throws -> [SFSymbolTemplatePath] {
        let paths = SVGOutlinedPathBuilder.makeIndividualPaths(
            from: document,
            hiddenLayerIDs: hiddenLayerIDs
        )
        guard !paths.isEmpty else { return [] }
        return paths.map { SFSymbolTemplatePath(className: nil, path: $0) }
    }

    /// Uses the full artwork bounds so hiding layers does not rescale or reposition survivors.
    private func scalingBounds(
        document: SVGDocument,
        visiblePaths: [SFSymbolTemplatePath]
    ) -> CGRect {
        let fullBounds = document.artworkBounds(hiddenLayerIDs: [])
        if !fullBounds.isNull, fullBounds.width > 0, fullBounds.height > 0 {
            return fullBounds
        }
        return visiblePaths.reduce(CGRect.null) { partial, item in
            partial.union(item.path.boundingBox)
        }
    }

    private func makeMarginBounds(
        document: SVGDocument,
        artworkBounds: CGRect,
        insets: SFSymbolInsets
    ) throws -> CGRect {
        let canvas = document.contentBounds
        let artwork = artworkBounds.isNull ? canvas : artworkBounds

        let width = Double(canvas.width)
        let height = Double(canvas.height)
        let top = insets.top ?? Double(artwork.minY - canvas.minY)
        let left = insets.left ?? Double(artwork.minX - canvas.minX)
        let bottom = insets.bottom ?? Double(canvas.maxY - artwork.maxY)
        let right = insets.right ?? Double(canvas.maxX - artwork.maxX)

        guard insets.isEmpty == false else {
            return artwork
        }

        let margin = CGRect(
            x: canvas.minX + CGFloat(left),
            y: canvas.minY + CGFloat(top),
            width: CGFloat(width - left - right),
            height: CGFloat(height - top - bottom)
        )

        guard margin.width > 0, margin.height > 0 else {
            throw SFSymbolTemplateRendererError.invalidInsets
        }

        return margin
    }
}

private struct SFSymbolTemplatePath {
    var className: String?
    var path: CGPath
}

private enum SFSymbolTemplateWeight {
    case ultralight
    case regular
    case black

    var columnCenterX: CGFloat {
        switch self {
        case .ultralight: 265
        case .regular: 465
        case .black: 665
        }
    }
}

private enum SFSymbolTemplateScale: CaseIterable {
    case small
    case medium
    case large

    static func enabled(from scales: SFSymbolExportScales) -> [SFSymbolTemplateScale] {
        allCases.filter { scale in
            switch scale {
            case .small: scales.contains(.small)
            case .medium: scales.contains(.medium)
            case .large: scales.contains(.large)
            }
        }
    }

    var suffix: String {
        switch self {
        case .small: "S"
        case .medium: "M"
        case .large: "L"
        }
    }

    var caplineY: CGFloat {
        switch self {
        case .small: 76
        case .medium: 276
        case .large: 476
        }
    }

    var destinationSize: CGSize {
        switch self {
        case .small: CGSize(width: 88, height: 70)
        case .medium: CGSize(width: 130, height: 70)
        case .large: CGSize(width: 185, height: 70)
        }
    }

    var marginGuideY: CGFloat {
        caplineY - 20
    }
}

private struct SFSymbolTemplateSlot: Hashable {
    var weight: SFSymbolTemplateWeight
    var scale: SFSymbolTemplateScale

    var groupID: String {
        "\(weightName)-\(scale.suffix)"
    }

    var leftMarginID: String {
        "left-margin-\(groupID)"
    }

    var rightMarginID: String {
        "right-margin-\(groupID)"
    }

    private var weightName: String {
        switch weight {
        case .ultralight: "Ultralight"
        case .regular: "Regular"
        case .black: "Black"
        }
    }

    var destinationBounds: CGRect {
        let size = scale.destinationSize
        let centerX = weight.columnCenterX
        return CGRect(
            x: centerX - size.width / 2,
            y: scale.caplineY,
            width: size.width,
            height: size.height
        )
    }

    var defaultLeftMarginX: CGFloat {
        destinationBounds.minX
    }

    var defaultRightMarginX: CGFloat {
        destinationBounds.maxX
    }
}

private struct SFSymbolTemplateDocument {
    var attributionURL: String
    var slotPaths: [SFSymbolTemplateSlot: [SFSymbolTemplatePath]] = [:]
    var leftMargins: [SFSymbolTemplateSlot: CGFloat] = [:]
    var rightMargins: [SFSymbolTemplateSlot: CGFloat] = [:]

    static func make(attributionURL: String) -> SFSymbolTemplateDocument {
        SFSymbolTemplateDocument(attributionURL: attributionURL)
    }

    mutating func place(
        paths: [SFSymbolTemplatePath],
        artwork: CGRect,
        margin: CGRect,
        in slot: SFSymbolTemplateSlot,
        precision: Int
    ) {
        let destination = slot.destinationBounds
        guard artwork.width > 0, artwork.height > 0, margin.width > 0, margin.height > 0 else {
            return
        }

        let fitScale = min(margin.width / artwork.width, margin.height / artwork.height)
        let fittedSize = CGSize(width: artwork.width * fitScale, height: artwork.height * fitScale)
        let fittedArtwork = CGRect(
            x: margin.midX - fittedSize.width / 2,
            y: margin.midY - fittedSize.height / 2,
            width: fittedSize.width,
            height: fittedSize.height
        )

        let artworkToMargin = fittingTransform(from: artwork, to: fittedArtwork)
        let marginToDestination = fittingTransform(from: margin, to: destination)
        var transform = artworkToMargin.concatenating(marginToDestination)

        let transformed = paths.map { item in
            var copy = item
            copy.path = item.path.copy(using: &transform) ?? item.path
            return copy
        }

        slotPaths[slot] = transformed

        let scaledWidth = fittedSize.width * marginToDestination.a
        let midX = destination.midX
        let halfWidth = scaledWidth / 2 + 10
        leftMargins[slot] = min(slot.defaultLeftMarginX, midX - halfWidth)
        rightMargins[slot] = max(slot.defaultRightMarginX, midX + halfWidth)
    }

    func xml(precision: Int, scales: SFSymbolExportScales) -> String {
        let enabledScales = SFSymbolTemplateScale.enabled(from: scales)
        let symbolGroups = symbolGroupElements(precision: precision, enabledScales: enabledScales)
        let marginGuides = marginGuideElements(precision: precision, enabledScales: enabledScales)

        return """
        <?xml version="1.0" encoding="UTF-8" standalone="no"?>
        <svg width="800" height="600" version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
            <g id="Notes" font-family="'LucidaGrande', 'Lucida Grande', sans-serif" font-weight="500" font-size="13px">
                  <rect x="0" y="0" width="800" height="600" fill="white"/>
                <g font-weight="500" font-size="13px">
                    <text x="18px" y="176px">Small</text>
                    <text x="18px" y="376px">Medium</text>
                    <text x="18px" y="576px">Large</text>
                </g>
                <g font-weight="300" font-size="9px">
                    <text x="250px" y="30px">Ultralight</text>
                    <text x="450px" y="30px">Regular</text>
                 <text x="650px" y="30px">Black</text>
                 <text id="template-version" fill="#505050" x="785.0" y="575.0" text-anchor="end">Template v.3.0</text>
                 <a href="\(attributionURL)">
                    <text fill="#505050" x="785.0" y="590.0" text-anchor="end">\(attributionURL)</text>
                 </a>
                </g>
            </g>

            <g id="Guides" stroke="rgb(39,170,225)" stroke-width="0.5px">
                <path id="Capline-S" d="M18,76 l800,0" />
                <path id="H-reference"
                    d="M85,145.755 L87.685,145.755 L113.369,79.287 L114.052002,79.287
                       L114.052002,76 L112.148,76 L85,145.755 Z
                       M95.693,121.536 L130.996,121.536 L130.263,119.313 L96.474,119.313 L95.693,121.536 Z
                       M139.14999,145.755 L141.787,145.755 L114.638,76 L113.466,76 L113.466,79.287 L139.14999,145.755 Z" stroke="none" />
                <path id="Baseline-S" d="M18,146 l800,0" />
        \(marginGuides.small)
                <path id="Capline-M" d="M18,276 l800,0" />
                <path id="Baseline-M" d="M18,346 l800,0" />
        \(marginGuides.medium)
                <path id="Capline-L" d="M18,476 l800,0" />
                <path id="Baseline-L" d="M18,546 l800,0" />
        \(marginGuides.large)
            </g>

            <g id="Symbols">
        \(symbolGroups)
            </g>
        </svg>
        """
    }

    private func symbolGroupElements(precision: Int, enabledScales: [SFSymbolTemplateScale]) -> String {
        let weights: [SFSymbolTemplateWeight] = [.ultralight, .regular, .black]
        return enabledScales.flatMap { scale in
            weights.map { weight in
                let slot = SFSymbolTemplateSlot(weight: weight, scale: scale)
                let paths = pathElements(for: slot, precision: precision)
                return """
                        <g id="\(slot.groupID)">
                \(paths)
                        </g>
                """
            }
        }
        .joined(separator: "\n")
    }

    private func marginGuideElements(
        precision: Int,
        enabledScales: [SFSymbolTemplateScale]
    ) -> (small: String, medium: String, large: String) {
        let weights: [SFSymbolTemplateWeight] = [.ultralight, .regular, .black]
        func guides(for scale: SFSymbolTemplateScale) -> String {
            guard enabledScales.contains(scale) else { return "" }
            return weights.map { weight in
                let slot = SFSymbolTemplateSlot(weight: weight, scale: scale)
                let left = format(leftMargins[slot] ?? slot.defaultLeftMarginX, precision: precision)
                let right = format(rightMargins[slot] ?? slot.defaultRightMarginX, precision: precision)
                let y = format(scale.marginGuideY, precision: precision)
                return """
                        <path id="\(slot.leftMarginID)" d="M\(left),\(y) l0,110" />
                        <path id="\(slot.rightMarginID)" d="M\(right),\(y) l0,110" />
                """
            }
            .joined()
        }

        return (
            small: guides(for: .small),
            medium: guides(for: .medium),
            large: guides(for: .large)
        )
    }

    private func pathElements(for slot: SFSymbolTemplateSlot, precision: Int) -> String {
        guard let paths = slotPaths[slot] else { return "" }
        return paths.map { path in
            let data = CGPathExporter.svgPathData(from: path.path, precision: precision)
            if let className = path.className, !className.isEmpty {
                return "<path class=\"\(className)\" d=\"\(data)\" fill=\"currentColor\"/>"
            }
            return "<path d=\"\(data)\" fill=\"currentColor\"/>"
        }
        .joined(separator: "\n        ")
    }
}

private func fittingTransform(from source: CGRect, to destination: CGRect) -> CGAffineTransform {
    guard source.width > 0, source.height > 0 else {
        return .identity
    }

    let scale = min(destination.width / source.width, destination.height / source.height)
    let tx = destination.midX - source.midX * scale
    let ty = destination.midY - source.midY * scale
    return CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: tx, ty: ty)
}

private func format(_ value: CGFloat, precision: Int) -> String {
    CGPathExporter.format(value, precision: precision)
}