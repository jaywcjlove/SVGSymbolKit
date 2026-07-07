import CoreGraphics
import XCTest
@testable import SVGSymbolKit

final class PinterestIconTests: XCTestCase {
    private let pathData = "M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325zM31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16C.5 7.437 7.438.5 16 .5S31.5 7.438 31.5 16zm-8.006-2.325a5.428 5.428 0 0 0-5.425-5.425h-7.494v15.5h3.1V19.1h4.394a5.428 5.428 0 0 0 5.425-5.425z"

    private let svg: String = {
        """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" height="1em" width="1em">
          <path d="M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325zM31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16C.5 7.437 7.438.5 16 .5S31.5 7.438 31.5 16zm-8.006-2.325a5.428 5.428 0 0 0-5.425-5.425h-7.494v15.5h3.1V19.1h4.394a5.428 5.428 0 0 0 5.425-5.425z"/>
        </svg>
        """
    }()

    func testPathBoundsMatchViewBox() throws {
        let document = try SVGParser.parse(string: svg)
        let path = SVGOutlinedPathBuilder.makePath(from: document)
        let bounds = path.boundingBox

        XCTAssertFalse(path.isEmpty)
        XCTAssertEqual(bounds.minX, 0.5, accuracy: 0.5)
        XCTAssertEqual(bounds.minY, 0.5, accuracy: 0.5)
        XCTAssertEqual(bounds.width, 31, accuracy: 0.5)
        XCTAssertEqual(bounds.height, 31, accuracy: 0.5)
    }

    func testAdjacentDecimalNumbersTokenizeSeparately() {
        let path = PathDataParser.parse("M31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16")
        let bounds = path.boundingBox

        XCTAssertGreaterThan(bounds.minX, 0)
        XCTAssertLessThan(bounds.maxX, 32.5)
    }

    func testExportedTemplatePreservesIconShape() throws {
        let url = try writeTemporarySVG(named: "pinterest.svg", contents: svg)
        let output = try SFSymbolRenderer().render(regular: url, ultralight: nil, black: nil)

        XCTAssertTrue(output.contains("id=\"Regular-S\""))

        let exportedPathData = try XCTUnwrap(extractRegularPathData(from: output))
        let exportedPath = PathDataParser.parse(exportedPathData)
        let exportedBounds = exportedPath.boundingBox

        XCTAssertFalse(exportedPath.isEmpty)
        XCTAssertGreaterThan(exportedBounds.width, 60)
        XCTAssertGreaterThan(exportedBounds.height, 50)
        XCTAssertGreaterThan(exportedBounds.maxX - exportedBounds.minX, 60)
        XCTAssertGreaterThan(exportedBounds.maxY - exportedBounds.minY, 50)
        XCTAssertLessThan(alpha(at: CGPoint(x: 220, y: 120), in: exportedPath, evenOdd: false, canvas: CGSize(width: 800, height: 600)), 32)
    }

    func testFirstSubpathArcEndpoints() {
        let subpath1 = PathDataParser.parse("M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325z")
        var lastPoint = CGPoint.zero
        subpath1.applyWithBlock { element in
            switch element.pointee.type {
            case .moveToPoint, .addLineToPoint:
                lastPoint = element.pointee.points[0]
            case .addCurveToPoint:
                lastPoint = element.pointee.points[2]
            case .addQuadCurveToPoint:
                lastPoint = element.pointee.points[1]
            default:
                break
            }
        }
        XCTAssertEqual(lastPoint.x, 20.394, accuracy: 0.05)
        XCTAssertEqual(lastPoint.y, 13.675, accuracy: 0.05)
    }

    func testCircleSubpathReachesQuadrants() {
        let circle = PathDataParser.parse("M31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16C.5 7.437 7.438.5 16 .5S31.5 7.438 31.5 16z")
        XCTAssertTrue(circle.contains(CGPoint(x: 16, y: 31.5), using: .winding))
        XCTAssertTrue(circle.contains(CGPoint(x: 0.5, y: 16), using: .winding))
        XCTAssertTrue(circle.contains(CGPoint(x: 16, y: 0.5), using: .winding))
        XCTAssertTrue(circle.contains(CGPoint(x: 31.5, y: 16), using: .winding))
    }

    func testPathHasThreeSubpaths() throws {
        let path = PathDataParser.parse(pathData)
        var moveCount = 0
        path.applyWithBlock { element in
            if element.pointee.type == .moveToPoint {
                moveCount += 1
            }
        }
        XCTAssertEqual(moveCount, 3)
    }

    func testFirstSubpathCoversBowlRegion() {
        let first = PathDataParser.parse("M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325z")
        XCTAssertTrue(first.contains(CGPoint(x: 19, y: 14), using: .winding))
    }

    func testRenderedPixelsMatchPinterestShape() throws {
        let document = try SVGParser.parse(string: svg)
        let path = SVGOutlinedPathBuilder.makePath(from: document)

        XCTAssertGreaterThan(alpha(at: CGPoint(x: 10, y: 16), in: path, evenOdd: false, canvas: CGSize(width: 32, height: 32)), 100)
        XCTAssertLessThan(alpha(at: CGPoint(x: 11, y: 15), in: path, evenOdd: false, canvas: CGSize(width: 32, height: 32)), 32)
        XCTAssertGreaterThan(alpha(at: CGPoint(x: 4, y: 16), in: path, evenOdd: false, canvas: CGSize(width: 32, height: 32)), 200)
        XCTAssertGreaterThan(alpha(at: CGPoint(x: 27, y: 15), in: path, evenOdd: false, canvas: CGSize(width: 32, height: 32)), 200)
    }

