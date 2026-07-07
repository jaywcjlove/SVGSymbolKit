import Foundation

final class SVGXMLParserDelegate: NSObject, XMLParserDelegate {
    enum ParserError: Error, LocalizedError {
        case missingRootSVGElement
        case unsupportedRootElement(String)

        var errorDescription: String? {
            switch self {
            case .missingRootSVGElement:
                return "The SVG document does not contain a root <svg> element."
            case let .unsupportedRootElement(name):
                return "Expected root <svg> element, found <\(name)>."
            }
        }
    }

    private struct Frame {
        var inheritedAttributes: SVGAttributes
        var children: [SVGNode]
    }

    private var stack: [Frame] = []
    private var document: SVGDocument?
    private var definitions: [String: SVGNode] = [:]
    private var gradients: [String: SVGGradient] = [:]
    private var gradientStack: [SVGGradientParserState] = []
    private var defsDepth = 0
    private var rootWidth: CGFloat?
    private var rootHeight: CGFloat?
    private var rootViewBox: SVGViewBox?

    func parse(data: Data) throws -> SVGDocument {
        stack.removeAll()
        document = nil
        definitions.removeAll()
        gradients.removeAll()
        gradientStack.removeAll()
        defsDepth = 0
        rootWidth = nil
        rootHeight = nil
        rootViewBox = nil

        let parser = XMLParser(data: data)
        parser.delegate = self

        guard parser.parse() else {
            throw parser.parserError ?? ParserError.missingRootSVGElement
        }

        guard let document else {
            throw ParserError.missingRootSVGElement
        }

        return document
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName: String?,
        attributes attributeDict: [String: String]
    ) {
        let localName = qualifiedName?.components(separatedBy: ":").last ?? elementName

        switch localName.lowercased() {
        case "lineargradient":
            startLinearGradient(attributeDict)
            return
        case "radialgradient":
            startRadialGradient(attributeDict)
            return
        case "stop":
            appendGradientStop(attributeDict)
            return
        default:
            break
        }

        let attributes = SVGAttributeParser.attributes(from: attributeDict)

        if stack.isEmpty {
            guard localName.lowercased() == "svg" else {
                parser.abortParsing()
                return
            }

            rootWidth = attributeDict["width"].flatMap(SVGAttributeParser.parseLength)
            rootHeight = attributeDict["height"].flatMap(SVGAttributeParser.parseLength)
            if let viewBoxValue = attributeDict["viewBox"] {
                rootViewBox = SVGViewBox.parse(viewBoxValue)
            }

            stack.append(Frame(inheritedAttributes: attributes, children: []))
            return
        }

        guard var current = stack.popLast() else { return }
        let merged = attributes.merged(with: current.inheritedAttributes)

        switch localName.lowercased() {
        case "defs":
            defsDepth += 1
            stack.append(current)
            return

        case "g":
            stack.append(current)
            stack.append(Frame(inheritedAttributes: merged, children: []))
            return

        case "use":
            let href = attributeDict["href"] ?? attributeDict["xlink:href"] ?? ""
            let x = attributeDict["x"].flatMap(SVGAttributeParser.parseLength) ?? 0
            let y = attributeDict["y"].flatMap(SVGAttributeParser.parseLength) ?? 0
            let width = attributeDict["width"].flatMap(SVGAttributeParser.parseLength)
            let height = attributeDict["height"].flatMap(SVGAttributeParser.parseLength)
            let use = SVGUseElement(attributes: merged, href: href, x: x, y: y, width: width, height: height)
            register(.use(use), id: merged.id, into: &current)

        case "path":
            guard let d = attributeDict["d"] else { break }
            register(.path(SVGPathElement(attributes: merged, d: d)), id: merged.id, into: &current)

        case "rect":
            let x = attributeDict["x"].flatMap(SVGAttributeParser.parseLength) ?? 0
            let y = attributeDict["y"].flatMap(SVGAttributeParser.parseLength) ?? 0
            guard
                let width = attributeDict["width"].flatMap(SVGAttributeParser.parseLength),
                let height = attributeDict["height"].flatMap(SVGAttributeParser.parseLength)
            else { break }
            let rx = attributeDict["rx"].flatMap(SVGAttributeParser.parseLength)
            let ry = attributeDict["ry"].flatMap(SVGAttributeParser.parseLength)
            register(
                .rect(SVGRectElement(attributes: merged, x: x, y: y, width: width, height: height, rx: rx, ry: ry)),
                id: merged.id,
                into: &current
            )

        case "circle":
            guard
                let cx = attributeDict["cx"].flatMap(SVGAttributeParser.parseLength),
                let cy = attributeDict["cy"].flatMap(SVGAttributeParser.parseLength),
                let r = attributeDict["r"].flatMap(SVGAttributeParser.parseLength)
            else { break }
            register(.circle(SVGCircleElement(attributes: merged, cx: cx, cy: cy, r: r)), id: merged.id, into: &current)

        case "ellipse":
            guard
                let cx = attributeDict["cx"].flatMap(SVGAttributeParser.parseLength),
                let cy = attributeDict["cy"].flatMap(SVGAttributeParser.parseLength),
                let rx = attributeDict["rx"].flatMap(SVGAttributeParser.parseLength),
                let ry = attributeDict["ry"].flatMap(SVGAttributeParser.parseLength)
            else { break }
            register(
                .ellipse(SVGEllipseElement(attributes: merged, cx: cx, cy: cy, rx: rx, ry: ry)),
                id: merged.id,
                into: &current
            )

        case "line":
            guard
                let x1 = attributeDict["x1"].flatMap(SVGAttributeParser.parseLength),
                let y1 = attributeDict["y1"].flatMap(SVGAttributeParser.parseLength),
                let x2 = attributeDict["x2"].flatMap(SVGAttributeParser.parseLength),
                let y2 = attributeDict["y2"].flatMap(SVGAttributeParser.parseLength)
            else { break }
            register(
                .line(SVGLineElement(attributes: merged, x1: x1, y1: y1, x2: x2, y2: y2)),
                id: merged.id,
                into: &current
            )

        case "polyline":
            let points = attributeDict["points"].map(SVGAttributeParser.parsePoints) ?? []
            register(.polyline(SVGPolylineElement(attributes: merged, points: points)), id: merged.id, into: &current)

        case "polygon":
            let points = attributeDict["points"].map(SVGAttributeParser.parsePoints) ?? []
            register(.polygon(SVGPolygonElement(attributes: merged, points: points)), id: merged.id, into: &current)

        default:
            break
        }

        stack.append(current)
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName: String?
    ) {
        let localName = qualifiedName?.components(separatedBy: ":").last ?? elementName

        switch localName.lowercased() {
        case "lineargradient", "radialgradient":
            finishGradient()
            return
        case "defs":
            defsDepth = max(0, defsDepth - 1)
            return
        default:
            break
        }

        if localName.lowercased() == "svg", stack.count == 1 {
            let root = stack.removeLast()
            document = SVGDocument(
                width: rootWidth,
                height: rootHeight,
                viewBox: rootViewBox,
                children: root.children,
                definitions: definitions,
                gradients: gradients,
                defaultAttributes: root.inheritedAttributes
            )
            return
        }

        guard localName.lowercased() == "g", stack.count >= 2 else { return }

        let groupFrame = stack.removeLast()
        guard var parent = stack.popLast() else { return }

        let group = SVGGroupElement(attributes: groupFrame.inheritedAttributes, children: groupFrame.children.map(\.element))
        register(.group(group), id: groupFrame.inheritedAttributes.id, into: &parent)
        stack.append(parent)
    }

