<p align="center">
  <img src="docs/images/icon.png" alt="Çekmece" height="144">
</p>

<h1 align="center">Çekmece</h1>

<p align="center">
  macOS menü çubuğu için sade bir çekmece.
</p>

<p align="center">
  <a href="#kurulum"><strong>Kurulum</strong></a> ·
  <a href="#kullanım"><strong>Kullanım</strong></a> ·
  <a href="#gereken-izinler"><strong>İzinler</strong></a> ·
  <a href="#nasıl-çalışır"><strong>Nasıl çalışır</strong></a> ·
  <a href="#bilinen-sınırlar"><strong>Bilinen sınırlar</strong></a>
</p>

<p align="center">
  <img alt="macOS 27" src="https://img.shields.io/badge/macOS-27-2453D6?style=flat-square">
  <img alt="Apple Silicon" src="https://img.shields.io/badge/Apple_Silicon-arm64-2453D6?style=flat-square">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F2553D?style=flat-square">
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img alt="Çekmece paneli ve düzenleme ekranı" src="docs/images/hero-light.png">
</picture>

Çekmece, menü çubuğunda dikkatini dağıtan ikonları tek bir ikonun içine toplar. Seçmediklerin her zamanki gibi yan yana durur, gizlediklerin bir tık uzağındadır. Ayar penceresi, ikon sürükleme, hesap ve takip yoktur.

- **Tek tıkla düzenleme.** Kaleme bas, uygulamaya tıkla, çekmeceye girsin. Aynı yerden geri çıkar.
- **Anında gizleme.** Değişikliği macOS kendisi uygular, kalan ikonlar boşluğu kapatır.
- **Yerinde menü.** Çekmecedeki bir uygulamaya tıklayınca ikonu geçici olarak gelir, işin bitince yeniden gizlenir.
- **İz bırakmaz.** Çekmece'den çıkınca gizlenen ikonlar geri gelir, açınca yeniden gizlenir.

## Canlı ikon

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/drawer-dark.png">
  <img alt="Açılıp kapanan çekmece ikonu" src="docs/images/drawer-light.png" height="96">
</picture>

Menü çubuğundaki çekmece tıklayınca açılır, panel kapanınca geri girer. İçi de gerçeği gösterir: çekmece boşsa boş, doluysa en çok üç parça görünür. Sistemde **Hareketi Azalt** açıksa animasyon oynatılmaz.

## Kurulum

macOS 27 yüklü, Apple Silicon bir Mac gerekir.

1. [Son sürümden](https://github.com/yunusemreyakisan/cekmece/releases/latest) `Cekmece-….dmg` dosyasını indir ve aç.
2. **Cekmece**'yi yanındaki **Applications** klasörüne sürükle.
3. Uygulamayı aç. macOS ilk seferde engellerse **Sistem Ayarları → Gizlilik ve Güvenlik**'te en alta in ve **Yine de Aç**'a bas.

Üçüncü adım, uygulama Apple tarafından onaylanmadığı (notarize edilmediği) için gerekir ve her sürümde bir kez yapılır. Yeni sürüme geçince izinleri de yeniden vermen gerekebilir.

### Kaynaktan derleme

Xcode gerekir. Kendi derlediğin uygulamada macOS uyarı göstermez.

```sh
gh repo clone yunusemreyakisan/cekmece
cd cekmece
./build.sh
ditto build/Cekmece.app /Applications/Cekmece.app
open /Applications/Cekmece.app
```

`build.sh`, varsa Apple Development sertifikanla imzalar. Böylece verdiğin izinler yeni derlemelerde sıfırlanmaz. Sertifika yoksa uygulama yerel (ad hoc) imzalanır ve her derlemeden sonra izinleri yeniden vermen gerekebilir.

## Kullanım

1. Menü çubuğundaki çekmeceye tıkla ve istenen dosyayı seç.
2. **İkonları Seç**'e bas, gizlemek istediklerine tıkla.
3. Gizli bir uygulamayı açmak için çekmeceye, sonra uygulamaya tıkla.

`…` menüsünden oturum açılınca başlatabilir, bütün ikonları geri çıkarabilir veya uygulamadan çıkabilirsin.

> [!IMPORTANT]
> Uygulamayı silmeden önce `…` menüsünden çık. Çıkmadan silersen gizlediklerin gizli kalır. Onları **Sistem Ayarları → Menü Çubuğu**'ndan geri açabilirsin.

## Gereken izinler

| İzin | Gerekli mi? | Ne için |
|---|---|---|
| Menü çubuğu listesi (tek dosya) | Evet | Hangi ikonların göründüğünü okumak ve değiştirmek. Dosyayı açılan pencereden sen seçersin. |
| Erişilebilirlik | Hayır | Gizli bir uygulamanın menüsünü tek tıkla açmak ve o an ikonu olmayanları listelememek. İzin vermezsen ikon 10 saniye görünür, kendin tıklarsın. |

Çekmece ağa bağlanmaz ve ekran kaydı izni istemez.

## Nasıl çalışır

macOS 27'de menü çubuğunu tek bir sistem süreci (`MenuBarAgent`) çizer, ikonların ayrı pencereleri yoktur. Çekmece bu yüzden ikonları itmez veya üstlerini örtmez. Sistem Ayarları'ndaki "menü çubuğunda göster" anahtarını değiştirir, gerisini macOS yapar.

| Dosya | Görevi |
|---|---|
| [`AppList.swift`](Sources/AppList.swift) | macOS'in uygulama listesini okur ve anahtarları değiştirir |
| [`Drawer.swift`](Sources/Drawer.swift) | Çekmecenin durumu: gizleme, geçici gösterme, geri getirme |
| [`StatusItems.swift`](Sources/StatusItems.swift) | Erişilebilirlik üzerinden ikonlara ulaşır |
| [`DrawerView.swift`](Sources/DrawerView.swift) | Panel ve düzenleme ekranı |
| [`DrawerPanel.swift`](Sources/DrawerPanel.swift) | Çekmecenin altında açılan pencere |
| [`DrawerGlyph.swift`](Sources/DrawerGlyph.swift) | Menü çubuğundaki hareketli ikonun çizimi |
| [`main.swift`](Sources/main.swift) | Uygulama girişi, panelin konumu ve animasyon |
| [`make-icon.swift`](Icon/make-icon.swift) | Uygulama ikonunu çizer |

## Bilinen sınırlar

- macOS uygulama bazında gizler. Birden çok ikonu olan bir uygulamanın ikonları birlikte gizlenir.
- **Sistem Ayarları → Menü Çubuğu** listesinde olmayan uygulamalar gizlenemez.
- Saat, pil ve Denetim Merkezi gibi sistem ikonları çekmeceye konamaz.
- Gizli bir uygulamanın menüsünü tek tıkla açmak her uygulamada çalışmayabilir. Açılmazsa ikon 10 saniye görünür kalır.
- Apple bu listeyi başka uygulamalar için belgelemiyor, bir macOS güncellemesi davranışı değiştirebilir.
- Oturum açılınca başlatma ve birden çok ekran henüz denenmedi.

## Teşekkür

macOS 27'de gizlemenin bu yolla yapılabildiğini [Thaw](https://github.com/thaw-app/Thaw)'ın belgelerinden öğrendik. Çekmece'nin kodu bağımsız olarak yazıldı, Thaw'dan kod içermez. Daha fazla özellik istiyorsan Thaw'a bak.
