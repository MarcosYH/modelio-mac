# Notice

This is an **unofficial** macOS build of Modelio Open Source.
It is **not affiliated with, endorsed by, or supported by Modeliosoft**.
"Modelio" is a trademark of Modeliosoft.

## Components

| Component | License | Corresponding source |
|---|---|---|
| Modelio Open Source 6.2.0 | GPL-3.0 | https://github.com/ModelioOpenSource/Modelio/tree/v6.2.0 |
| Eclipse SWT, Equinox launcher and platform bundles | EPL-2.0 | https://github.com/eclipse-platform |
| Eclipse Temurin JRE 21 | GPL-2.0 with Classpath Exception | https://github.com/adoptium/jdk21u |

The license texts of the Eclipse and Java components are included in their
respective folders inside the application (`Contents/Eclipse/plugins/*/about.html`,
`Contents/Eclipse/jre/Contents/Home/legal/`).

## Modifications

Modelio itself is not modified. The official Linux release is repackaged for
macOS by replacing its platform-specific parts (SWT GTK, native launcher,
JRE, system fragments) with the official macOS aarch64 equivalents.
The exact steps are in `build.sh`:
https://github.com/MarcosYH/modelio-mac
