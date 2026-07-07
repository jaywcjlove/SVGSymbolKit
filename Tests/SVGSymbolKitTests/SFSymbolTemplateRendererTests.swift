import XCTest
@testable import SVGSymbolKit

final class SFSymbolTemplateRendererTests: XCTestCase {
    func testRenderTemplateFromSimpleSVG() throws {
        let svg = """
        <svg width="64" height="64" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
          <rect x="8" y="8" width="48" height="48" fill="black"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "regular.svg", contents: svg)
        let output = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)

        XCTAssertTrue(output.contains("id=\"Regular-S\""))
        XCTAssertTrue(output.contains("id=\"Ultralight-S\""))
        XCTAssertTrue(output.contains("id=\"Black-S\""))
        XCTAssertTrue(output.contains("fill=\"currentColor\""))
        XCTAssertTrue(output.contains("https://wangchujiang.com/#/app"))
    }

    func testRenderTemplateWithInsets() throws {
        let svg = """
        <svg width="100" height="100" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
          <circle cx="50" cy="50" r="30" fill="black"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "circle.svg", contents: svg)
        let renderer = SFSymbolRenderer(
            insets: SFSymbolInsets(top: 10, left: 10, bottom: 10, right: 10)
        )
        let output = try renderer.render(regular: url, ultralight: nil, black: nil)

