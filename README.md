<p align="center"><img src="docs/screenshots/veloedit-icon.png" width="96" alt="VeloEdit icon"></p>

<h1 align="center">VeloEdit</h1>

<p align="center"><strong>Open and edit large text and binary files without loading the whole file into memory.</strong></p>
<p align="center">An offline Windows editor for logs, text, hex and large-file inspection.</p>

<div align="center">

[English](README.md) · [Español](docs/i18n/README.es.md) · [Français](docs/i18n/README.fr.md) · [Deutsch](docs/i18n/README.de.md) · [Italiano](docs/i18n/README.it.md) · [Português (Brasil)](docs/i18n/README.pt-BR.md) · [Polski](docs/i18n/README.pl.md) · [日本語](docs/i18n/README.ja.md) · [简体中文](docs/i18n/README.zh-Hans.md)

[![Release](https://img.shields.io/github/v/release/SeanShaffer88/VeloEdit?label=release)](https://github.com/SeanShaffer88/VeloEdit/releases/latest) · [![CI](https://github.com/SeanShaffer88/VeloEdit/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SeanShaffer88/VeloEdit/actions/workflows/ci.yml) · [![Windows](https://img.shields.io/badge/Windows-11%20x64-blue)](docs/EDITOR-GUIDE.md) · [![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[Setup EXE](https://github.com/SeanShaffer88/VeloEdit/releases/download/v1.1.5/VeloEdit-v1.1.5-x64-Setup.exe) · [Setup MSI](https://github.com/SeanShaffer88/VeloEdit/releases/download/v1.1.5/VeloEdit-v1.1.5-x64-Setup.msi) · [Portable ZIP](https://github.com/SeanShaffer88/VeloEdit/releases/download/v1.1.5/VeloEdit-v1.1.5-x64-Portable.zip) · [SHA-256](https://github.com/SeanShaffer88/VeloEdit/releases/download/v1.1.5/SHA256SUMS.txt)

[Release notes](https://github.com/SeanShaffer88/VeloEdit/releases/tag/v1.1.5) · [Editor guide](docs/EDITOR-GUIDE.md) · [Changelog](CHANGELOG.md)

</div>

**Current stable release: 1.1.5.** Its crash-recovery fixes keep separate records for open documents, including inactive tabs. Review the [changelog](CHANGELOG.md#115---2026-12-10). The `main` workflow prepares future Setup EXE and PortableApps.com packages; this does not change the current release assets.

The linked localized quick guides are machine-assisted and await native-language review. The English editor guide remains the detailed reference. Localized documentation does not promise a localized application interface.

## Features

- Open large files in text or hex mode.
- Find text, regular expressions, or byte patterns.
- Compare two files, split a file, or export a range.
- Keep several files open in tabs. Use the recovery record if the editor closes unexpectedly.

## Demo

Open a log file. Press **Ctrl+F** to find a word. Press **F6** to see the same file in hex mode.

## Screenshots

Historical native screenshots using a synthetic test log; they illustrate the text and hex views, not the exact v1.1.5 interface.

![VeloEdit in text mode on Windows](docs/screenshots/editor-text-mode.png)

<details>
<summary>More screenshots</summary>

![VeloEdit in hex mode on Windows](docs/screenshots/editor-hex-mode.png)

</details>

<details>
<summary>Installation</summary>

Use Windows 11 x64. Open [Downloads](https://github.com/SeanShaffer88/VeloEdit/releases).

- For the current [v1.1.5 release](https://github.com/SeanShaffer88/VeloEdit/releases/tag/v1.1.5), choose `VeloEdit-v1.1.5-x64-Setup.exe` to install for your account. For a portable copy, extract `VeloEdit-v1.1.5-x64-Portable.zip` to a folder you can write to.
- The workflow on `main` prepares Setup and PortableApps.com (`.paf.exe`) files for future releases. It does not change the v1.1.5 downloads.
- Compare the SHA-256 value of the download with `SHA256SUMS.txt` before you run it.

</details>

<details>
<summary>Usage</summary>

Open `VeloEdit.exe` and select a file, or drop a file on the window. Use **F1** to open the help.

```powershell
.\VeloEdit.exe .\notes.txt --line 20
.\VeloEdit.exe .\image.bin --mode hex --read-only
```

See the [editor guide](docs/EDITOR-GUIDE.md) for shortcuts, examples, and known limits.

</details>

<details>
<summary>Configuration</summary>

Use **View > Theme** or **View > Accent** to change the colors. VeloEdit keeps its settings, bookmarks, and recovery records in the `data` folder beside `VeloEdit.exe`. Back up that folder before you move a portable copy.

The Explorer menu item is optional. Enable it only if you want **Open in VeloEdit** in the right-click menu.

</details>

<details>
<summary>API / Commands</summary>

```powershell
.\VeloEdit.exe --help
.\VeloEdit.exe .\notes.txt --inspect
.\VeloEdit.exe .\big.log --find 'ERROR' --headless
```

See the [command reference](docs/EDITOR-GUIDE.md#command-line-reference) for options and exit codes.

</details>

## FAQ

**Q: Do I need internet access to use VeloEdit?**

A: No. You can edit local files offline.

**Q: Can I use the editor window on Linux?**

A: No. The core library and command-line tools can build on Linux. The editor window requires Windows.

**Q: Does a portable copy need an installer?**

A: For the v1.1.5 ZIP, extract the folder and open `VeloEdit.exe`. Keep the files together when you move the folder.

<details>
<summary>Contributing</summary>

Build with Rust 1.80 or newer. Run the tests before you open a pull request.

```bash
cargo build --locked
cargo test --locked
```

Read the [project rules](PROJECT_RULES.md), [build notes](docs/EDITOR-GUIDE.md#building-from-source), and [test guide](docs/EDITOR-GUIDE.md#tests).

</details>

## License

[MIT](LICENSE).
