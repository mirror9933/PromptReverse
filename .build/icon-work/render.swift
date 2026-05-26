import AppKit
import Foundation

let svgPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

guard let svgData = try? Data(contentsOf: URL(fileURLWithPath: svgPath)),
      let image = NSImage(data: svgData) else {
    print("ERROR: Cannot load SVG")
    exit(1)
}

let size = NSSize(width: 1024, height: 1024)
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(size.width),
    pixelsHigh: Int(size.height),
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let bgPath = NSBezierPath(roundedRect: NSRect(x: 64, y: 64, width: 896, height: 896),
                           xRadius: 180, yRadius: 180)
NSColor(calibratedRed: 0.18, green: 0.18, blue: 0.18, alpha: 1.0).setFill()
bgPath.fill()

image.draw(in: NSRect(x: 200, y: 200, width: 624, height: 624),
           from: .zero, operation: .sourceOver, fraction: 1.0)

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else {
    print("ERROR: Cannot create PNG")
    exit(1)
}
try! png.write(to: URL(fileURLWithPath: outputPath))
print("OK: \(outputPath)")
