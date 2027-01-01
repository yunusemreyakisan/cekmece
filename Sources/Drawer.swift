import AppKit
import Observation

@MainActor
@Observable
final class Drawer {
    struct App: Identifiable, Equatable {
        let id: String
        let name: String
        let icon: NSImage
        let pid: pid_t
        var isHidden: Bool
    }

    private(set) var apps: [App] = []
    private(set) var hasAccess = false
    private(set) var isTrusted = false
    var isEditing = false
    var wantsTrust: Bool { !isTrusted && !UserDefaults.standard.bool(forKey: Key.skippedTrust) }

    var hidden: [App] { apps.filter(\.isHidden) }
    var visible: [App] { apps.filter { !$0.isHidden } }

    private enum Key {
        static let hidden = "hiddenApps"
        static let skippedTrust = "skippedTrust"
    }

    /// Çekmece'nin gizledikleri. Kapanışta geri açılır, açılışta yeniden gizlenir.
    private var mine: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: Key.hidden) ?? []) }
        set { UserDefaults.standard.set(newValue.sorted(), forKey: Key.hidden) }
    }
    private var reveal: (id: String, task: Task<Void, Never>)?
    private var refreshing: Task<Void, Never>?

    // MARK: Yaşam döngüsü

    func start() {
        hasAccess = AppList.hasAccess
        isTrusted = StatusItems.isTrusted
        AppList.set(mine, allowed: false)
        refresh()
    }

    func stop() {
        reveal?.task.cancel()
        AppList.set(mine, allowed: true)
    }

    func refresh() {
        hasAccess = AppList.hasAccess
        isTrusted = StatusItems.isTrusted
        let running = Dictionary(NSWorkspace.shared.runningApplications.compactMap { app in
            app.bundleIdentifier.map { ($0, app) }
        }, uniquingKeysWith: { first, _ in first })
        let own = Bundle.main.bundleIdentifier

        let found = AppList.records().compactMap { record -> App? in
            guard record.id != own, let app = record.owners.lazy.compactMap({ running[$0] }).first else { return nil }
            return App(id: record.id, name: app.localizedName ?? record.id,
                       icon: app.icon ?? NSWorkspace.shared.icon(for: .applicationBundle),
                       pid: app.processIdentifier,
                       isHidden: !record.isAllowed || record.id == reveal?.id)
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        refreshing?.cancel()
        guard isTrusted else { apps = found; return }
        // Listede olup o an ikonu bulunmayan uygulamaları gösterme.
        let pids = found.filter { !$0.isHidden }.map(\.pid)
        refreshing = Task {
            let empty = await Task.detached { Set(pids.filter { StatusItems.count(pid: $0) == 0 }) }.value
            guard !Task.isCancelled else { return }
            apps = found.filter { $0.isHidden || !empty.contains($0.pid) }
        }
    }

    // MARK: Düzenleme

    func toggle(_ app: App) {
        guard let index = apps.firstIndex(where: { $0.id == app.id }) else { return }
        let hide = !app.isHidden
        endReveal(hideAgain: false)
        guard AppList.set([app.id], allowed: !hide) else { refresh(); return }
        apps[index].isHidden = hide
        if hide { mine.insert(app.id) } else { mine.remove(app.id) }
    }

    func showAll() {
        endReveal(hideAgain: false)
        AppList.set(Set(hidden.map(\.id)).union(mine), allowed: true)
        mine = []
        for index in apps.indices { apps[index].isHidden = false }
    }

    func requestAccess() {
        if AppList.requestAccess() { start() }
    }

    func skipTrust() {
        UserDefaults.standard.set(true, forKey: Key.skippedTrust)
        refresh()
    }

    // MARK: Gizli bir uygulamayı açma

    /// İkonu geçici olarak gösterir, menüsünü açar ve menü kapanınca yeniden gizler.
    func open(_ app: App) {
        endReveal(hideAgain: true)
        guard AppList.set([app.id], allowed: true) else { return }
        let pid = app.pid
        let task = Task {
            let opened = isTrusted ? await press(pid: pid) : false
            if opened {
                await waitUntilClosed(pid: pid)
            } else {
                // Kendiliğinden açılamadıysa ikon bir süre durur, kullanıcı ona tıklar.
                try? await Task.sleep(for: .seconds(10))
                while !Task.isCancelled, isMenuBarInUse(pid: pid) { try? await Task.sleep(for: .milliseconds(500)) }
            }
            guard !Task.isCancelled else { return }
            endReveal(hideAgain: true)
        }
        reveal = (app.id, task)
    }

    private func endReveal(hideAgain: Bool) {
        guard let current = reveal else { return }
        current.task.cancel()
        reveal = nil
        if hideAgain { AppList.set([current.id], allowed: false) }
    }

    private func press(pid: pid_t) async -> Bool {
        for _ in 0..<20 {
            try? await Task.sleep(for: .milliseconds(75))
            if Task.isCancelled { return false }
            if await Task.detached(operation: { StatusItems.isPlaced(pid: pid) }).value { break }
        }
        try? await Task.sleep(for: .milliseconds(150))
        let before = StatusItems.floatingWindows(pid: pid)
        let pressed = Task.detached { StatusItems.press(pid: pid) }
        for _ in 0..<15 {
            try? await Task.sleep(for: .milliseconds(100))
            if Task.isCancelled { return false }
            if !StatusItems.floatingWindows(pid: pid).subtracting(before).isEmpty { return true }
        }
        _ = await pressed.value
        return false
    }

    private func waitUntilClosed(pid: pid_t) async {
        var quiet = 0
        while quiet < 2, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(250))
            quiet = StatusItems.floatingWindows(pid: pid).isEmpty ? quiet + 1 : 0
        }
    }

    private func isMenuBarInUse(pid: pid_t) -> Bool {
        let mouse = NSEvent.mouseLocation
        let inBar = NSScreen.screens.contains { NSMouseInRect(mouse, $0.frame, false) && mouse.y >= $0.visibleFrame.maxY }
        return inBar || !StatusItems.floatingWindows(pid: pid).isEmpty
    }
}
