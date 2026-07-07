import XCTest
@testable import SVGSymbolKit

final class SVGLayerTests: XCTestCase {
    func testLayersFromGroupedPaths() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <g id="outer">
            <path id="box" d="M10 10 H30 V30 H10 Z"/>
            <path id="dot" d="M60 50 m -10 0 a 10 10 0 1 0 20 0 a 10 10 0 1 0 -20 0"/>
          </g>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)

        XCTAssertEqual(layers.count, 2)
        XCTAssertEqual(layers[0].name, "box")
        XCTAssertEqual(layers[1].name, "dot")
        XCTAssertEqual(layers[0].kind, .path)
        XCTAssertEqual(layers[1].kind, .path)
        XCTAssertEqual(layers[0].depth, 0)
        XCTAssertEqual(layers[1].depth, 0)
    }

    func testMixedShapeElementsAreIncluded() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <rect id="box" x="10" y="10" width="20" height="20"/>
          <circle id="dot" cx="60" cy="60" r="10"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)

        XCTAssertEqual(layers.count, 2)
        XCTAssertEqual(layers[0].name, "box")
        XCTAssertEqual(layers[0].kind, .rect)
        XCTAssertEqual(layers[1].name, "dot")
        XCTAssertEqual(layers[1].kind, .circle)
    }

    func testSinglePathWithMultipleSubpathsIsOneLayer() throws {
        let svg = """
        <svg viewBox="0 0 32 32">
          <path d="M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325zM31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16C.5 7.437 7.438.5 16 .5S31.5 7.438 31.5 16zm-8.006-2.325a5.428 5.428 0 0 0-5.425-5.425h-7.494v15.5h3.1V19.1h4.394a5.428 5.428 0 0 0 5.425-5.425z"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)

        XCTAssertEqual(layers.count, 1)
        XCTAssertEqual(layers[0].kind, .path)
    }

    func testLayersFromSiblingPaths() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" height="1em" width="1em">
          <path d="M20 2H8c-1.103 0-2 .897-2 2v12c0 1.103.897 2 2 2h12c1.103 0 2-.897 2-2V4c0-1.103-.897-2-2-2zM8 16V4h12l.002 12H8z"/>
          <path d="M4 8H2v12c0 1.103.897 2 2 2h12v-2H4V8zm11-2h-2v3h-3v2h3v3h2v-3h3V9h-3z"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)

        XCTAssertEqual(layers.count, 2)
        XCTAssertEqual(layers[0].kind, .path)
        XCTAssertEqual(layers[1].kind, .path)
        XCTAssertEqual(layers[0].id, "0")
        XCTAssertEqual(layers[1].id, "1")
    }

    func testHiddenLayerHidesDescendants() {
        XCTAssertTrue(SVGLayerTreeBuilder.isHidden(layerID: "0.1", hiddenLayerIDs: ["0"]))
        XCTAssertFalse(SVGLayerTreeBuilder.isHidden(layerID: "0", hiddenLayerIDs: ["0.1"]))
    }

    func testOutlinedPathBuilderRespectsHiddenLayers() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <path id="visible" d="M0 0 H40 V40 H0 Z"/>
          <path id="hidden" d="M50 50 H90 V90 H50 Z"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)
        let hiddenID = layers.first(where: { $0.name == "hidden" })!.id

        let fullPath = SVGOutlinedPathBuilder.makePath(from: document)
        let filteredPath = SVGOutlinedPathBuilder.makePath(from: document, hiddenLayerIDs: [hiddenID])

        XCTAssertGreaterThan(fullPath.boundingBox.width, filteredPath.boundingBox.width)
    }

    func testIsolationPreviewHidesSiblingBranches() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <g id="group">
            <path id="left" d="M0 0 H20 V20 H0 Z"/>
            <path id="right" d="M50 50 H70 V70 H50 Z"/>
          </g>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let layers = SVGLayerTreeBuilder.layers(from: document)
        let leftID = layers.first(where: { $0.name == "left" })!.id

        let hidden = SVGLayerTreeBuilder.hiddenLayerIDsForIsolation(
            selectedLayerID: leftID,
            allLayers: layers
        )

        XCTAssertTrue(hidden.contains(where: { layers.first(where: { $0.name == "right" })?.id == $0 }))
        XCTAssertFalse(hidden.contains(leftID))
    }
}