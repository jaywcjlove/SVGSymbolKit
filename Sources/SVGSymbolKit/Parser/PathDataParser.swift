import CoreGraphics

/// Parses SVG path `d` attribute commands into Core Graphics paths.
public enum PathDataParser {
    public static func parse(_ pathData: String) -> CGPath {
        let tokens = tokenize(pathData)
        let builder = CGPathBuilder()
        var currentPoint = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastControlPoint: CGPoint?
        var lastCommand: String?
        var index = 0

        while index < tokens.count {
            guard case let .command(command) = tokens[index] else {
                index += 1
                continue
            }
            index += 1

            switch command {
            case "M":
                guard let point = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint) else { break }
                currentPoint = point
                subpathStart = point
                lastControlPoint = nil
                builder.move(to: point)
                while let linePoint = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint) {
                    builder.addLine(to: linePoint)
                    currentPoint = linePoint
                }
                lastCommand = command

            case "m":
                guard let point = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint) else { break }
                currentPoint = point
                subpathStart = point
                lastControlPoint = nil
                builder.move(to: point)
                while let linePoint = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint) {
                    builder.addLine(to: linePoint)
                    currentPoint = linePoint
                }
                lastCommand = command

            case "L":
                while let point = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint) {
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "l":
                while let point = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint) {
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "H":
                while let x = readNumber(tokens: tokens, index: &index) {
                    let point = CGPoint(x: x, y: currentPoint.y)
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "h":
                while let dx = readNumber(tokens: tokens, index: &index) {
                    let point = CGPoint(x: currentPoint.x + dx, y: currentPoint.y)
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "V":
                while let y = readNumber(tokens: tokens, index: &index) {
                    let point = CGPoint(x: currentPoint.x, y: y)
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "v":
                while let dy = readNumber(tokens: tokens, index: &index) {
                    let point = CGPoint(x: currentPoint.x, y: currentPoint.y + dy)
                    builder.addLine(to: point)
                    currentPoint = point
                }
                lastControlPoint = nil
                lastCommand = command

            case "C":
                while
                    let control1 = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint),
                    let control2 = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint)
                {
                    builder.addCurve(to: end, control1: control1, control2: control2)
                    currentPoint = end
                    lastControlPoint = control2
                }
                lastCommand = command

            case "c":
                while
                    let control1 = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint),
                    let control2 = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint)
                {
                    builder.addCurve(to: end, control1: control1, control2: control2)
                    currentPoint = end
                    lastControlPoint = control2
                }
                lastCommand = command

            case "S":
                while
                    let control2 = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint)
                {
                    let control1 = smoothCubicControlPoint(current: currentPoint, last: lastControlPoint, lastCommand: lastCommand)
                    builder.addCurve(to: end, control1: control1, control2: control2)
                    currentPoint = end
                    lastControlPoint = control2
                }
                lastCommand = command

            case "s":
                while
                    let control2 = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint)
                {
                    let control1 = smoothCubicControlPoint(current: currentPoint, last: lastControlPoint, lastCommand: lastCommand)
                    builder.addCurve(to: end, control1: control1, control2: control2)
                    currentPoint = end
                    lastControlPoint = control2
                }
                lastCommand = command

            case "Q":
                while
                    let control = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint)
                {
                    builder.addQuadCurve(to: end, control: control)
                    currentPoint = end
                    lastControlPoint = control
                }
                lastCommand = command

            case "q":
                while
                    let control = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint),
                    let end = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint)
                {
                    builder.addQuadCurve(to: end, control: control)
                    currentPoint = end
                    lastControlPoint = control
                }
                lastCommand = command

            case "T":
                while let end = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint) {
                    let control = smoothQuadControlPoint(current: currentPoint, last: lastControlPoint, lastCommand: lastCommand)
                    builder.addQuadCurve(to: end, control: control)
                    currentPoint = end
                    lastControlPoint = control
                }
                lastCommand = command

            case "t":
                while let end = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint) {
                    let control = smoothQuadControlPoint(current: currentPoint, last: lastControlPoint, lastCommand: lastCommand)
                    builder.addQuadCurve(to: end, control: control)
                    currentPoint = end
                    lastControlPoint = control
                }
                lastCommand = command

            case "A":
                while
                    let rx = readNumber(tokens: tokens, index: &index),
                    let ry = readNumber(tokens: tokens, index: &index),
                    let rotation = readNumber(tokens: tokens, index: &index),
                    let largeArc = readNumber(tokens: tokens, index: &index),
                    let sweep = readNumber(tokens: tokens, index: &index),
                    let end = readPoint(tokens: tokens, index: &index, relative: false, current: currentPoint)
                {
                    addArc(
                        builder: builder,
                        from: currentPoint,
                        to: end,
                        radius: CGSize(width: rx, height: ry),
                        xAxisRotation: rotation,
                        largeArc: largeArc != 0,
                        sweep: sweep != 0
                    )
                    currentPoint = end
                    lastControlPoint = nil
                }
                lastCommand = command

            case "a":
                while
                    let rx = readNumber(tokens: tokens, index: &index),
                    let ry = readNumber(tokens: tokens, index: &index),
                    let rotation = readNumber(tokens: tokens, index: &index),
                    let largeArc = readNumber(tokens: tokens, index: &index),
                    let sweep = readNumber(tokens: tokens, index: &index),
                    let end = readPoint(tokens: tokens, index: &index, relative: true, current: currentPoint)
                {
                    addArc(
                        builder: builder,
                        from: currentPoint,
                        to: end,
                        radius: CGSize(width: rx, height: ry),
                        xAxisRotation: rotation,
                        largeArc: largeArc != 0,
                        sweep: sweep != 0
                    )
                    currentPoint = end
                    lastControlPoint = nil
                }
                lastCommand = command

            case "Z", "z":
                builder.closeSubpath()
                currentPoint = subpathStart
                lastControlPoint = nil
                lastCommand = command

            default:
                break
            }
        }

        return builder.makePath()
    }

    private enum Token {
        case command(String)
        case number(CGFloat)
    }

    private static func tokenize(_ pathData: String) -> [Token] {
        var tokens: [Token] = []
        var currentNumber = ""

        func flushNumber() {
            guard !currentNumber.isEmpty, let value = Double(currentNumber) else { return }
            tokens.append(.number(CGFloat(value)))
            currentNumber = ""
        }

        for character in pathData {
            if character.isLetter {
                flushNumber()
                tokens.append(.command(String(character)))
            } else if character == "-" && !currentNumber.isEmpty {
                flushNumber()
                currentNumber.append(character)
            } else if character == "," || character.isWhitespace {
                flushNumber()
            } else if "0123456789.eE+-".contains(character) {
                currentNumber.append(character)
            }
        }
        flushNumber()
        return tokens
    }

    private static func smoothCubicControlPoint(
        current: CGPoint,
        last: CGPoint?,
        lastCommand: String?
    ) -> CGPoint {
        guard let last, let lastCommand, ["C", "c", "S", "s"].contains(lastCommand) else {
            return current
        }
        return CGPoint(x: current.x + (current.x - last.x), y: current.y + (current.y - last.y))
    }

    private static func smoothQuadControlPoint(
        current: CGPoint,
        last: CGPoint?,
        lastCommand: String?
    ) -> CGPoint {
        guard let last, let lastCommand, ["Q", "q", "T", "t"].contains(lastCommand) else {
            return current
        }
        return CGPoint(x: current.x + (current.x - last.x), y: current.y + (current.y - last.y))
    }

    private static func readNumber(tokens: [Token], index: inout Int) -> CGFloat? {
        guard index < tokens.count, case let .number(value) = tokens[index] else { return nil }
        index += 1
        return value
    }

    private static func readPoint(
        tokens: [Token],
        index: inout Int,
        relative: Bool,
        current: CGPoint
    ) -> CGPoint? {
        guard
            let x = readNumber(tokens: tokens, index: &index),
            let y = readNumber(tokens: tokens, index: &index)
        else { return nil }

        if relative {
            return CGPoint(x: current.x + x, y: current.y + y)
        }
        return CGPoint(x: x, y: y)
    }

    private static func addArc(
        builder: CGPathBuilder,
        from start: CGPoint,
        to end: CGPoint,
        radius: CGSize,
        xAxisRotation: CGFloat,
        largeArc: Bool,
        sweep: Bool
    ) {
        guard start != end else { return }

        var rx = abs(radius.width)
        var ry = abs(radius.height)
        if rx == 0 || ry == 0 {
            builder.addLine(to: end)
            return
        }

        let rotation = xAxisRotation * .pi / 180
        let dx = (start.x - end.x) / 2
        let dy = (start.y - end.y) / 2
        let x1 = cos(rotation) * dx + sin(rotation) * dy
        let y1 = -sin(rotation) * dx + cos(rotation) * dy

        let radiiCheck = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
        if radiiCheck > 1 {
            let scale = sqrt(radiiCheck)
            rx *= scale
            ry *= scale
        }

        let rxSq = rx * rx
        let rySq = ry * ry
        let x1Sq = x1 * x1
        let y1Sq = y1 * y1
        var numerator = rxSq * rySq - rxSq * y1Sq - rySq * x1Sq
        numerator = max(0, numerator)
        let denominator = rxSq * y1Sq + rySq * x1Sq
        var coefficient = sqrt(numerator / denominator)
        if largeArc == sweep {
            coefficient = -coefficient
        }

        let cxPrime = coefficient * ((rx * y1) / ry)
        let cyPrime = coefficient * (-(ry * x1) / rx)
        let centerX = cos(rotation) * cxPrime - sin(rotation) * cyPrime + (start.x + end.x) / 2
        let centerY = sin(rotation) * cxPrime + cos(rotation) * cyPrime + (start.y + end.y) / 2

        func angleBetween(_ point: CGPoint) -> CGFloat {
            let vector = CGPoint(x: (point.x - centerX) / rx, y: (point.y - centerY) / ry)
            let rotated = CGPoint(
                x: cos(rotation) * vector.x + sin(rotation) * vector.y,
                y: -sin(rotation) * vector.x + cos(rotation) * vector.y
            )
            return atan2(rotated.y, rotated.x)
        }

        let startAngle = angleBetween(start)
        let endAngle = angleBetween(end)
        var delta = endAngle - startAngle
        if sweep && delta < 0 { delta += 2 * .pi }
        if !sweep && delta > 0 { delta -= 2 * .pi }

        let segments = max(1, Int(ceil(abs(delta) / (.pi / 2))))
        let segmentAngle = delta / CGFloat(segments)
        var current = startAngle

        for _ in 0..<segments {
            let next = current + segmentAngle
            let startPoint = CGPoint(
                x: centerX + rx * cos(rotation) * cos(current) - ry * sin(rotation) * sin(current),
                y: centerY + rx * sin(rotation) * cos(current) + ry * cos(rotation) * sin(current)
            )
            let endPoint = CGPoint(
                x: centerX + rx * cos(rotation) * cos(next) - ry * sin(rotation) * sin(next),
                y: centerY + rx * sin(rotation) * cos(next) + ry * cos(rotation) * sin(next)
            )
            let controlDistance = (4 / 3) * tan(segmentAngle / 4)
            let control1 = CGPoint(
                x: startPoint.x - controlDistance * rx * sin(rotation) * sin(current) - controlDistance * ry * cos(rotation) * cos(current),
                y: startPoint.y + controlDistance * rx * cos(rotation) * sin(current) - controlDistance * ry * sin(rotation) * cos(current)
            )
            let control2 = CGPoint(
                x: endPoint.x + controlDistance * rx * sin(rotation) * sin(next) + controlDistance * ry * cos(rotation) * cos(next),
                y: endPoint.y - controlDistance * rx * cos(rotation) * sin(next) + controlDistance * ry * sin(rotation) * cos(next)
            )
            builder.addCurve(to: endPoint, control1: control1, control2: control2)
            current = next
        }
    }
}