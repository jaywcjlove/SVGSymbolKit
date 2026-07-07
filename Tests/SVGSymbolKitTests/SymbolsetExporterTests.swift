import XCTest
@testable import SVGSymbolKit

final class SymbolsetExporterTests: XCTestCase {
    func testExportSymbolsetBundle() throws {
        let svg = """
        <svg viewBox="0 0 10 10">
          <path d="M0 0 L10 0 L10 10 Z"/>
        </svg>
        """

        let document = try SVGParser.parse(string: svg)
        let tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("SVGSymbolKitTests-\(UUID().uuidString)", isDirectory: true)

        let symbolsetURL = try SymbolsetExporter.export(
            document: document,
            options: SymbolsetExportOptions(symbolName: "triangle"),
            to: tempDirectory
        )

        let contentsURL = symbolsetURL.appendingPathComponent("Contents.json")
        let svgURL = symbolsetURL.appendingPathComponent("triangle.svg")

        XCTAssertTrue(FileManager.default.fileExists(atPath: symbolsetURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: contentsURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: svgURL.path))

        let contents = try String(contentsOf: contentsURL, encoding: .utf8)
        XCTAssertTrue(contents.contains("triangle.svg"))
        XCTAssertTrue(contents.contains("template-rendering-intent"))

        let exportedSVG = try String(contentsOf: svgURL, encoding: .utf8)
        XCTAssertTrue(exportedSVG.contains("fill=\"currentColor\""))

        try? FileManager.default.removeItem(at: tempDirectory)
    }
}