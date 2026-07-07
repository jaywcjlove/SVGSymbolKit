import CoreGraphics

struct SVGRenderContext {
    var inheritedAttributes: SVGAttributes

    init(inheritedAttributes: SVGAttributes = .empty) {
        self.inheritedAttributes = inheritedAttributes
    }

    func merging(_ attributes: SVGAttributes) -> SVGRenderContext {
        SVGRenderContext(inheritedAttributes: attributes.merged(with: inheritedAttributes))
    }
}