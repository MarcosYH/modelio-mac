<div align="center">

<img src="docs/icon.png" width="128" alt="Modelio icon">

# Modelio for macOS

**Unofficial native build of [Modelio Open Source](https://github.com/ModelioOpenSource/Modelio) for Apple Silicon Macs**

[![Latest release](https://img.shields.io/github/v/release/MarcosYH/modelio-mac?label=release&color=1f6feb)](https://github.com/MarcosYH/modelio-mac/releases/latest)
![Platform](https://img.shields.io/badge/macOS-12%2B-black?logo=apple)
![Architecture](https://img.shields.io/badge/Apple%20Silicon-arm64-555)
[![License](https://img.shields.io/badge/license-GPL--3.0-green)](LICENSE)

<br>

<a href="https://github.com/MarcosYH/modelio-mac/releases/latest/download/Modelio-macOS-arm64.dmg">
  <img src="https://img.shields.io/badge/Download%20for%20Mac-Apple%20Silicon-0a84ff?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac" height="48">
</a>

<sub>~390 MB · Java included · <a href="https://github.com/MarcosYH/modelio-mac/releases">All releases</a></sub>

<br><br>

<img src="docs/screenshot.png" width="860" alt="Modelio 6.2 running natively on macOS: class diagram editor">

</div>

---

Modelio is an open source modeling tool (UML, BPMN, SysML, TOGAF) with Java code
generation. Official builds only exist for Windows and Linux. This project
repackages the official Linux release into a **native macOS app**: no Rosetta,
no virtual machine, no Java to install.

## Features

- **Latest Modelio** (6.2.0) with all its modules: Java Designer, SysML Architect, TOGAF Architect…
- **Native on Apple Silicon**: Eclipse SWT Cocoa and launcher for arm64
- **Self-contained**: bundles Eclipse Temurin JRE 21 (arm64)
- **Feels like a Mac app**: drag-and-drop install, Dock icon, Launchpad, light theme

## Installation

1. [Download the DMG](https://github.com/MarcosYH/modelio-mac/releases/latest/download/Modelio-macOS-arm64.dmg)
2. Open it and drag **Modelio** into **Applications**
3. Launch Modelio from Launchpad or Spotlight

> [!NOTE]
> The app is not notarized by Apple. On first launch macOS will say it cannot verify
> the developer: open **System Settings → Privacy & Security** and click **Open Anyway**.
> You only need to do this once.

**Requirements:** a Mac with Apple Silicon (M1 or later) running macOS 12 Monterey or later.

## Build from source

```bash
git clone https://github.com/MarcosYH/modelio-mac.git
cd modelio-mac
./build.sh --install     # builds dist/Modelio.app and copies it to /Applications
```

| Option      | Result                                       |
|-------------|----------------------------------------------|
| *(none)*    | `dist/Modelio.app`                           |
| `--dmg`     | also `dist/Modelio-macOS-arm64.dmg`          |
| `--install` | also copies the app to `/Applications`       |

The first build downloads about 650 MB (cached in `work/downloads/`).
An app built locally is not quarantined, so macOS opens it without any warning.

## How it works

Modelio is an Eclipse RCP application written in Java, so nearly all of it is
platform independent. `build.sh` starts from the official Linux release and swaps
only the platform-specific pieces for their official macOS equivalents:

| Linux component                              | macOS replacement                                              |
|----------------------------------------------|----------------------------------------------------------------|
| JRE 21 (Linux x86_64)                        | Eclipse Temurin JRE 21 (macOS aarch64)                          |
| `org.eclipse.swt.gtk.linux.x86_64` 3.133.0   | `org.eclipse.swt.cocoa.macosx.aarch64` 3.133.0 (same version)   |
| GTK native launcher                          | Cocoa aarch64 native launcher (Eclipse 4.31)                    |
| `org.eclipse.e4.ui.swt.gtk`                  | `org.eclipse.e4.ui.workbench.renderers.swt.cocoa`               |
| `org.eclipse.core.filesystem.linux.x86_64`   | `org.eclipse.core.filesystem.macosx`                            |
| `org.eclipse.equinox.security.linux`         | `org.eclipse.equinox.security.macosx`                           |
| `org.eclipse.core.net.linux`                 | removed (no macOS equivalent needed)                            |
| `org.modelio.astyle.linux.gtk.x86_64`        | removed (see known issues)                                      |

Releases are built by [GitHub Actions](.github/workflows/release.yml) on an Apple
Silicon runner whenever a `v*` tag is pushed.

### Updating to a new Modelio version

1. Set `MODELIO_VERSION` at the top of `build.sh`.
2. Check the SWT GTK version in the new Linux release
   (`plugins/org.eclipse.swt.gtk.linux.x86_64_<version>.jar`) and set the same `SWT_VERSION`.
3. If the Eclipse platform changed (version of `org.eclipse.equinox.launcher_*.jar`),
   update `ECLIPSE_REPO` and the related bundle names.
4. Run `./build.sh`, test, then push a tag: `git tag v<version> && git push --tags`.

## User data

- Projects: `~/modelio/workspace`
- Settings and logs: `~/.modelio/6.2/` (log file: `opensource-cache/data/.metadata/.log`)

## Known issues

- **astyle** (formatting of generated code) is only shipped for Linux by Modelio and is removed.
- A harmless error about **JNA 4.5.1** (no Apple Silicon build) appears in the log;
  JNA 5.14, also bundled, works.
- The app is signed ad hoc only (not notarized), hence the first-launch warning.

## Disclaimer and licenses

This project is **not affiliated with, endorsed by, or supported by Modeliosoft**.
"Modelio" is a trademark of Modeliosoft. For official support, use the
[official Modelio website](https://www.modelio.org/).

- Modelio Open Source: [GPL-3.0](https://github.com/ModelioOpenSource/Modelio/blob/master/LICENSE),
  source at [ModelioOpenSource/Modelio](https://github.com/ModelioOpenSource/Modelio)
- Eclipse platform components: EPL-2.0
- Eclipse Temurin: GPL-2.0 with Classpath Exception
- Build scripts in this repository: [GPL-3.0](LICENSE)

See [NOTICE.md](NOTICE.md) for details.
