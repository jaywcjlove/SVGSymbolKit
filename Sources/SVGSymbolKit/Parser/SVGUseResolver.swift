import CoreGraphics

/// Expands `<use>` nodes by cloning referenced definitions.
enum SVGUseResolver {
    static func resolve(document: SVGDocument) -> SVGDocument {
        var copy = document
        copy.children = resolve(nodes: document.children, definitions: document.definitions)
        return copy
    }

    static func resolve(nodes: [SVGNode], definitions: [String: SVGNode]) -> [SVGNode] {
        nodes.flatMap { resolve(node: $0, definitions: definitions) }
    }

    static func resolve(node: SVGNode, definitions: [String: SVGNode]) -> [SVGNode] {
        switch node {
        case let .use(use):
            guard
                let fragmentID = use.fragmentID,
                let referenced = definitions[fragmentID]
            else { return [] }

            let resolved = applyUseTransform(use, to: referenced, definitions: definitions)
            return resolve(node: resolved, definitions: definitions)

        case let .group(group):
            let children = resolve(
                nodes: group.children.map(\.asNode),
                definitions: definitions
            )
            guard !children.isEmpty else { return [] }
            return [.group(SVGGroupElement(attributes: group.attributes, children: children.map(\.element)))]

        default:
            return [node]
        }
    }

    private static func applyUseTransform(
        _ use: SVGUseElement,
        to referenced: SVGNode,
        definitions: [String: SVGNode]
    ) -> SVGNode {
        var placement = SVGTransform(operations: [.translate(x: use.x, y: use.y)])
        placement = placement.concatenating(use.attributes.transform)
        placement = placement.concatenating(referenced.attributes.transform)

        var merged = referenced.attributes.merged(with: use.attributes)
        merged.transform = placement

        return referenced.mapAttributes(merged)
    }
}

private extension SVGNode {
    func mapAttributes(_ attributes: SVGAttributes) -> SVGNode {
        switch self {
        case let .path(element):
            return .path(SVGPathElement(attributes: attributes, d: element.d))
        case let .rect(element):
            return .rect(SVGRectElement(
                attributes: attributes,
                x: element.x,
                y: element.y,
                width: element.width,
                height: element.height,
                rx: element.rx,
                ry: element.ry
            ))
        case let .circle(element):
            return .circle(SVGCircleElement(attributes: attributes, cx: element.cx, cy: element.cy, r: element.r))
        case let .ellipse(element):
            return .ellipse(SVGEllipseElement(
                attributes: attributes,
                cx: element.cx,
                cy: element.cy,
                rx: element.rx,
                ry: element.ry
            ))
        case let .line(element):
            return .line(SVGLineElement(
                attributes: attributes,
                x1: element.x1,
                y1: element.y1,
                x2: element.x2,
                y2: element.y2
            ))
        case let .polyline(element):
            return .polyline(SVGPolylineElement(attributes: attributes, points: element.points))
        case let .polygon(element):
            return .polygon(SVGPolygonElement(attributes: attributes, points: element.points))
        case let .group(element):
            return .group(SVGGroupElement(attributes: attributes, children: element.children))
        case let .use(element):
            return .use(SVGUseElement(
                attributes: attributes,
                href: element.href,
                x: element.x,
                y: element.y,
                width: element.width,
                height: element.height
            ))
        }
    }
}