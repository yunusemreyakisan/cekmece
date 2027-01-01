<p align="center">
  <img src="docs/images/icon.png" alt="Çekmece app icon" height="160">
</p>

<h1 align="center">Çekmece</h1>

<p align="center">
  <strong>A calmer menu bar for your Mac.</strong><br>
  Keep the icons you need in sight. Tuck the rest into a drawer.
</p>

<p align="center">
  <a href="https://github.com/yunusemreyakisan/cekmece/releases/latest"><img alt="Download for Mac" src="docs/images/download.svg" height="44"></a>
</p>

<p align="center">
  <sub>Free and open source · macOS 27 · Apple silicon</sub>
</p>

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img alt="The drawer with its hidden apps, next to the view for choosing which icons to hide" src="docs/images/hero-light.png">
</picture>

<br>
<br>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/drawer-dark.png">
    <img alt="The menu bar drawer opening and closing" src="docs/images/drawer-light.png" height="72">
  </picture>
</p>

<h3 align="center">Everything in its place. One click away.</h3>

<p align="center">
  Your menu bar fills up one app at a time. Çekmece, Turkish for “drawer”,<br>
  gives it back to you: one small icon that holds everything you don't need to see right now.
</p>

<br>

<table>
  <tr>
    <td nowrap><strong>Hide in one click</strong></td>
    <td>Pick the icons you don't want to see and they're gone instantly. No dragging, no settings window.</td>
  </tr>
  <tr>
    <td nowrap><strong>Open without hunting</strong></td>
    <td>Click an app in the drawer and its own menu opens. When you're done, it slips back out of sight.</td>
  </tr>
  <tr>
    <td nowrap><strong>Feels like part of macOS</strong></td>
    <td>A native Swift app with a glass panel, light and dark looks, and a drawer that slides open as you click.</td>
  </tr>
  <tr>
    <td nowrap><strong>Private by design</strong></td>
    <td>No account, no tracking, no network connections. It never asks to record your screen.</td>
  </tr>
  <tr>
    <td nowrap><strong>Leaves no mess</strong></td>
    <td>Quit Çekmece and every icon it has hidden returns to the menu bar.</td>
  </tr>
</table>

<br>

## Get Çekmece

```sh
brew install --cask yunusemreyakisan/tap/cekmece
```

Prefer to do it by hand? [Download the latest release](https://github.com/yunusemreyakisan/cekmece/releases/latest), drag **Cekmece** to **Applications** and open it. Then click the drawer in your menu bar and follow the steps.

> [!NOTE]
> Çekmece isn't notarized by Apple. If macOS blocks the first launch, go to **System Settings → Privacy & Security** and choose **Open Anyway**. The app's interface is currently in Turkish.

<details>
<summary><strong>Good to know</strong></summary>

<br>

- **Permissions.** Çekmece asks you to select one file, the list where macOS keeps track of menu bar apps. Accessibility access is optional and lets hidden apps open in a single click.
- **What can be hidden.** Any app listed in **System Settings → Menu Bar**. Apple's own icons, such as the clock and battery, stay where they are.
- **Uninstalling.** Quit Çekmece from its **…** menu before deleting it, so your hidden icons come back. Homebrew does this for you.

</details>

<details>
<summary><strong>Build from source</strong></summary>

<br>

Requires Xcode.

```sh
git clone https://github.com/yunusemreyakisan/cekmece && cd cekmece
./build.sh
ditto build/Cekmece.app /Applications/Cekmece.app
```

</details>

<br>

<p align="center">
  <sub>Released under the <a href="LICENSE">MIT License</a>.</sub>
</p>
