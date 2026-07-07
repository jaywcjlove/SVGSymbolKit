import CoreGraphics

enum CGPathExporter {
    static func svgPathData(from path: CGPath) -> String {
        var commands: [String] = []
        path.applyWithBlock { element in
            switch element.pointee.type {
            case .moveToPoint:
                let point = element.pointee.points[0]
                commands.append("M\(format(point.x)) \(format(point.y))")
            case .addLineToPoint:
                let point = element.pointee.points[0]
                commands.append("L\(format(point.x)) \(format(point.y))")
            case .addQuadCurveToPoint:
                let control = element.pointee.points[0]
                let point = element.pointee.points[1]
                commands.append("Q\(format(control.x)) \(format(control.y)) \(format(point.x)) \(format(point.y))")
            case .addCurveToPoint:
                let control1 = element.pointee.points[0]
                let control2 = element.pointee.points[1]
                let point = element.pointee.points[2]
                commands.append(
                    "C\(format(control1.x)) \(format(control1.y)) \(format(control2.x)) \(format(control2.y)) \(format(point.x)) \(format(point.y))"
                )
            case .closeSubpath:
                commands.append("Z")
            @unknown default:
                break
            }
        }
        return commands.joined(separator: " ")
    }

    private static func format(_ value: CGFloat) -> String {
        String(format: "%.3f", value)
            .replacingOccurrences(of: ".000", with: "")
            .replacingOccurrences(of: "0+$", with: "", options: .regularExpression)
    }
}