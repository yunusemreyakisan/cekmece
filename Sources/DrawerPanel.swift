import AppKit
import SwiftUI

/// Menü çubuğundaki çekmecenin altında açılan, uygulamayı öne getirmeyen panel.
final class DrawerPanel: NSPanel {
    static let size = NSSize(width: 360, height: 620)
    private let onCancel: () -> Void

    init(content: some View, onCancel: @escaping () -> Void) {
        self.onCancel = onCancel
        super.init(contentRect: NSRect(origin: .zero, size: Self.size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        // Yoksa macOS paneli kendisi gizler ve menü çubuğundaki çekmece açık kalır.
        hidesOnDeactivate = false
        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        contentView = NSHostingView(rootView: content)
        setContentSize(Self.size)
    }

    override var canBecomeKey: Bool { true }

    /// Esc
    override func cancelOperation(_ sender: Any?) { onCancel() }
}