    func testFirstSubpathArcExtentsMatchReference() {
        let firstOnly = PathDataParser.parse("M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325z")
        var arcIndex = 0
        firstOnly.applyWithBlock { element in
            guard element.pointee.type == .addCurveToPoint else { return }
            arcIndex += 1
            if arcIndex == 1 {
                let p = element.pointee.points[2]
                XCTAssertEqual(p.x, 18.069, accuracy: 0.01)
                XCTAssertEqual(p.y, 16, accuracy: 0.01)
            }
        }

        let bounds = firstOnly.boundingBox
        XCTAssertEqual(bounds.minX, 13.675, accuracy: 0.02)
        XCTAssertEqual(bounds.maxX, 20.394, accuracy: 0.02)
        XCTAssertEqual(bounds.minY, 11.35, accuracy: 0.02)
        XCTAssertEqual(bounds.maxY, 16, accuracy: 0.02)
    }

    func testThirdSubpathArcExtentsMatchReference() {
        let third = PathDataParser.parse("M23.494 13.675a5.428 5.428 0 0 0-5.425-5.425h-7.494v15.5h3.1V19.1h4.394a5.428 5.428 0 0 0 5.425-5.425z")
        let bounds = third.boundingBox
        XCTAssertEqual(bounds.minX, 10.569, accuracy: 0.05)
        XCTAssertEqual(bounds.maxX, 23.494, accuracy: 0.05)
        XCTAssertEqual(bounds.minY, 8.25, accuracy: 0.05)
        XCTAssertEqual(bounds.maxY, 23.75, accuracy: 0.05)
        XCTAssertFalse(third.contains(CGPoint(x: 27, y: 15), using: .winding))
        XCTAssertTrue(third.contains(CGPoint(x: 19, y: 14), using: .winding))
    }

    func testCircleAloneFillsUpperRightRegion() {
        let circle = PathDataParser.parse("M31.5 16c0 8.563-6.938 15.5-15.5 15.5S.5 24.562.5 16C.5 7.437 7.438.5 16 .5S31.5 7.438 31.5 16z")
        XCTAssertTrue(circle.contains(CGPoint(x: 27, y: 15), using: .winding))
    }

    func testFirstSubpathStaysInsideBowlRegion() {
        let firstOnly = PathDataParser.parse("M20.394 13.675A2.329 2.329 0 0 1 18.069 16h-4.394v-4.65h4.394a2.329 2.329 0 0 1 2.325 2.325z")
        let bounds = firstOnly.boundingBox

        XCTAssertLessThan(bounds.maxX, 21.5)
        XCTAssertGreaterThan(bounds.minX, 12.5)
        XCTAssertLessThan(bounds.maxY, 16.5)
        XCTAssertGreaterThan(bounds.minY, 10.5)
        XCTAssertFalse(firstOnly.contains(CGPoint(x: 27, y: 15), using: .winding))
    }

    func testRoundTripPathDataMatchesOriginalBounds() throws {
        let original = PathDataParser.parse(pathData)
        let serialized = CGPathExporter.svgPathData(from: original, precision: 3)
        let roundTrip = PathDataParser.parse(serialized)
        let originalBounds = original.boundingBox
        let roundTripBounds = roundTrip.boundingBox

        XCTAssertEqual(roundTripBounds.minX, originalBounds.minX, accuracy: 0.5)
        XCTAssertEqual(roundTripBounds.minY, originalBounds.minY, accuracy: 0.5)
        XCTAssertEqual(roundTripBounds.width, originalBounds.width, accuracy: 1.0)
        XCTAssertEqual(roundTripBounds.height, originalBounds.height, accuracy: 1.0)
    }

    private func extractRegularPathData(from template: String) throws -> String? {
        guard let range = template.range(of: "id=\"Regular-S\"") else { return nil }
        let fragment = template[range.upperBound...]
        guard let pathRange = fragment.range(of: "<path d=\"") else { return nil }
        let start = pathRange.upperBound
        guard let end = fragment[start...].range(of: "\"") else { return nil }
        return String(fragment[start..<end.lowerBound])
    }

    private func alpha(
        at point: CGPoint,
        in path: CGPath,
        evenOdd: Bool,
        canvas: CGSize
    ) -> UInt8 {
        let width = Int(canvas.width)
        let height = Int(canvas.height)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)

        pixels.withUnsafeMutableBytes { rawBuffer in
            guard let context = CGContext(
                data: rawBuffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }

            context.clear(CGRect(x: 0, y: 0, width: width, height: height))
            context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
            context.addPath(path)
            if evenOdd {
                context.fillPath(using: .evenOdd)
            } else {
                context.fillPath()
            }
        }

        let x = min(max(Int(point.x.rounded()), 0), width - 1)
        let y = min(max(Int(point.y.rounded()), 0), height - 1)
        let offset = (y * width + x) * 4
        return pixels[offset + 3]
    }

    private func writeTemporarySVG(named filename: String, contents: String) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PinterestIconTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(filename)
        try contents.write(to: url, atomically: true, encoding: .utf8)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: directory)
        }
        return url
    }
}