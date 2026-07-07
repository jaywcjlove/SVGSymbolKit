import CoreGraphics

enum SVGStrokeRenderer {
    static func apply(_ style: SVGStrokeStyle, to context: CGContext) {
        context.setLineWidth(style.width)
        context.setLineCap(style.lineCap)
        context.setLineJoin(style.lineJoin)
        context.setMiterLimit(style.miterLimit)

        if style.dashPattern.isEmpty {
            context.setLineDash(phase: style.dashOffset, lengths: [])
        } else {
            context.setLineDash(phase: style.dashOffset, lengths: style.dashPattern)
        }
    }
}