import XCTest
@testable import SVGSymbolKit

final class SFSymbolConverterTests: XCTestCase {
    func testConvertNormalizesToCanvas() throws {
        let svg = """
        <svg viewBox="0 0 20 20">
          <rect x="2" y="2" width="16" height="16"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let asset = SFSymbolConverter.convert(document: document)

        XCTAssertEqual(asset.canvasSize, CGSize(width: 100, height: 100))
        XCTAssertEqual(asset.viewBox.width, 100)
        XCTAssertEqual(asset.viewBox.height, 100)

        let bounds = asset.path.boundingBox
        XCTAssertGreaterThan(bounds.width, 0)
        XCTAssertGreaterThan(bounds.height, 0)
        XCTAssertLessThanOrEqual(bounds.maxX, 100.5)
        XCTAssertLessThanOrEqual(bounds.maxY, 100.5)
    }

    func testExportSymbolSVG() throws {
        let svg = """
        <svg viewBox="0 0 10 10">
          <path d="M0 0 L10 0 L10 10 Z"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let asset = SFSymbolConverter.convert(document: document)
        let exported = SVGExporter.exportSymbolSVG(asset: asset, name: "triangle")

        XCTAssertTrue(exported.contains("<svg"))
        XCTAssertTrue(exported.contains("viewBox=\"0 0 100 100\""))
        XCTAssertTrue(exported.contains("<path"))
    }
}