import SwiftUI

struct DrawerView: View {
    @Bindable var drawer: Drawer
    var open: () -> Void = {}
    var close: () -> Void = {}
    var canvasHeight: CGFloat? = DrawerPanel.size.height

    /// Bundan uzun listeler kaydırılır; başlık ve kenar boşluklarıyla birlikte panele sığar.
    private static let maxListHeight: CGFloat = 510
    @State private var listHeight: CGFloat?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var tiles

    var body: some View {
        content
            .padding(16)
            .frame(width: 332)
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
            .padding(14)
            .frame(maxHeight: canvasHeight, alignment: .top)
            .animation(reduceMotion ? nil : .snappy(duration: 0.28), value: drawer.apps)
            .animation(reduceMotion ? nil : .snappy(duration: 0.28), value: drawer.isEditing)
    }

    @ViewBuilder private var content: some View {
        if !drawer.hasAccess {
            SetupStep(symbol: nil, title: "Menü çubuğunu toparla",
                      text: "Çekmece, hangi ikonların görüneceğini macOS’in kendi listesinden ayarlar. Açılan pencerede o dosyayı seçmen yeterli.",
                      action: "Dosyayı Seç…") {
                close()
                if drawer.requestAccess() { open() }
            }
        } else if drawer.wantsTrust {
            SetupStep(symbol: "cursorarrow.click.2", title: "Gizli ikonlar tek tıkla açılsın",
                      text: "Erişilebilirlik izniyle, çekmecedeki bir uygulamaya tıkladığında menüsü hemen açılır. İzin vermezsen ikon 10 saniyeliğine görünür, kendin tıklarsın.",
                      action: "İzin Ver…", skip: ("Şimdilik Geç", drawer.skipTrust)) { close(); StatusItems.requestTrust() }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                header
                ScrollView {
                    Group { if drawer.isEditing { editor } else { shelf } }
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: listHeight.map { min($0, Self.maxListHeight) })
            }
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Text(drawer.isEditing ? "Düzenle" : "Çekmece").font(.system(size: 15, weight: .semibold))
            Spacer()
            if !drawer.isEditing { OptionsMenu(drawer: drawer, close: close) }
            Button { drawer.isEditing.toggle() } label: {
                Image(systemName: drawer.isEditing ? "checkmark" : "pencil").frame(width: 28, height: 28).contentShape(.circle)
            }
            .buttonStyle(RoundIcon(isProminent: drawer.isEditing))
            .help(drawer.isEditing ? "Bitti" : "Düzenle")
            .accessibilityLabel(drawer.isEditing ? "Bitti" : "Düzenle")
        }
    }

    @ViewBuilder private var shelf: some View {
        if drawer.hidden.isEmpty {
            VStack(spacing: 10) {
                Text("Çekmece boş").font(.system(size: 13, weight: .medium))
                Text("Dikkatini dağıtan ikonları seç, buraya taşınsınlar.")
                    .font(.system(size: 12)).foregroundStyle(Color.primary.opacity(0.68)).multilineTextAlignment(.center)
                Button("İkonları Seç") { drawer.isEditing = true }.buttonStyle(Prominent()).padding(.top, 4)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
        } else {
            grid(drawer.hidden) { app in close(); drawer.open(app) }
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 10) {
            section("Çekmecede", drawer.hidden, badge: "minus.circle.fill", empty: "Aşağıdan bir ikona tıkla")
            Divider()
            section("Menü çubuğunda", drawer.visible, badge: "plus.circle.fill", empty: "Hepsi çekmecede")
        }
    }

    private func section(_ title: String, _ apps: [Drawer.App], badge: String, empty: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 12)).foregroundStyle(Color.primary.opacity(0.68)).padding(.leading, 4)
            if apps.isEmpty {
                Text(empty).font(.system(size: 12)).foregroundStyle(Color.primary.opacity(0.68))
                    .frame(maxWidth: .infinity, minHeight: 64)
            } else {
                grid(apps, badge: badge) { drawer.toggle($0) }
            }
        }
    }

    private func grid(_ apps: [Drawer.App], badge: String? = nil, action: @escaping (Drawer.App) -> Void) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
            ForEach(apps) { app in
                Tile(app: app, badge: badge) { action(app) }.matchedGeometryEffect(id: app.id, in: tiles)
            }
        }
    }
}

