import XCTest
@testable import SVGSymbolKit

final class GradientTests: XCTestCase {
    func testParseLinearGradient() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <defs>
            <linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="0%">
              <stop offset="0%" stop-color="#FF0000"/>
              <stop offset="100%" stop-color="#0000FF"/>
            </linearGradient>
          </defs>
          <rect x="10" y="10" width="80" height="80" fill="url(#grad)"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        XCTAssertEqual(document.gradients.count, 1)
        guard let gradient = document.gradients["grad"] else {
            return XCTFail("Expected gradient")
        }

        guard case let .linear(linear) = gradient else {
            return XCTFail("Expected linear gradient")
        }

        XCTAssertEqual(linear.stops.count, 2)
        XCTAssertEqual(linear.x1, 0, accuracy: 0.01)
        XCTAssertEqual(linear.x2, 1, accuracy: 0.01)
    }

    func testParseRadialGradient() throws {
        let svg = """
        <svg viewBox="0 0 20 20">
          <defs>
            <radialGradient id="rg" cx="50%" cy="50%" r="50%">
              <stop offset="0" stop-color="white"/>
              <stop offset="1" stop-color="black"/>
            </radialGradient>
          </defs>
          <circle cx="10" cy="10" r="8" fill="url(#rg)"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)

        guard case .radial = document.gradients["rg"] else {
            return XCTFail("Expected radial gradient")
        }
    }

    func testRenderLinearGradientImage() throws {
        let svg = """
        <svg viewBox="0 0 100 100">
          <defs>
            <linearGradient id="grad" x1="0" y1="0" x2="1" y2="0">
              <stop offset="0" stop-color="#FF0000"/>
              <stop offset="1" stop-color="#0000FF"/>
            </linearGradient>
          </defs>
          <rect x="0" y="0" width="100" height="100" fill="url(#grad)"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let renderer = SVGRenderer(document: document)
        let image = renderer.render(size: CGSize(width: 100, height: 100))

        XCTAssertNotNil(image)
    }
}