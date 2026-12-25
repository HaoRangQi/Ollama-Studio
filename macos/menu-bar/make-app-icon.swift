import AppKit
import Foundation

/// Draws the Ollama Studio standard icon: sage tile with the white sprout-face mascot.
/// Geometry follows `public/assets/app-icon.svg` (BrandMark in a 32-unit design space).
func renderAppIcon(pixelSize: Int, outputPath: String) {
    guard
        let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelSize,
            pixelsHigh: pixelSize,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        )
    else {
        fputs("Failed to create bitmap for \(outputPath)\n", stderr)
        exit(1)
    }

    rep.size = NSSize(width: pixelSize, height: pixelSize)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSColor.clear.setFill()
    NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize).fill()

    // 1024×1024 设计坐标，原点翻到左上角。
    let scale = CGFloat(pixelSize) / 1024.0
    let canvas = NSAffineTransform()
    canvas.translateX(by: 0, yBy: CGFloat(pixelSize))
    canvas.scaleX(by: scale, yBy: -scale)
    canvas.concat()

    let tileRect = NSRect(x: 64, y: 64, width: 896, height: 896)
    let tile = NSBezierPath(roundedRect: tileRect, xRadius: 200, yRadius: 200)

    let sageLight = NSColor(srgbRed: 109.0 / 255.0, green: 137.0 / 255.0, blue: 89.0 / 255.0, alpha: 1)
    let sageDeep = NSColor(srgbRed: 64.0 / 255.0, green: 87.0 / 255.0, blue: 54.0 / 255.0, alpha: 1)
    if let gradient = NSGradient(starting: sageLight, ending: sageDeep) {
        gradient.draw(in: tile, angle: 45)
    } else {
        sageDeep.setFill()
        tile.fill()
    }

    // 头、芽、眼睛与微笑按 32 单位设计稿绘制，再映射到 896 的方形图标底。
    let faceScale = 896.0 / 32.0
    let face = NSAffineTransform()
    face.translateX(by: 64, yBy: 64)
    face.scaleX(by: faceScale, yBy: faceScale)
    face.concat()

    let paper = NSColor(srgbRed: 255.0 / 255.0, green: 253.0 / 255.0, blue: 248.0 / 255.0, alpha: 1)
    let ink = NSColor(srgbRed: 82.0 / 255.0, green: 107.0 / 255.0, blue: 67.0 / 255.0, alpha: 1)

    let head = NSBezierPath()
    head.move(to: NSPoint(x: 16.0, y: 5.8))
    head.curve(
        to: NSPoint(x: 25.2, y: 15.4),
        controlPoint1: NSPoint(x: 21.7, y: 5.8),
        controlPoint2: NSPoint(x: 25.2, y: 10.0)
    )
    head.curve(
        to: NSPoint(x: 16.0, y: 26.2),
        controlPoint1: NSPoint(x: 25.2, y: 21.2),
        controlPoint2: NSPoint(x: 21.1, y: 26.2)
    )
    head.curve(
        to: NSPoint(x: 6.8, y: 15.4),
        controlPoint1: NSPoint(x: 10.9, y: 26.2),
        controlPoint2: NSPoint(x: 6.8, y: 21.2)
    )
    head.curve(
        to: NSPoint(x: 16.0, y: 5.8),
        controlPoint1: NSPoint(x: 6.8, y: 10.0),
        controlPoint2: NSPoint(x: 10.3, y: 5.8)
    )
    head.close()
    paper.setFill()
    head.fill()

    let stem = NSBezierPath()
    stem.move(to: NSPoint(x: 16.0, y: 5.8))
    stem.line(to: NSPoint(x: 16.0, y: 2.6))
    stem.lineWidth = 1.5
    stem.lineCapStyle = .round
    paper.setStroke()
    stem.stroke()

    let leaf = NSBezierPath()
    leaf.move(to: NSPoint(x: 16.0, y: 3.2))
    leaf.curve(
        to: NSPoint(x: 19.2, y: 0.2),
        controlPoint1: NSPoint(x: 17.8, y: 3.2),
        controlPoint2: NSPoint(x: 19.2, y: 1.9)
    )
    leaf.curve(
        to: NSPoint(x: 16.0, y: 3.2),
        controlPoint1: NSPoint(x: 17.4, y: 0.2),
        controlPoint2: NSPoint(x: 16.0, y: 1.5)
    )
    leaf.close()
    paper.setFill()
    leaf.fill()

    ink.setFill()
    for eyeX in [12.5, 19.5] {
        NSBezierPath(
            ovalIn: NSRect(x: eyeX - 1.15, y: 14.6 - 1.15, width: 2.3, height: 2.3)
        ).fill()
    }

    let smile = NSBezierPath()
    smile.move(to: NSPoint(x: 13.4, y: 18.9))
    smile.curve(
        to: NSPoint(x: 18.6, y: 18.9),
        controlPoint1: NSPoint(x: 15.0, y: 20.2),
        controlPoint2: NSPoint(x: 17.0, y: 20.2)
    )
    smile.lineWidth = 1.3
    smile.lineCapStyle = .round
    ink.setStroke()
    smile.stroke()

    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed to encode \(outputPath)\n", stderr)
        exit(1)
    }
    do {
        try png.write(to: URL(fileURLWithPath: outputPath))
    } catch {
        fputs("Failed to write \(outputPath): \(error)\n", stderr)
        exit(1)
    }
}

let outputDirectory = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath

try? FileManager.default.createDirectory(
    atPath: outputDirectory,
    withIntermediateDirectories: true
)

let variants: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, pixelSize) in variants {
    renderAppIcon(pixelSize: pixelSize, outputPath: "\(outputDirectory)/\(filename)")
}

print("Wrote app icon set to \(outputDirectory)")
