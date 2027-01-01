import AppKit

/// Menü çubuğundaki çekmece. `openness` 0 iken kapalı, 1 iken tamamen açıktır.
/// `items` içinde görünen parça sayısıdır; çekmece boşsa içi de boş görünür.
enum DrawerGlyph {
    static func image(openness: CGFloat, items: Int) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            draw(openness, items: items)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Çekmece"
        return image
    }

    private static func draw(_ t: CGFloat, items: Int) {
        func mix(_ closed: CGFloat, _ open: CGFloat) -> CGFloat { closed + (open - closed) * t }
        NSColor.black.set()

        // Dolap
        let cabinet = NSBezierPath(roundedRect: NSRect(x: 2.7, y: 3.7, width: 12.6, height: 12.1), xRadius: 2.6, yRadius: 2.6)
        cabinet.lineWidth = 1.4
        cabinet.stroke()

        // Kapalıyken görünen üst göz
        let upper = max(0, 1 - t * 2.5)
        if upper > 0 {
            NSColor.black.withAlphaComponent(upper).setFill()
            NSRect(x: 2.7, y: 9.3, width: 12.6, height: 1.3).fill()
            NSBezierPath(roundedRect: NSRect(x: 7.3, y: 12.1, width: 3.4, height: 1.3), xRadius: 0.65, yRadius: 0.65).fill()
        }

        // İçindeki ikonlar, çekmece açıldıkça yükselir
        let lift = max(0, min(1, (t - 0.25) / 0.75))
        if lift > 0 {
            let columns: [CGFloat] = switch items {
            case ...0: []
            case 1: [7.9]
            case 2: [6.2, 9.6]
            default: [5, 7.9, 10.8]
            }
            for x in columns {
                let rise = (x == 7.9 ? 2.9 : 1.9) * lift
                NSColor.black.withAlphaComponent(lift).setFill()
                NSBezierPath(roundedRect: NSRect(x: x, y: 6.9 + rise, width: 2.2, height: 2.2), xRadius: 0.7, yRadius: 0.7).fill()
            }
        }

        // Öne gelen çekmece: aşağı iner ve büyür
        let front = NSRect(x: mix(3, 0.8), y: mix(4, 1.2), width: mix(12, 16.4), height: mix(5.7, 6.4))
        let context = NSGraphicsContext.current
        if t > 0 {
            context?.compositingOperation = .clear
            NSBezierPath(roundedRect: front.insetBy(dx: -1.1 * t, dy: -1.1 * t), xRadius: 2.4, yRadius: 2.4).fill()
            context?.compositingOperation = .sourceOver
        }
        NSColor.black.setFill()
        NSBezierPath(roundedRect: front, xRadius: mix(0.6, 2), yRadius: mix(0.6, 2)).fill()

        // Kulp
        context?.compositingOperation = .clear
        let handle = NSSize(width: mix(3.4, 5.2), height: mix(1.3, 1.6))
        NSBezierPath(roundedRect: NSRect(x: front.midX - handle.width / 2, y: front.midY - handle.height / 2, width: handle.width, height: handle.height),
                     xRadius: handle.height / 2, yRadius: handle.height / 2).fill()
        context?.compositingOperation = .sourceOver
    }
}