private struct Tile: View {
    let app: Drawer.App
    let badge: String?
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(nsImage: app.icon).resizable().frame(width: 40, height: 40)
                    .overlay(alignment: .topTrailing) {
                        if let badge {
                            Image(systemName: badge).font(.system(size: 14))
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, badge.hasPrefix("plus") ? Color.accentColor : Color(nsColor: .systemGray))
                                .offset(x: 5, y: -3)
                        }
                    }
                Text(app.name).font(.system(size: 11)).lineLimit(1).truncationMode(.tail)
            }
            .padding(.vertical, 8).padding(.horizontal, 3)
            .frame(maxWidth: .infinity)
            .background(.primary.opacity(isHovered ? 0.09 : 0), in: .rect(cornerRadius: 12))
            .contentShape(.rect)
        }
        .buttonStyle(Pressable())
        .onHover { isHovered = $0 }
        .help(app.name)
        .accessibilityLabel(app.name)
        .accessibilityHint(badge == nil ? "Menüsünü açar" : app.isHidden ? "Menü çubuğuna çıkarır" : "Çekmeceye koyar")
    }
}

private struct OptionsMenu: View {
    let drawer: Drawer
    let close: () -> Void

    var body: some View {
        Menu {
            Toggle("Oturum Açılınca Başlat", isOn: Binding(get: { drawer.opensAtLogin }, set: setLogin))
            if !drawer.isTrusted { Button("Tek Tıkla Açmaya İzin Ver…") { close(); StatusItems.requestTrust() } }
            Button("Hepsini Menü Çubuğuna Çıkar") { drawer.showAll() }.disabled(drawer.hidden.isEmpty)
            Divider()
            Button("Çekmece’den Çık") { NSApp.terminate(nil) }
        } label: {
            Image(systemName: "ellipsis").frame(width: 28, height: 28).contentShape(.circle)
        }
        .menuStyle(.button).menuIndicator(.hidden).buttonStyle(RoundIcon()).fixedSize()
        .help("Seçenekler").accessibilityLabel("Seçenekler")
    }

    private func setLogin(_ on: Bool) {
        do {
            try drawer.setOpensAtLogin(on)
        } catch {
            // Uyarı panelin arkasında kalmasın.
            close()
            NSApp.activate()
            NSAlert(error: error).runModal()
        }
    }
}

private struct SetupStep: View {
    /// Yoksa uygulamanın ikonu gösterilir.
    let symbol: String?
    let title: String, text: String, action: String
    var skip: (String, () -> Void)?
    let perform: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            if let symbol {
                Image(systemName: symbol).font(.system(size: 30)).foregroundStyle(Color.accentColor).padding(.top, 8)
            } else {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 72, height: 72)
            }
            Text(title).font(.system(size: 15, weight: .semibold))
            Text(text).font(.system(size: 12)).foregroundStyle(Color.primary.opacity(0.68)).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button(action, action: perform).buttonStyle(Prominent()).padding(.top, 6)
            if let skip { Button(skip.0, action: skip.1).buttonStyle(.plain).font(.system(size: 12)).foregroundStyle(Color.primary.opacity(0.68)) }
        }
        .frame(maxWidth: .infinity).padding(.bottom, 4)
    }
}

private struct Pressable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.94 : 1)
    }
}

private struct Prominent: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 18).padding(.vertical, 8)
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.8 : 1), in: .capsule)
            .contentShape(.capsule)
    }
}

private struct RoundIcon: ButtonStyle {
    var isProminent = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(isProminent ? Color.white : Color.primary)
            .background(isProminent ? Color.accentColor : Color.primary.opacity(configuration.isPressed ? 0.16 : 0.07), in: .circle)
    }
}
