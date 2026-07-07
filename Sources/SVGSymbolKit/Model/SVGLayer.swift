import Foundation

/// A toggleable layer entry extracted from an SVG document tree.
public struct SVGLayer: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var kind: SVGElementKind
    public var depth: Int
    public var isGroup: Bool

    public init(id: String, name: String, kind: SVGElementKind, depth: Int, isGroup: Bool) {
        self.id = id
        self.name = name
        self.kind = kind
        self.depth = depth
        self.isGroup = isGroup
    }
}

/// Builds layer metadata and visibility helpers for SVG documents.
public enum SVGLayerTreeBuilder {
    public static func layers(from document: SVGDocument) -> [SVGLayer] {
        var result: [SVGLayer] = []
        collectLayers(from: document.resolved().children, depth: 0, path: "", into: &result)
        return result
    }

    public static func isHidden(layerID: String, hiddenLayerIDs: Set<String>) -> Bool {
        if hiddenLayerIDs.contains(layerID) {
            return true
        }
        return hiddenLayerIDs.contains { ancestor in
            layerID != ancestor && layerID.hasPrefix("\(ancestor).")
        }
    }

    /// Returns hidden layer IDs that isolate a single layer branch for preview.
    public static func hiddenLayerIDsForIsolation(
        selectedLayerID: String,
        allLayers: [SVGLayer]
    ) -> Set<String> {
        let allIDs = Set(allLayers.map(\.id))
        var visible = Set<String>()
        var current: String? = selectedLayerID
        while let layerID = current {
            visible.insert(layerID)
            current = parentID(of: layerID)
        }
        return allIDs.subtracting(visible)
    }

    private static func parentID(of layerID: String) -> String? {
        guard let lastDot = layerID.lastIndex(of: ".") else { return nil }
        return String(layerID[..<lastDot])
    }

    private static func collectLayers(
        from nodes: [SVGNode],
        depth: Int,
        path: String,
        into result: inout [SVGLayer]
    ) {
        for (index, node) in nodes.enumerated() {
            let layerID = path.isEmpty ? "\(index)" : "\(path).\(index)"

            if case let .group(group) = node {
                guard !group.children.isEmpty else { continue }
                collectLayers(
                    from: group.children.map(\.asNode),
                    depth: depth,
                    path: layerID,
                    into: &result
                )
                continue
            }

            result.append(
                SVGLayer(
                    id: layerID,
                    name: layerName(for: node, fallbackID: layerID),
                    kind: node.kind,
                    depth: depth,
                    isGroup: false
                )
            )
        }
    }

    private static func layerName(for node: SVGNode, fallbackID: String) -> String {
        if let id = node.attributes.id, !id.isEmpty {
            return id
        }
        switch node.kind {
        case .group: return "Group"
        case .path: return "Path"
        case .rect: return "Rectangle"
        case .circle: return "Circle"
        case .ellipse: return "Ellipse"
        case .line: return "Line"
        case .polyline: return "Polyline"
        case .polygon: return "Polygon"
        case .use: return "Use"
        case .svg: return "SVG"
        }
    }
}