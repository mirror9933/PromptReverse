import XCTest
@testable import PromptReverse

final class ImageAnalyzerTests: XCTestCase {
    let analyzer = ImageAnalyzer()

    func testAnalyze_pngImage_returnsCorrectInfo() throws {
        let pngData = try makeTestPNG(width: 100, height: 200)
        let info = try analyzer.analyze(pngData)
        XCTAssertEqual(info.format, "png")
        XCTAssertEqual(info.width, 100)
        XCTAssertEqual(info.height, 200)
        XCTAssertGreaterThan(info.fileSize, 0)
    }

    func testAnalyze_rejectsTextFile() {
        let textData = "not an image".data(using: .utf8)!
        XCTAssertThrowsError(try analyzer.analyze(textData))
    }

    func testAnalyze_rejectsTooLargeFile() {
        let hugeData = Data(count: 21 * 1024 * 1024)
        XCTAssertThrowsError(try analyzer.analyze(hugeData))
    }

    private func makeTestPNG(width: Int, height: Int) throws -> Data {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: width,
            pixelsHigh: height,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            throw NSError(domain: "test", code: 0)
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        NSColor.red.setFill()
        NSRect(x: 0, y: 0, width: width, height: height).fill()
        NSGraphicsContext.restoreGraphicsState()
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "test", code: 0)
        }
        return png
    }
}
