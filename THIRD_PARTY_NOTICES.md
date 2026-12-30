# Third-Party Notices & Attribution

HellsKitchen OS 2.0 builds natively on **Ubuntu 26.04.1 LTS** and **GNOME Shell 50.1** while taking visual and UX inspiration from open-source Linux desktop projects. All upstream licenses are respected below.

---

## 1. GleamOS (Design Inspiration)

- **Project:** [Spidermonkey1234/gleam-os](https://github.com/Spidermonkey1234/gleam-os)
- **Usage in HellsKitchen OS 2.0:** Visual design inspiration only (Liquid Glass dark/light polarity, frosted translucency principles, adaptive visual performance mode concept). **No** GleamOS binaries, system scripts, APT pins, GRUB/initramfs hooks, sysctl configs, or bundled photographs are redistributed in HellsKitchen OS 2.0.
- **License:** MIT License

```text
MIT License

Copyright (c) 2026 GleamOS Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 2. Existing Components Configured (Not Vendored / Not Modified)

HellsKitchen OS 2.0 configures or imports the following existing installed components via their official APIs without redistributing their source code:

| Component | Author / Upstream | License | How Used |
| :--- | :--- | :--- | :--- |
| **GNOME Shell 50.1 base theme** (`resource:///org/gnome/shell/theme/gnome-shell-{dark,light}.css`) | GNOME Project / Red Hat | LGPL-2.1+ | Imported via CSS `@import` at runtime |
| **Blur my Shell** (`blur-my-shell@aunetx` v81) | aunetx / contributors | GPL-3.0 | Configured via GSettings / dconf pipelines |
| **Tiling Shell** (`tilingshell@ferrarodomenico.com` v18.0) | Domenico Ferraro | GPL-2.0 | Preserved; only preview-blur flags toggled in `hk-mode` |
| **Ubuntu Dock** (`ubuntu-dock@ubuntu.com`) | Canonical / Michele G. | GPL-2.0+ | Preserved; styled via User Theme CSS |
| **Clipboard History** (`clipboard-history@manouchehr` v1.0) | M-ghalevand | Open source (EGO) | Preserved untouched |
| **WhiteSur Icon Theme & Cursors** | vinceliuice | GPL-3.0 | Reused in-place from `~/.local/share/icons/` |
| **Inter / JetBrains Mono / Noto Bengali fonts** | Rasmus Andersson / JetBrains / Google | SIL OFL 1.1 | System-installed fonts |

---

## 3. Original HellsKitchen OS 2.0 Assets

- `v2/wallpapers/hellskitchen-obsidian-glass-4k.png` and `v2/wallpapers/hellskitchen-frosted-pearl-4k.png` are generated procedurally by `v2/wallpapers/generate-wallpapers.py` (100% original mathematical synthesis, zero external stock imagery).
- `v2/themes/HellsKitchen-Glass-{Dark,Light}/gnome-shell/gnome-shell.css`, `v2/gtk/`, `v2/bin/`, `v2/profiles/`, and `v2/scripts/` are original HellsKitchen OS 2.0 configuration files.