        XCTAssertTrue(output.contains("left-margin-Regular-S"))
        XCTAssertTrue(output.contains("<path d="))
    }

    func testRenderTemplateIncludesMediumAndLargeWhenRequested() throws {
        let svg = """
        <svg width="64" height="64" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
          <rect x="8" y="8" width="48" height="48" fill="black"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "scales.svg", contents: svg)
        let renderer = SFSymbolRenderer(scales: [.small, .medium, .large])
        let output = try renderer.render(regular: url, ultralight: nil, black: nil)

        XCTAssertTrue(output.contains("id=\"Regular-S\""))
        XCTAssertTrue(output.contains("id=\"Regular-M\""))
        XCTAssertTrue(output.contains("id=\"Regular-L\""))
        XCTAssertTrue(output.contains("id=\"left-margin-Regular-M\""))
        XCTAssertTrue(output.contains("id=\"left-margin-Regular-L\""))
    }

    func testRenderTemplatePreservesIndividualPaths() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">
          <path d="M20 2H8c-1.103 0-2 .897-2 2v12c0 1.103.897 2 2 2h12c1.103 0 2-.897 2-2V4c0-1.103-.897-2-2-2zM8 16V4h12l.002 12H8z"/>
          <path d="M4 8H2v12c0 1.103.897 2 2 2h12v-2H4V8zm11-2h-2v3h-3v2h3v3h2v-3h3V9h-3z"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "dual-path.svg", contents: svg)
        let output = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)

        let regularSection = try XCTUnwrap(output.range(of: "<g id=\"Regular-S\">"))
        let nextGroup = output.range(of: "</g>", range: regularSection.upperBound..<output.endIndex)
        let regularContent = String(output[regularSection.lowerBound..<(nextGroup?.lowerBound ?? output.endIndex)])

        XCTAssertEqual(regularContent.components(separatedBy: "<path ").count - 1, 2)
    }

    func testMultiLayerExportWithZeroInsetsMatchesArtworkScale() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" height="1em" width="1em">
          <path d="M20 2H8c-1.103 0-2 .897-2 2v12c0 1.103.897 2 2 2h12c1.103 0 2-.897 2-2V4c0-1.103-.897-2-2-2zM8 16V4h12l.002 12H8z"/>
          <path d="M4 8H2v12c0 1.103.897 2 2 2h12v-2H4V8zm11-2h-2v3h-3v2h3v3h2v-3h3V9h-3z"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "dual-path-zero-insets.svg", contents: svg)
        let autoOutput = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)
        let zeroOutput = try SFSymbolRenderer(
            insets: SFSymbolInsets(top: 0, left: 0, bottom: 0, right: 0)
        ).render(regular: url, ultralight: nil, black: nil)

        let autoBounds = try XCTUnwrap(regularGroupBounds(from: autoOutput))
        let zeroBounds = try XCTUnwrap(regularGroupBounds(from: zeroOutput))

        XCTAssertGreaterThan(zeroBounds.width, 60)
        XCTAssertGreaterThan(zeroBounds.height, 50)
        XCTAssertEqual(zeroBounds.width, autoBounds.width, accuracy: 0.5)
        XCTAssertEqual(zeroBounds.height, autoBounds.height, accuracy: 0.5)
    }

    func testHiddenLayerDoesNotRescaleVisiblePaths() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">
          <path d="M20 2H8c-1.103 0-2 .897-2 2v12c0 1.103.897 2 2 2h12c1.103 0 2-.897 2-2V4c0-1.103-.897-2-2-2zM8 16V4h12l.002 12H8z"/>
          <path d="M4 8H2v12c0 1.103.897 2 2 2h12v-2H4V8zm11-2h-2v3h-3v2h3v3h2v-3h3V9h-3z"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "dual-path-hidden.svg", contents: svg)
        let fullOutput = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)
        let hiddenOutput = try SFSymbolRenderer(hiddenLayerIDs: ["1"]).render(
            regular: url,
            ultralight: nil,
            black: nil
        )

        let fullBounds = try XCTUnwrap(firstPathBounds(from: fullOutput))
        let hiddenBounds = try XCTUnwrap(firstPathBounds(from: hiddenOutput))
        let hiddenPathCount = try XCTUnwrap(pathCount(in: hiddenOutput))

        XCTAssertEqual(hiddenPathCount, 1)
        XCTAssertEqual(hiddenBounds.minX, fullBounds.minX, accuracy: 0.5)
        XCTAssertEqual(hiddenBounds.minY, fullBounds.minY, accuracy: 0.5)
        XCTAssertEqual(hiddenBounds.width, fullBounds.width, accuracy: 0.5)
        XCTAssertEqual(hiddenBounds.height, fullBounds.height, accuracy: 0.5)
    }

    func testMultiLayerExportUsesArtworkBoundsForScale() throws {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">
          <path d="M20 2H8c-1.103 0-2 .897-2 2v12c0 1.103.897 2 2 2h12c1.103 0 2-.897 2-2V4c0-1.103-.897-2-2-2zM8 16V4h12l.002 12H8z"/>
          <path d="M4 8H2v12c0 1.103.897 2 2 2h12v-2H4V8zm11-2h-2v3h-3v2h3v3h2v-3h3V9h-3z"/>
        </svg>
        """

        let url = try writeTemporarySVG(named: "dual-path-scale.svg", contents: svg)
        let output = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)
        let bounds = try XCTUnwrap(regularGroupBounds(from: output))

        XCTAssertGreaterThan(bounds.width, 60)
        XCTAssertGreaterThan(bounds.height, 50)
    }

    private func firstPathBounds(from template: String) throws -> CGRect {
        let section = try regularGroupSection(from: template)
        guard let pathRange = section.range(of: "d=\"") else {
            throw NSError(domain: "test", code: 3)
        }
        let start = pathRange.upperBound
        guard let end = section[start...].firstIndex(of: "\"") else {
            throw NSError(domain: "test", code: 4)
        }
        return PathDataParser.parse(String(section[start..<end])).boundingBox
    }

    private func pathCount(in template: String) throws -> Int {
        let section = try regularGroupSection(from: template)
        return section.components(separatedBy: "<path ").count - 1
    }

    private func regularGroupSection(from template: String) throws -> String {
        guard let groupRange = template.range(of: "<g id=\"Regular-S\">") else {
            throw NSError(domain: "test", code: 1)
        }
        let nextGroup = template.range(of: "</g>", range: groupRange.upperBound..<template.endIndex)
        return String(template[groupRange.lowerBound..<(nextGroup?.lowerBound ?? template.endIndex)])
    }

    private func regularGroupBounds(from template: String) throws -> CGRect {
        let section = try regularGroupSection(from: template)

        var bounds = CGRect.null
        var searchRange = section.startIndex..<section.endIndex
        while let pathRange = section.range(of: "d=\"", range: searchRange) {
            let start = pathRange.upperBound
            guard let end = section[start...].firstIndex(of: "\"") else { break }
            let pathData = String(section[start..<end])
            bounds = bounds.union(PathDataParser.parse(pathData).boundingBox)
            searchRange = end..<section.endIndex
        }

        guard !bounds.isNull else {
            throw NSError(domain: "test", code: 2)
        }
        return bounds
    }

    func testNormalizeAddsMissingDimensions() throws {
        let svg = """
        <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
          <path d="M0 0 H24 V24 H0 Z"/>
        </svg>
        """

        let normalized = try SVGNormalizer.normalize(string: svg)
        XCTAssertTrue(normalized.contains("width=\"1em\""))
        XCTAssertTrue(normalized.contains("height=\"1em\""))
    }

    private func writeTemporarySVG(named filename: String, contents: String) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("SVGSymbolKitTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(filename)
        try contents.write(to: url, atomically: true, encoding: .utf8)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: directory)
        }
        return url
    }
}