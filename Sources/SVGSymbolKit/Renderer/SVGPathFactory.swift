import CoreGraphics

enum SVGPathFactory {
    private static func polylinePath(points: [CGPoint], closed: Bool) -> CGPath {
        let builder = CGPathBuilder()
        guard let first = points.first else { return builder.makePath() }
        builder.move(to: first)
        for point in points.dropFirst() {
            builder.addLine(to: point)
        }
        if closed {
            builder.closeSubpath()
        }
        return builder.makePath()
    }

    static func path(for node: SVGNode) -> CGPath {
        switch node {
        case let .path(element):
            return PathDataParser.parse(element.d)

        case let .rect(element):
            let builder = CGPathBuilder()
            let cornerRadius = element.rx ?? element.ry ?? 0
            builder.addRect(
                CGRect(x: element.x, y: element.y, width: element.width, height: element.height),
                cornerRadius: cornerRadius
            )
            return builder.makePath()

        case let .circle(element):
            let builder = CGPathBuilder()
            builder.addEllipse(
                in: CGRect(
                    x: element.cx - element.r,
                    y: element.cy - element.r,
                    width: element.r * 2,
                    height: element.r * 2
                )
            )
            return builder.makePath()

        case let .ellipse(element):
            let builder = CGPathBuilder()
            builder.addEllipse(
                in: CGRect(
                    x: element.cx - element.rx,
                    y: element.cy - element.ry,
                    width: element.rx * 2,
                    height: element.ry * 2
                )
            )
            return builder.makePath()

        case let .line(element):
            let builder = CGPathBuilder()
            builder.move(to: CGPoint(x: element.x1, y: element.y1))
            builder.addLine(to: CGPoint(x: element.x2, y: element.y2))
            return builder.makePath()

        case let .polyline(element):
            return polylinePath(points: element.points, closed: false)

        case let .polygon(element):
            return polylinePath(points: element.points, closed: true)

        case let .group(element):
            let builder = CGPathBuilder()
            let inherited = element.attributes
            for child in element.children {
                let childNode = child.asNode
                let merged = childNode.attributes.merged(with: inherited)
                let childPath = path(for: childNode)
                let transform = merged.transform.affineTransform
                builder.addPath(childPath, transform: transform)
            }
            return builder.makePath()

        case .use:
            return CGPathBuilder().makePath()
        }
    }
}