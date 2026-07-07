import XCTest
@testable import SVGSymbolKit

final class StrokeStyleTests: XCTestCase {
    func testParseStrokeAttributes() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <line x1="10" y1="10" x2="90" y2="90"
                stroke="#111111"
                stroke-width="4"
                stroke-linecap="round"
                stroke-linejoin="bevel"
                stroke-miterlimit="8"
                stroke-dasharray="6 3"
                stroke-dashoffset="2"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        guard case let .line(line) = document.children.first else {
            return XCTFail("Expected line")
        }

        XCTAssertEqual(line.attributes.strokeWidth, 4)
        XCTAssertEqual(line.attributes.strokeLineCap, .round)
        XCTAssertEqual(line.attributes.strokeLineJoin, .bevel)
        XCTAssertEqual(line.attributes.strokeMiterLimit, 8)
        XCTAssertEqual(line.attributes.strokeDasharray, [6, 3])
        XCTAssertEqual(line.attributes.strokeDashoffset, 2)
    }

    func testResolvedStrokeStyle() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <rect x="20" y="20" width="60" height="60"
                fill="none"
                stroke="black"
                stroke-width="5"
                stroke-linecap="square"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        guard case let .rect(rect) = document.children.first else {
            return XCTFail("Expected rect")
        }

        let style = SVGStrokeStyle.resolved(from: rect.attributes)
        XCTAssertNotNil(style)
        XCTAssertEqual(style?.width, 5)
        XCTAssertEqual(style?.lineCap, .square)
    }

    func testRenderStrokedShape() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <rect x="20" y="20" width="60" height="60"
                fill="none"
                stroke="#000000"
                stroke-width="4"
                stroke-linecap="round"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let image = SVGRenderer(document: document).render(size: CGSize(width: 100, height: 100))
        XCTAssertNotNil(image)
    }
}