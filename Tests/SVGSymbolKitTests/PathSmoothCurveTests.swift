import XCTest
@testable import SVGSymbolKit

final class PathSmoothCurveTests: XCTestCase {
    func testSmoothQuadraticCurve() {
        let path = PathDataParser.parse("M0 0 Q0 10 10 10 T20 0")
        let bounds = path.boundingBox

        XCTAssertGreaterThan(bounds.width, 10)
        XCTAssertGreaterThan(bounds.height, 0)
    }

    func testSmoothCubicCurve() {
        let path = PathDataParser.parse("M0 0 C0 10 10 10 10 10 S20 0 20 0")
        let bounds = path.boundingBox

        XCTAssertEqual(bounds.width, 20, accuracy: 0.01)
        XCTAssertGreaterThan(bounds.height, 0)
    }
}