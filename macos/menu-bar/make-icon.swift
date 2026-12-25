import AppKit
import Foundation

/// Draws the monochrome menu bar mark: the sprout-face mascot as a solid silhouette.
/// Template images only use alpha, so the system can invert them for light/dark menu bars.
func renderIcon(pixelSize: Int, outputPath: String) {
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

    // 以 18pt 为设计尺寸，原点翻到左上角；内容在垂直方向留 1pt 边距。
    let scale = CGFloat(pixelSize) / 18.0
    let canvas = NSAffineTransform()
    canvas.translateX(by: 0, yBy: CGFloat(pixelSize))
    canvas.scaleX(by: scale, yBy: -scale)
    canvas.concat()

    // 与 app-icon.svg 相同的 32 单位造型，映射到 16pt 高并水平居中。
    let designScale = 16.0 / 26.0
    let design = NSAffineTransform()
    design.translateX(by: 9.0 - 16.0 * designScale, yBy: 1.0 - 0.2 * designScale)
    design.scaleX(by: designScale, yBy: designScale)
    design.concat()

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
    NSColor.black.setFill()
    head.fill()

    let stem = NSBezierPath()
    stem.move(to: NSPoint(x: 16.0, y: 5.8))
    stem.line(to: NSPoint(x: 16.0, y: 2.6))
    stem.lineWidth = 1.6
    stem.lineCapStyle = .round
    NSColor.black.setStroke()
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
    NSColor.black.setFill()
    leaf.fill()

    // 眼睛与微笑挖空，模板图只保留 alpha。
    NSGraphicsContext.current?.compositingOperation = .clear
    NSColor.black.setFill()
    NSColor.black.setStroke()
    for eyeX in [12.5, 19.5] {
        NSBezierPath(
            ovalIn: NSRect(x: eyeX - 1.35, y: 14.6 - 1.35, width: 2.7, height: 2.7)
        ).fill()
    }
    let smile = NSBezierPath()
    smile.move(to: NSPoint(x: 13.4, y: 18.9))
    smile.curve(
        to: NSPoint(x: 18.6, y: 18.9),
        controlPoint1: NSPoint(x: 15.0, y: 20.2),
        controlPoint2: NSPoint(x: 17.0, y: 20.2)
    )
    smile.lineWidth = 1.5
    smile.lineCapStyle = .round
    smile.stroke()
    NSGraphicsContext.current?.compositingOperation = .sourceOver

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

renderIcon(pixelSize: 18, outputPath: "\(outputDirectory)/menu-iconTemplate.png")
renderIcon(pixelSize: 36, outputPath: "\(outputDirectory)/menu-iconTemplate@2x.png")
print("Wrote menu icon assets to \(outputDirectory)")
