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
            } else if character == "." && currentNumber.contains(".") {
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
        let sinRotation = sin(rotation)
        let cosRotation = cos(rotation)
        let dx = (start.x - end.x) / 2
        let dy = (start.y - end.y) / 2
        let distance = hypot(dx, dy)
        if distance < 1e-6 {
            builder.addLine(to: end)
            return
        }

        let x1Prime = cosRotation * dx + sinRotation * dy
        let y1Prime = -sinRotation * dx + cosRotation * dy
        var scale = (x1Prime * x1Prime) / (rx * rx) + (y1Prime * y1Prime) / (ry * ry)
        if scale > 1 {
            scale = sqrt(scale)
            rx *= scale
            ry *= scale
        }

        var coefficientNumerator = rx * rx * ry * ry - rx * rx * y1Prime * y1Prime - ry * ry * x1Prime * x1Prime
        coefficientNumerator = max(0, coefficientNumerator)
        let coefficientDenominator = rx * rx * y1Prime * y1Prime + ry * ry * x1Prime * x1Prime
        var coefficient = coefficientDenominator > 0 ? sqrt(coefficientNumerator / coefficientDenominator) : 0
        if largeArc == sweep {
            coefficient = -coefficient
        }

        let centerPrimeX = coefficient * rx * y1Prime / ry
        let centerPrimeY = coefficient * -ry * x1Prime / rx
        let centerX = (start.x + end.x) / 2 + cosRotation * centerPrimeX - sinRotation * centerPrimeY
        let centerY = (start.y + end.y) / 2 + sinRotation * centerPrimeX + cosRotation * centerPrimeY

        let unitStartX = (x1Prime - centerPrimeX) / rx
        let unitStartY = (y1Prime - centerPrimeY) / ry
        let unitEndX = (-x1Prime - centerPrimeX) / rx
        let unitEndY = (-y1Prime - centerPrimeY) / ry

        var startAngle = atan2(unitStartY, unitStartX)
        var deltaAngle = vectorAngle(fromX: unitStartX, fromY: unitStartY, toX: unitEndX, toY: unitEndY)
        if !sweep && deltaAngle > 0 {
            deltaAngle -= 2 * .pi
        } else if sweep && deltaAngle < 0 {
            deltaAngle += 2 * .pi
        }

        let transform = (
            a: cosRotation, b: sinRotation,
            c: -sinRotation, d: cosRotation,
            tx: centerX, ty: centerY
        )

        let segmentCount = max(1, Int(floor(abs(deltaAngle) / (.pi / 2)) + 1))
        let halfDelta = (deltaAngle / CGFloat(segmentCount)) / 2
        let handleScale: CGFloat
        if abs(halfDelta) < 1e-3 {
            handleScale = abs(4 / 3 * halfDelta * 0.5)
        } else {
            handleScale = abs(4 / 3 * (1 - cos(halfDelta)) / sin(halfDelta))
        }
        let signedHandleScale = deltaAngle < 0 ? -handleScale : handleScale

        var previousPoint: CGPoint?
        var previousTangent = CGPoint.zero

        for index in 0...segmentCount {
            let angle = startAngle + deltaAngle * (CGFloat(index) / CGFloat(segmentCount))
            let cosine = cos(angle)
            let sine = sin(angle)
            let point = applyArcTransform(
                x: cosine * rx,
                y: sine * ry,
                transform: transform
            )
            let tangent = applyArcTransform(
                x: -sine * rx * signedHandleScale,
                y: cosine * ry * signedHandleScale,
                transform: (a: transform.a, b: transform.b, c: transform.c, d: transform.d, tx: 0, ty: 0)
            )

            if let previousPoint {
                builder.addCurve(
                    to: point,
                    control1: CGPoint(x: previousPoint.x + previousTangent.x, y: previousPoint.y + previousTangent.y),
                    control2: CGPoint(x: point.x - tangent.x, y: point.y - tangent.y)
                )
            }

            previousPoint = point
            previousTangent = tangent
        }
    }

    private static func vectorAngle(fromX: CGFloat, fromY: CGFloat, toX: CGFloat, toY: CGFloat) -> CGFloat {
        let dot = fromX * toX + fromY * toY
        let determinant = fromX * toY - fromY * toX
        let length = hypot(fromX, fromY) * hypot(toX, toY)
        guard length > 0 else { return 0 }
        return atan2(determinant, dot)
    }

    private static func applyArcTransform(
        x: CGFloat,
        y: CGFloat,
        transform: (a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat)
    ) -> CGPoint {
        CGPoint(
            x: x * transform.a + y * transform.c + transform.tx,
            y: x * transform.b + y * transform.d + transform.ty
        )
    }
}