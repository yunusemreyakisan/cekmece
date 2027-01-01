import AppKit
import SwiftUI

final class DrawerPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let drawer = Drawer()
    private var item: NSStatusItem!
    private var panel: DrawerPanel!
    private var outsideClicks: Any?
    private var openness: CGFloat = 0
    private var itemCount = 0
    private var animation: Task<Void, Never>?

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "Cekmece"
        redraw()
        item.button?.toolTip = "Çekmece"
        item.button?.target = self
        item.button?.action = #selector(toggle)

        panel = DrawerPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        // Yoksa macOS paneli kendisi gizler ve menü çubuğundaki çekmece açık kalır.
        panel.hidesOnDeactivate = false
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = NSHostingView(rootView: DrawerView(drawer: drawer) { [weak self] in self?.close() })
        panel.setContentSize(NSSize(width: 360, height: 620))

        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(appsChanged), name: name, object: nil)
        }
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(appActivated),
            name: NSWorkspace.didActivateApplicationNotification, object: nil)
        drawer.start()
        trackItems()
        if !drawer.hasAccess { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.open() } }
    }

    func applicationWillTerminate(_ notification: Notification) { drawer.stop() }

    /// Uygulama zaten açıkken Finder'dan yeniden açılırsa paneli göster.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        open()
        return false
    }

    @objc private func appsChanged() {
        if panel.isVisible { drawer.refresh() }
    }

    @objc private func appActivated(_ notification: Notification) {
        let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        if app != .current { close() }
    }

    @objc private func toggle() {
        panel.isVisible ? close() : open()
    }

    private func open() {
        guard !panel.isVisible else { return }
        drawer.isEditing = false
        drawer.refresh()
        guard let anchor = item.button?.window?.frame,
              let screen = NSScreen.screens.first(where: { $0.frame.intersects(anchor) }) ?? NSScreen.main else { return }
        let size = panel.frame.size
        let x = min(max(anchor.midX - size.width / 2, screen.frame.minX), screen.frame.maxX - size.width)
        panel.setFrameOrigin(NSPoint(x: x, y: screen.visibleFrame.maxY - size.height + 6))
        panel.makeKeyAndOrderFront(nil)
        slide(to: 1)
        outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.closeUnlessOnItem() }
        }
    }

    private func redraw() {
        item.button?.image = DrawerGlyph.image(openness: openness, items: itemCount)
    }

    /// Çekmeceye bir şey girip çıktıkça ikonun içini günceller.
    private func trackItems() {
        itemCount = withObservationTracking { drawer.hidden.count } onChange: { [weak self] in
            Task { @MainActor in self?.trackItems() }
        }
        redraw()
    }

    /// Menü çubuğundaki çekmeceyi açar veya kapatır. Yarıda yön değişirse kaldığı yerden döner.
    private func slide(to target: CGFloat) {
        animation?.cancel()
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            openness = target
            redraw()
            return
        }
        let start = openness, began = Date(), duration = target > start ? 0.45 : 0.26
        animation = Task {
            var progress = 0.0
            while progress < 1 {
                progress = min(1, Date().timeIntervalSince(began) / duration)
                let p = progress * progress * (3 - 2 * progress) - 1
                // Açılırken hafifçe taşıp yerine oturur, kapanırken yumuşakça durur.
                let eased = target > start ? 1 + 2.1 * p * p * p + 1.1 * p * p : 1 + p * p * p
                openness = start + (target - start) * eased
                redraw()
                try? await Task.sleep(for: .milliseconds(16))
                if Task.isCancelled { return }
            }
        }
    }

    /// Kendi ikonumuza yapılan tıklamayı `toggle` işler; burada kapatmak paneli yeniden açtırırdı.
    private func closeUnlessOnItem() {
        if let frame = item.button?.window?.frame, frame.contains(NSEvent.mouseLocation) { return }
        close()
    }

    private func close() {
        guard panel.isVisible else { return }
        panel.orderOut(nil)
        slide(to: 0)
        if let outsideClicks { NSEvent.removeMonitor(outsideClicks) }
        outsideClicks = nil
    }
}

let delegate = AppDelegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()
