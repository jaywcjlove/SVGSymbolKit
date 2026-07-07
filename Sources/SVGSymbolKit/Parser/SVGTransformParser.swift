import CoreGraphics
import Foundation

enum SVGTransformParser {
    static func parse(_ value: String) -> SVGTransform {
        var operations: [SVGTransformOperation] = []
        let pattern = #"([a-zA-Z]+)\(([^)]*)\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return .identity
        }

        let range = NSRange(value.startIndex..<value.endIndex, in: value)
        let matches = regex.matches(in: value, range: range)

        for match in matches {
            guard
                let nameRange = Range(match.range(at: 1), in: value),
                let argsRange = Range(match.range(at: 2), in: value)
            else { continue }

            let name = String(value[nameRange]).lowercased()
            let args = parseNumbers(String(value[argsRange]))

            switch name {
            case "matrix" where args.count == 6:
                operations.append(.matrix(a: args[0], b: args[1], c: args[2], d: args[3], tx: args[4], ty: args[5]))
            case "translate":
                let x = args.first ?? 0
                let y = args.count > 1 ? args[1] : 0
                operations.append(.translate(x: x, y: y))
            case "scale":
                let x = args.first ?? 1
                let y = args.count > 1 ? args[1] : x
                operations.append(.scale(x: x, y: y))
            case "rotate":
                let angle = args.first ?? 0
                let cx = args.count > 1 ? args[1] : nil
                let cy = args.count > 2 ? args[2] : nil
                operations.append(.rotate(angle: angle, cx: cx, cy: cy))
            case "skewx" where args.count >= 1:
                operations.append(.skewX(angle: args[0]))
            case "skewy" where args.count >= 1:
                operations.append(.skewY(angle: args[0]))
            default:
                continue
            }
        }

        return SVGTransform(operations: operations)
    }

    private static func parseNumbers(_ value: String) -> [CGFloat] {
        value
            .replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .compactMap { Double($0) }
            .map { CGFloat($0) }
    }
}