extension SVGElement {
    var asNode: SVGNode {
        switch kind {
        case .path:
            guard let path = self as? SVGPathElement else { return .group(SVGGroupElement()) }
            return .path(path)
        case .rect:
            guard let rect = self as? SVGRectElement else { return .group(SVGGroupElement()) }
            return .rect(rect)
        case .circle:
            guard let circle = self as? SVGCircleElement else { return .group(SVGGroupElement()) }
            return .circle(circle)
        case .ellipse:
            guard let ellipse = self as? SVGEllipseElement else { return .group(SVGGroupElement()) }
            return .ellipse(ellipse)
        case .line:
            guard let line = self as? SVGLineElement else { return .group(SVGGroupElement()) }
            return .line(line)
        case .polyline:
            guard let polyline = self as? SVGPolylineElement else { return .group(SVGGroupElement()) }
            return .polyline(polyline)
        case .polygon:
            guard let polygon = self as? SVGPolygonElement else { return .group(SVGGroupElement()) }
            return .polygon(polygon)
        case .use:
            guard let use = self as? SVGUseElement else { return .group(SVGGroupElement()) }
            return .use(use)
        case .group, .svg:
            guard let group = self as? SVGGroupElement else { return .group(SVGGroupElement()) }
            return .group(group)
        }
    }
}