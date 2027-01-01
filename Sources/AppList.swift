import AppKit
import UniformTypeIdentifiers

/// macOS'in "menü çubuğunda göster" listesi (Sistem Ayarları > Menü Çubuğu).
/// Değişiklikler anında uygulanır. Dosyaya erişimi kullanıcı bir kez, dosyayı seçerek verir.
@MainActor
enum AppList {
    struct Record {
        /// Anahtarın ait olduğu uygulama.
        let id: String
        /// İkonu çizen süreçlerin paket kimlikleri; çoğunlukla `id` ile aynıdır.
        let owners: [String]
        let isAllowed: Bool
    }

    private static let domain = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter")
    private static let key = "trackedApplications" as CFString
    private static var file: URL { domain.appendingPathExtension("plist") }

    static var hasAccess: Bool { load() != nil }

    static func records() -> [Record] {
        guard let raw = load() else { return [] }
        return stride(from: 0, to: raw.count - 1, by: 2).compactMap { index in
            guard let id = bundleID(raw[index]), let value = raw[index + 1] as? [String: Any] else { return nil }
            let owners = (value["menuItemLocations"] as? [Any] ?? []).compactMap(ownerID)
            return Record(id: id, owners: owners.isEmpty ? [id] : owners, isAllowed: value["isAllowed"] as? Bool ?? true)
        }
    }

    /// Yalnızca verilen uygulamaların anahtarını değiştirir; liste her seferinde yeniden okunur.
    @discardableResult
    static func set(_ ids: Set<String>, allowed: Bool) -> Bool {
        guard !ids.isEmpty else { return true }
        guard var raw = load() else { return false }
        var changed = false
        for index in stride(from: 0, to: raw.count - 1, by: 2) {
            guard let id = bundleID(raw[index]), ids.contains(id), var value = raw[index + 1] as? [String: Any],
                  value["isAllowed"] as? Bool != allowed else { continue }
            value["isAllowed"] = allowed
            raw[index + 1] = value
            changed = true
        }
        guard changed else { return true }
        guard let data = try? PropertyListSerialization.data(fromPropertyList: raw, format: .binary, options: 0) else { return false }
        CFPreferencesSetValue(key, data as CFData, domain.path as CFString, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        return CFPreferencesSynchronize(domain.path as CFString, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    }

    static func requestAccess() -> Bool {
        if hasAccess { return true }
        let panel = NSOpenPanel()
        let filter = OnlyFile(name: file.lastPathComponent)
        panel.delegate = filter
        panel.canChooseDirectories = false
        panel.showsHiddenFiles = true
        panel.directoryURL = file.deletingLastPathComponent()
        panel.message = "“\(file.lastPathComponent)” dosyasını seç. macOS, menü çubuğunda hangi uygulamaların göründüğünü burada tutuyor."
        panel.prompt = "İzin Ver"
        NSApp.activate()
        return withExtendedLifetime(filter) { panel.runModal() == .OK } && hasAccess
    }

    private final class OnlyFile: NSObject, NSOpenSavePanelDelegate {
        let name: String
        init(name: String) { self.name = name }
        func panel(_ sender: Any, shouldEnable url: URL) -> Bool { url.hasDirectoryPath || url.lastPathComponent == name }
    }

    private static func load() -> [Any]? {
        let app = domain.path as CFString
        CFPreferencesSynchronize(app, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        guard let data = CFPreferencesCopyValue(key, app, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) as? Data else { return nil }
        return (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [Any]
    }

    private static func bundleID(_ value: Any) -> String? {
        ((value as? [String: Any])?["bundle"] as? [String: Any])?["_0"] as? String
    }

    private static func ownerID(_ value: Any) -> String? {
        if let id = bundleID(value) { return id }
        guard let binary = ((value as? [String: Any])?["adhocBinary"] as? [String: Any])?["_0"] as? [String: Any],
              let path = (binary["relative"] as? String).flatMap(URL.init(string:)) else { return nil }
        // …/Uygulama.app/Contents/MacOS/Uygulama
        let app = path.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return app.pathExtension == "app" ? Bundle(url: app)?.bundleIdentifier : nil
    }
}
