# VeloEdit

Open and edit large text and binary files on Windows without loading the whole file into memory.

## Features

- Open large files in text or hex mode.
- Find text, regular expressions, or byte patterns.
- Compare two files, split a file, or export a range.
- Keep several files open in tabs. Use the recovery record if the editor closes unexpectedly.

## Demo

Open a log file. Press **Ctrl+F** to find a word. Press **F6** to see the same file in hex mode.

## Screenshots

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
