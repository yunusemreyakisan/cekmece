// Uygulama ikonunu çizer: swift Icon/make-icon.swift <çıktı.iconset>
import AppKit

/// Gölgeler çizim ölçeğinden etkilenmez, elle ölçeklenir.
nonisolated(unsafe) var unit: CGFloat = 1

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}
func rounded(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r)
}
func fill(_ path: NSBezierPath, _ top: NSColor, _ bottom: NSColor) { NSGradient(starting: bottom, ending: top)!.draw(in: path, angle: 90) }
func shadowed(_ c: NSColor, blur: CGFloat, dy: CGFloat, _ body: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let s = NSShadow(); s.shadowColor = c; s.shadowBlurRadius = blur * unit; s.shadowOffset = NSSize(width: 0, height: dy * unit); s.set()
    body(); NSGraphicsContext.restoreGraphicsState()
}

/// 1024 birimlik tuval, y yukarı.
func drawIcon() {
    let cabinet = rounded(100, 100, 824, 824, 186)
    shadowed(color(0x0A1E5C, 0.35), blur: 28, dy: -12) { color(0x2F66E8).setFill(); cabinet.fill() }
    fill(cabinet, color(0x6AA6FF), color(0x2453D6))

    NSGraphicsContext.saveGraphicsState(); cabinet.addClip()
    // Üstteki kapalı çekmece
    let upper = rounded(190, 700, 644, 142, 46)
    color(0xFFFFFF, 0.16).setFill(); upper.fill()
    color(0xFFFFFF, 0.75).setFill(); rounded(442, 757, 140, 28, 14).fill()
    // Açık çekmecenin boşluğu
    let cavity = rounded(190, 300, 644, 356, 46)
    fill(cavity, color(0x0B1B52), color(0x15308A))

    // Çekmecedeki ikonlar
    for (x, y, angle, top, bottom) in [(232.0, 392.0, 7.0, 0xFF9A7A, 0xF2553D), (606, 392, -7, 0x7BE8BE, 0x1FB487), (419, 424, 0, 0xFFE08A, 0xFFB52E)] as [(CGFloat, CGFloat, CGFloat, Int, Int)] {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform(); t.translateX(by: x + 93, yBy: y + 93); t.rotate(byDegrees: angle); t.concat()
        let tile = rounded(-93, -93, 186, 186, 46)
        shadowed(color(0x000000, 0.35), blur: 22, dy: -8) { color(bottom).setFill(); tile.fill() }
        fill(tile, color(top), color(bottom))
        NSGraphicsContext.restoreGraphicsState()
    }

    // Öne gelen çekmece
    let front = rounded(146, 176, 732, 282, 62)
    shadowed(color(0x061340, 0.55), blur: 46, dy: -20) { color(0xDDE8FF).setFill(); front.fill() }
    fill(front, color(0xFFFFFF), color(0xCFDDFB))
    shadowed(color(0xFFFFFF, 0.9), blur: 0, dy: -5) { color(0x2F62DD).setFill(); rounded(402, 290, 220, 52, 26).fill() }
    NSGraphicsContext.restoreGraphicsState()
}

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = points * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
                                   hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSGraphicsContext.current?.imageInterpolation = .high
        unit = CGFloat(pixels) / 1024
        let t = NSAffineTransform(); t.scale(by: unit); t.concat()
        drawIcon()
        try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent("icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"))
    }
}
