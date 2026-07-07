import SwiftUI

/// SwiftUI view that renders a converted SF Symbol style asset.
public struct SVGSymbolImage: View {
    public let asset: SFSymbolAsset

    public init(asset: SFSymbolAsset) {
        self.asset = asset
    }

    public init(document: SVGDocument, options: SFSymbolConversionOptions = .default) {
        self.asset = SFSymbolConverter.convert(document: document, options: options)
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = resolvedSize(in: proxy.size)
            Path(asset.path)
                .fill(Color.primary)
                .frame(width: size.width, height: size.height)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func resolvedSize(in container: CGSize) -> CGSize {
        let side = min(container.width, container.height)
        guard side > 0 else { return asset.canvasSize }
        let scale = side / asset.canvasSize.width
        return CGSize(width: asset.canvasSize.width * scale, height: asset.canvasSize.height * scale)
    }
}