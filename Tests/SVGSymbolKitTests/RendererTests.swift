import XCTest
@testable import SVGSymbolKit

final class RendererTests: XCTestCase {
    func testRenderCGPath() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <rect x="10" y="10" width="80" height="80"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let renderer = SVGRenderer(document: document)
        let path = renderer.cgPath
        let bounds = path.boundingBox

        XCTAssertEqual(bounds.width, 80, accuracy: 0.01)
        XCTAssertEqual(bounds.height, 80, accuracy: 0.01)
    }

    func testRenderPlatformImage() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <circle cx="50" cy="50" r="40"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let renderer = SVGRenderer(document: document)
        let image = renderer.render(size: CGSize(width: 100, height: 100))

        XCTAssertNotNil(image)
    }

    func testRenderStrokedArtworkFitting() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <circle cx="50" cy="50" r="30" fill="none" stroke="black" stroke-width="4"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let renderer = SVGRenderer(document: document, fitting: .artwork)
        let image = renderer.render(size: CGSize(width: 100, height: 100))

        XCTAssertNotNil(image)
        XCTAssertGreaterThan(renderer.cgPath.boundingBox.width, 0)
    }
}