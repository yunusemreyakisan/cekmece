import AppKit
import ApplicationServices

/// Diğer uygulamaların menü çubuğu ikonlarına Erişilebilirlik üzerinden ulaşır.
enum StatusItems {
    static var isTrusted: Bool { AXIsProcessTrusted() }

    static func requestTrust() {
        let prompt = "AXTrustedCheckOptionPrompt" as CFString
        AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
    }

    /// Uygulama yanıt verdi ve hiç ikonu yok. Meşgul bir uygulama ikonsuz sayılmaz.
    static func isEmpty(pid: pid_t) -> Bool { children(pid: pid)?.isEmpty ?? false }

    /// Uygulamanın tek ikonu menü çubuğuna yerleştiyse ona basar.
    static func press(pid: pid_t) -> Bool {
        guard let items = children(pid: pid), items.count == 1, let item = items.first, isPlaced(item) else { return false }
        // Menü açıkken çağrı geri dönmeyebilir; zaman aşımı başarısızlık sayılmaz.
        let result = AXUIElementPerformAction(item, kAXPressAction as CFString)
        return result == .success || result == .cannotComplete
    }

    static func isPlaced(pid: pid_t) -> Bool { children(pid: pid)?.contains(where: isPlaced) ?? false }

    /// Uygulamanın açık menü ve açılır pencereleri.
    static func floatingWindows(pid: pid_t) -> Set<Int> {
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        return Set(windows.compactMap { window in
            guard window[kCGWindowOwnerPID as String] as? pid_t == pid,
                  (window[kCGWindowLayer as String] as? Int ?? 0) > 0,
                  let bounds = window[kCGWindowBounds as String] as? [String: Double],
                  bounds["Height"] ?? 0 > 40 else { return nil }
            return window[kCGWindowNumber as String] as? Int
        })
    }

    /// Uygulama zamanında yanıt vermezse `nil`.
    private static func children(pid: pid_t) -> [AXUIElement]? {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        var bar: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(app, "AXExtrasMenuBar" as CFString, &bar)
        guard result == .success, let bar else { return result == .cannotComplete ? nil : [] }
        var items: CFTypeRef?
        guard AXUIElementCopyAttributeValue(bar as! AXUIElement, kAXChildrenAttribute as CFString, &items) != .cannotComplete else { return nil }
        return items as? [AXUIElement] ?? []
    }

    private static func isPlaced(_ item: AXUIElement) -> Bool {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(item, kAXPositionAttribute as CFString, &value) == .success, let value else { return false }
        var point = CGPoint.zero
        AXValueGetValue(value as! AXValue, .cgPoint, &point)
        return point.x > 0
    }
}
