import XCTest
@testable import SVGSymbolKit

final class ParserTests: XCTestCase {
    func testParseInlineStyleAttributes() throws {
        let svg = """
        <svg viewBox="0 0 24 24">
          <path style="fill: currentColor" d="M0 0 H24 V24 H0 Z"/>
          <circle style="fill:none;stroke:#000;stroke-width:2" cx="12" cy="12" r="8"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let path = SVGOutlinedPathBuilder.makePath(from: document)

        XCTAssertFalse(path.isEmpty)
        XCTAssertGreaterThan(path.boundingBox.width, 0)
    }

    func testParseSimpleRect() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
          <rect x="10" y="20" width="30" height="40" fill="#FF0000"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        XCTAssertEqual(document.viewBox, SVGViewBox(x: 0, y: 0, width: 100, height: 100))
        XCTAssertEqual(document.children.count, 1)
        XCTAssertEqual(document.children.first?.kind, .rect)
    }

    func testParsePathAndGroup() throws {
        let svg = """
        <svg viewBox="0 0 24 24">
          <g transform="translate(2 2)">
            <path d="M0 0 L10 0 L10 10 Z" fill="black"/>
            <circle cx="5" cy="5" r="2"/>
          </g>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        XCTAssertEqual(document.children.count, 1)
        guard case let .group(group) = document.children.first else {
            return XCTFail("Expected group element")
        }
        XCTAssertEqual(group.children.count, 2)
    }

    func testParsePolylineAndPolygon() throws {
        let svg = """
        <svg viewBox="0 0 10 10">
          <polyline points="0,0 5,5 10,0"/>
          <polygon points="1,8 4,9 7,8"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        XCTAssertEqual(document.children.count, 2)
        XCTAssertEqual(document.children[0].kind, .polyline)
        XCTAssertEqual(document.children[1].kind, .polygon)
    }

    func testPathDataParser() {
        let path = PathDataParser.parse("M0 0 L10 0 L10 10 Z")
        let bounds = path.boundingBox

        XCTAssertEqual(bounds.width, 10, accuracy: 0.01)
        XCTAssertEqual(bounds.height, 10, accuracy: 0.01)
    }
}