    private func register(_ node: SVGNode, id: String?, into frame: inout Frame) {
        if let id {
            definitions[id] = node
        }
        if defsDepth == 0 {
            frame.children.append(node)
        }
    }

    private func startLinearGradient(_ attributeDict: [String: String]) {
        let units = SVGAttributeParser.parseGradientUnits(attributeDict["gradientUnits"])
        let transform = attributeDict["gradientTransform"].map(SVGTransformParser.parse) ?? .identity
        gradientStack.append(
            SVGGradientParserState(
                id: attributeDict["id"],
                kind: .linear(
                    x1: SVGAttributeParser.parseGradientCoordinate(attributeDict["x1"], defaultValue: 0),
                    y1: SVGAttributeParser.parseGradientCoordinate(attributeDict["y1"], defaultValue: 0),
                    x2: SVGAttributeParser.parseGradientCoordinate(attributeDict["x2"], defaultValue: 1),
                    y2: SVGAttributeParser.parseGradientCoordinate(attributeDict["y2"], defaultValue: 0),
                    units: units,
                    transform: transform
                ),
                stops: []
            )
        )
    }

    private func startRadialGradient(_ attributeDict: [String: String]) {
        let units = SVGAttributeParser.parseGradientUnits(attributeDict["gradientUnits"])
        let transform = attributeDict["gradientTransform"].map(SVGTransformParser.parse) ?? .identity
        gradientStack.append(
            SVGGradientParserState(
                id: attributeDict["id"],
                kind: .radial(
                    cx: SVGAttributeParser.parseGradientCoordinate(attributeDict["cx"], defaultValue: 0.5),
                    cy: SVGAttributeParser.parseGradientCoordinate(attributeDict["cy"], defaultValue: 0.5),
                    r: SVGAttributeParser.parseGradientCoordinate(attributeDict["r"], defaultValue: 0.5),
                    fx: attributeDict["fx"].map { SVGAttributeParser.parseGradientCoordinate($0) },
                    fy: attributeDict["fy"].map { SVGAttributeParser.parseGradientCoordinate($0) },
                    units: units,
                    transform: transform
                ),
                stops: []
            )
        )
    }

    private func appendGradientStop(_ attributeDict: [String: String]) {
        guard !gradientStack.isEmpty else { return }

        let offset = SVGAttributeParser.parseStopOffset(attributeDict["offset"])
        let color = SVGColorParser.paint(from: attributeDict["stop-color"]) ?? .currentColor
        let opacity = attributeDict["stop-opacity"].flatMap(Double.init).map { CGFloat($0) }
        gradientStack[gradientStack.count - 1].stops.append(
            SVGGradientStop(offset: offset, color: color, opacity: opacity)
        )
    }

    private func finishGradient() {
        guard let built = gradientStack.popLast(), let gradient = built.makeGradient() else { return }
        if let id = built.id {
            gradients[id] = gradient
        }
    }
}