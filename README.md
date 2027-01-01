<p align="center">
  <img src="docs/images/icon.png" alt="" height="160">
</p>

<h1 align="center">Çekmece</h1>

<p align="center">
  Menü çubuğunda dikkatini dağıtan ikonlar için küçük bir çekmece.
</p>

<p align="center">
  <a href="https://github.com/yunusemreyakisan/cekmece/releases/latest"><img alt="Mac için indir" src="docs/images/download.svg" height="44"></a>
</p>

<p align="center">
  <sub>macOS 27 · Apple Silicon</sub>
</p>

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img alt="Çekmece paneli ve düzenleme ekranı" src="docs/images/hero-light.png">
</picture>

<br>
<br>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/drawer-dark.png">
    <img alt="Açılıp kapanan çekmece ikonu" src="docs/images/drawer-light.png" height="72">
  </picture>
</p>

<p align="center">
  <strong>Tıkla, gizle.</strong> Kaleme bas, istemediğin ikonları seç. Anında kaybolurlar.<br>
  <strong>Tıkla, aç.</strong> Çekmecedeki bir uygulamaya dokun, menüsü gelsin. İşin bitince geri girer.<br>
  <strong>Çık, geri gelsin.</strong> Çekmece kapanınca bütün ikonların yerine döner.
</p>

<br>

## Kurulum

```sh
brew install --cask yunusemreyakisan/tap/cekmece
```

Veya elle:

1. [Son sürümü](https://github.com/yunusemreyakisan/cekmece/releases/latest) indir, **Cekmece**'yi **Applications** klasörüne sürükle.
2. Aç. macOS engellerse **Sistem Ayarları → Gizlilik ve Güvenlik → Yine de Aç**.
3. Menü çubuğundaki çekmeceye tıkla ve adımları izle.

<sub>Silmeden önce <code>…</code> menüsünden çık, yoksa gizlediğin ikonlar gizli kalır.</sub>

<details>
<summary>Kaynaktan derle</summary>

```sh
git clone https://github.com/yunusemreyakisan/cekmece && cd cekmece
./build.sh
ditto build/Cekmece.app /Applications/Cekmece.app
```

</details>

<p align="center">
  <sub><a href="LICENSE">MIT lisansı</a></sub>
</p>
