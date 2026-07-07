import CoreGraphics

enum SVGGradientRenderer {
    static func draw(
        _ gradient: SVGGradient,
        in context: CGContext,
        boundingRect: CGRect
    ) {
        guard let (colors, locations) = colorComponents(from: gradient.stops) else { return }
        guard colors.count >= 8 else {
            if colors.count >= 4 {
                context.setFillColor(CGColor(
                    red: colors[0],
                    green: colors[1],
                    blue: colors[2],
                    alpha: colors[3]
                ))
                context.fill(boundingRect)
            }
            return
        }

        switch gradient {
        case let .linear(linear):
            let start = mappedPoint(
                x: linear.x1,
                y: linear.y1,
                units: linear.units,
                boundingRect: boundingRect,
                transform: linear.transform
            )
            let end = mappedPoint(
                x: linear.x2,
                y: linear.y2,
                units: linear.units,
                boundingRect: boundingRect,
                transform: linear.transform
            )
            guard let cgGradient = CGGradient(
                colorSpace: CGColorSpaceCreateDeviceRGB(),
                colorComponents: colors,
                locations: locations,
                count: colors.count / 4
            ) else { return }

            context.drawLinearGradient(
                cgGradient,
                start: start,
                end: end,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )

        case let .radial(radial):
            let center = mappedPoint(
                x: radial.cx,
                y: radial.cy,
                units: radial.units,
                boundingRect: boundingRect,
                transform: radial.transform
            )
            let radius = mappedRadius(
                radial.r,
                units: radial.units,
                boundingRect: boundingRect,
                transform: radial.transform
            )
            guard
                radius > 0,
                let cgGradient = CGGradient(
                    colorSpace: CGColorSpaceCreateDeviceRGB(),
                    colorComponents: colors,
                    locations: locations,
                    count: colors.count / 4
                )
            else { return }

            context.drawRadialGradient(
                cgGradient,
                startCenter: center,
                startRadius: 0,
                endCenter: center,
                endRadius: radius,
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
        }
    }

    private static func colorComponents(from stops: [SVGGradientStop]) -> ([CGFloat], [CGFloat])? {
        let sorted = stops.sorted { $0.offset < $1.offset }
        guard !sorted.isEmpty else { return nil }

        var colors: [CGFloat] = []
        var locations: [CGFloat] = []

        for stop in sorted {
            guard let color = SVGPaintResolver.cgColor(for: stop.color, opacity: 1, stopOpacity: stop.opacity),
                  let components = color.components,
                  components.count >= 3
            else { continue }

            let alpha = components.count > 3 ? components[3] : 1
            colors.append(contentsOf: [components[0], components[1], components[2], alpha * (stop.opacity ?? 1)])
            locations.append(max(0, min(1, stop.offset)))
        }

        guard !colors.isEmpty else { return nil }
        return (colors, locations)
    }

    private static func mappedPoint(
        x: CGFloat,
        y: CGFloat,
        units: SVGGradientUnits,
        boundingRect: CGRect,
        transform: SVGTransform
    ) -> CGPoint {
        let point: CGPoint
        switch units {
        case .objectBoundingBox:
            point = CGPoint(
                x: boundingRect.minX + x * boundingRect.width,
                y: boundingRect.minY + y * boundingRect.height
            )
        case .userSpaceOnUse:
            point = CGPoint(x: x, y: y)
        }
        return point.applying(transform.affineTransform)
    }

    private static func mappedRadius(
        _ value: CGFloat,
        units: SVGGradientUnits,
        boundingRect: CGRect,
        transform: SVGTransform
    ) -> CGFloat {
        let radius: CGFloat
        switch units {
        case .objectBoundingBox:
            radius = value * max(boundingRect.width, boundingRect.height)
        case .userSpaceOnUse:
            radius = value
        }

        let scale = hypot(transform.affineTransform.a, transform.affineTransform.c)
        return radius * max(scale, 1)
    }
}