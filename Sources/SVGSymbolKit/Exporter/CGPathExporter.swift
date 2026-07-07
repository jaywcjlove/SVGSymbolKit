import CoreGraphics

enum CGPathExporter {
    static func svgPathData(from path: CGPath, precision: Int = 3) -> String {
        var commands: [String] = []
        path.applyWithBlock { element in
            switch element.pointee.type {
            case .moveToPoint:
                let point = element.pointee.points[0]
                commands.append("M\(format(point.x, precision: precision)) \(format(point.y, precision: precision))")
            case .addLineToPoint:
                let point = element.pointee.points[0]
                commands.append("L\(format(point.x, precision: precision)) \(format(point.y, precision: precision))")
            case .addQuadCurveToPoint:
                let control = element.pointee.points[0]
                let point = element.pointee.points[1]
                commands.append(
                    "Q\(format(control.x, precision: precision)) \(format(control.y, precision: precision)) \(format(point.x, precision: precision)) \(format(point.y, precision: precision))"
                )
            case .addCurveToPoint:
                let control1 = element.pointee.points[0]
                let control2 = element.pointee.points[1]
                let point = element.pointee.points[2]
                commands.append(
                    "C\(format(control1.x, precision: precision)) \(format(control1.y, precision: precision)) \(format(control2.x, precision: precision)) \(format(control2.y, precision: precision)) \(format(point.x, precision: precision)) \(format(point.y, precision: precision))"
                )
            case .closeSubpath:
                commands.append("Z")
            @unknown default:
                break
            }
        }
        return commands.joined(separator: " ")
    }

    static func format(_ value: CGFloat, precision: Int = 3) -> String {
        let capped = max(0, precision)
        let formatted = String(format: "%.\(capped)f", value)
        if capped == 0 { return formatted }

        var trimmed = formatted
        while trimmed.contains(".") && (trimmed.hasSuffix("0") || trimmed.hasSuffix(".")) {
            if trimmed.hasSuffix(".") {
                trimmed.removeLast()
                break
            }
            trimmed.removeLast()
        }
        return trimmed
    }
}