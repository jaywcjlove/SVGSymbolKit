import XCTest
@testable import SVGSymbolKit

final class UseResolverTests: XCTestCase {
    func testParseDefsAndUse() throws {
        let svg = """
        <svg viewBox="0 0 20 20">
          <defs>
            <rect id="tile" x="0" y="0" width="4" height="4"/>
          </defs>
          <use href="#tile" x="8" y="8"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        XCTAssertEqual(document.definitions.count, 1)
        XCTAssertNotNil(document.definitions["tile"])
        XCTAssertEqual(document.children.count, 1)
        XCTAssertEqual(document.children.first?.kind, .use)
    }

    func testResolveUsePlacement() throws {
        let svg = """
        <svg viewBox="0 0 20 20">
          <defs>
            <rect id="tile" x="0" y="0" width="4" height="4"/>
          </defs>
          <use href="#tile" x="8" y="8"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let resolved = document.resolved()
        let renderer = SVGRenderer(document: resolved, resolveReferences: false)
        let bounds = renderer.cgPath.boundingBox

        XCTAssertEqual(bounds.minX, 8, accuracy: 0.01)
        XCTAssertEqual(bounds.minY, 8, accuracy: 0.01)
        XCTAssertEqual(bounds.width, 4, accuracy: 0.01)
        XCTAssertEqual(bounds.height, 4, accuracy: 0.01)
    }
}