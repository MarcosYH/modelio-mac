#!/bin/bash
# =====================================================================
# build.sh : fabrique Modelio.app pour macOS Apple Silicon (arm64)
# à partir de la version officielle Linux de Modelio Open Source.
#
# Principe : Modelio est une application Eclipse RCP écrite en Java.
# Seules quelques pièces dépendent du système (affichage SWT, lanceur,
# Java, fragments système). On les remplace par leurs versions macOS
# officielles (Eclipse / Adoptium), le reste est réutilisé tel quel.
#
# Usage : ./build.sh            -> dist/Modelio.app
#         ./build.sh --install  -> copie aussi dans /Applications
# =====================================================================
set -euo pipefail

# ---------------------------------------------------------------------
# Versions (à mettre à jour pour une nouvelle version de Modelio)
# ---------------------------------------------------------------------
MODELIO_VERSION="6.2.0"
MODELIO_URL="https://github.com/ModelioOpenSource/Modelio/releases/download/v${MODELIO_VERSION}/Modelio-Open-Source-${MODELIO_VERSION}_64_Linux.tgz"

# Java : même version majeure que le JRE embarqué dans la version Linux
JAVA_MAJOR="21"
JRE_URL="https://api.adoptium.net/v3/binary/latest/${JAVA_MAJOR}/ga/mac/aarch64/jre/hotspot/normal/eclipse"

# SWT Cocoa : DOIT avoir la même version que le SWT GTK de la version Linux
SWT_VERSION="3.133.0"
MAVEN="https://repo1.maven.org/maven2/org/eclipse/platform"
FS_MACOSX_VERSION="1.3.400"
SECURITY_MACOSX_VERSION="1.102.500"

# Lanceur natif et fragment Cocoa : même plateforme Eclipse que Modelio (4.31)
ECLIPSE_REPO="https://download.eclipse.org/eclipse/updates/4.31/R-4.31-202402290520"
EXECUTABLE_ROOT="org.eclipse.equinox.executable_root.cocoa.macosx.aarch64_3.8.2400.v20240213-1244"
LAUNCHER_FRAGMENT="org.eclipse.equinox.launcher.cocoa.macosx.aarch64_1.2.900.v20240129-1338"
RENDERERS_COCOA="org.eclipse.e4.ui.workbench.renderers.swt.cocoa_0.14.300.v20240119-2127"

# ---------------------------------------------------------------------
ROOT="$(cd "$(dirname "$0")" && pwd)"
CACHE="$ROOT/work/downloads"
TMP="$ROOT/work/tmp"
DIST="$ROOT/dist"
APP="$DIST/Modelio.app"
E="$APP/Contents/Eclipse"

log() { printf "\033[1;34m==>\033[0m %s\n" "$*"; }

# Télécharge une URL dans le cache (une seule fois)
fetch() {
    local url="$1" out="$CACHE/$2"
    if [ ! -s "$out" ]; then
        log "Téléchargement de $2"
        curl -fSL --retry 3 -o "$out.part" "$url"
        mv "$out.part" "$out"
    fi
    echo "$out"
}

# Lit Bundle-Version dans le MANIFEST d'un jar OSGi
bundle_version() {
    unzip -p "$1" META-INF/MANIFEST.MF | tr -d '\r' | awk '/^Bundle-Version:/ {print $2}'
}

[ "$(uname -s)" = "Darwin" ] || { echo "Ce script doit tourner sur macOS."; exit 1; }
mkdir -p "$CACHE" "$DIST"
rm -rf "$TMP" && mkdir -p "$TMP"

# ---------------------------------------------------------------------
# 1. Téléchargements
# ---------------------------------------------------------------------
LINUX_TGZ=$(fetch "$MODELIO_URL" "modelio-${MODELIO_VERSION}-linux.tgz")
JRE_TGZ=$(fetch "$JRE_URL" "jre-${JAVA_MAJOR}-mac-aarch64.tar.gz")
SWT_JAR=$(fetch "$MAVEN/org.eclipse.swt.cocoa.macosx.aarch64/$SWT_VERSION/org.eclipse.swt.cocoa.macosx.aarch64-$SWT_VERSION.jar" "swt-cocoa-aarch64-$SWT_VERSION.jar")
FS_JAR=$(fetch "$MAVEN/org.eclipse.core.filesystem.macosx/$FS_MACOSX_VERSION/org.eclipse.core.filesystem.macosx-$FS_MACOSX_VERSION.jar" "core.filesystem.macosx-$FS_MACOSX_VERSION.jar")
SEC_JAR=$(fetch "$MAVEN/org.eclipse.equinox.security.macosx/$SECURITY_MACOSX_VERSION/org.eclipse.equinox.security.macosx-$SECURITY_MACOSX_VERSION.jar" "equinox.security.macosx-$SECURITY_MACOSX_VERSION.jar")
EXEC_ZIP=$(fetch "$ECLIPSE_REPO/binary/$EXECUTABLE_ROOT" "$EXECUTABLE_ROOT.zip")
LAUNCHER_JAR=$(fetch "$ECLIPSE_REPO/plugins/$LAUNCHER_FRAGMENT.jar" "$LAUNCHER_FRAGMENT.jar")
RENDERERS_JAR=$(fetch "$ECLIPSE_REPO/plugins/$RENDERERS_COCOA.jar" "$RENDERERS_COCOA.jar")

# ---------------------------------------------------------------------
# 2. Base : la version Linux, sans ses pièces propres à Linux
# ---------------------------------------------------------------------
log "Extraction de Modelio $MODELIO_VERSION (Linux)"
tar -xzf "$LINUX_TGZ" -C "$TMP"
SRC=$(find "$TMP" -maxdepth 1 -type d -name "Modelio*" | head -1)

log "Assemblage de Modelio.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
mv "$SRC" "$E"
rm -rf "$E/jre" "$E/modelio" "$E/modelio.sh" "$E/gtkrc-modelio" "$E/icon.xpm" "$E"/hs_err_pid*.log

cd "$E/plugins"
rm -rf org.eclipse.swt.gtk.linux.x86_64_* \
       org.eclipse.e4.ui.swt.gtk_* \
       org.eclipse.equinox.launcher.gtk.linux.x86_64_* \
       org.eclipse.core.filesystem.linux.x86_64_* \
       org.eclipse.core.net.linux_* \
       org.eclipse.equinox.security.linux_* \
       org.modelio.astyle.linux.gtk.x86_64_*

# ---------------------------------------------------------------------
# 3. Pièces macOS
# ---------------------------------------------------------------------
BI="$E/configuration/org.eclipse.equinox.simpleconfigurator/bundles.info"
grep -viE "gtk|linux" "$BI" > "$BI.new"

add_bundle() {   # $1 = jar, $2 = nom symbolique
    local v; v=$(bundle_version "$1")
    cp "$1" "$E/plugins/$2_$v.jar"
    echo "$2,$v,plugins/$2_$v.jar,4,false" >> "$BI.new"
}
add_bundle "$SWT_JAR"       org.eclipse.swt.cocoa.macosx.aarch64
add_bundle "$FS_JAR"        org.eclipse.core.filesystem.macosx
add_bundle "$SEC_JAR"       org.eclipse.equinox.security.macosx
add_bundle "$RENDERERS_JAR" org.eclipse.e4.ui.workbench.renderers.swt.cocoa

# Fragment du lanceur : décompressé (il contient la bibliothèque native)
mkdir -p "$E/plugins/$LAUNCHER_FRAGMENT"
unzip -q "$LAUNCHER_JAR" -d "$E/plugins/$LAUNCHER_FRAGMENT"
echo "org.eclipse.equinox.launcher.cocoa.macosx.aarch64,${LAUNCHER_FRAGMENT##*_},plugins/$LAUNCHER_FRAGMENT/,4,false" >> "$BI.new"
mv "$BI.new" "$BI"

# Java 21 pour Apple Silicon
log "Installation du JRE $JAVA_MAJOR (arm64)"
mkdir -p "$TMP/jre" && tar -xzf "$JRE_TGZ" -C "$TMP/jre"
mv "$(find "$TMP/jre" -maxdepth 1 -type d -name "jdk*" | head -1)" "$E/jre"

# Lanceur natif Eclipse (arm64)
unzip -q "$EXEC_ZIP" -d "$TMP/exec"
cp "$TMP/exec/Eclipse.app/Contents/MacOS/launcher" "$APP/Contents/MacOS/modelio"
chmod +x "$APP/Contents/MacOS/modelio"

# ---------------------------------------------------------------------
# 4. Configuration : modelio.ini, Info.plist, icône
# ---------------------------------------------------------------------
STARTUP=$(cd "$E/plugins" && ls org.eclipse.equinox.launcher_*.jar | head -1)
cat > "$E/modelio.ini" <<EOF
-startup
../Eclipse/plugins/$STARTUP
--launcher.library
../Eclipse/plugins/$LAUNCHER_FRAGMENT
-vm
../Eclipse/jre/Contents/Home/lib/libjli.dylib
-clearPersistedState
-vmargs
-XstartOnFirstThread
-Xms1024m
-Xmx4096m
-Dpython.console.encoding=UTF-8
-Djava.net.useSystemProxies=true
-Dorg.eclipse.swt.internal.carbon.smallFonts
EOF

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <!-- Force le mode clair (Modelio n'est pas prévu pour le mode sombre) -->
  <key>NSRequiresAquaSystemAppearance</key><true/>
  <key>CFBundleExecutable</key><string>modelio</string>
  <key>CFBundleName</key><string>Modelio</string>
  <key>CFBundleDisplayName</key><string>Modelio</string>
  <key>CFBundleIdentifier</key><string>org.modelio.mac</string>
  <key>CFBundleIconFile</key><string>Modelio.icns</string>
  <key>CFBundleShortVersionString</key><string>$MODELIO_VERSION</string>
  <key>CFBundleVersion</key><string>$MODELIO_VERSION</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>fr</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSArchitecturePriority</key><array><string>arm64</string></array>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF

log "Création de l'icône"
APP_UI_JAR=$(ls "$E"/plugins/org.modelio.app.ui_*.jar | head -1)
unzip -p "$APP_UI_JAR" images/modelio256x256.png > "$TMP/icon.png"
ICONSET="$TMP/Modelio.iconset"; mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
    sips -z $s $s "$TMP/icon.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
    d=$((s * 2)); sips -z $d $d "$TMP/icon.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/Modelio.icns"

# ---------------------------------------------------------------------
# 5. Finalisation : quarantaine et signature locale (ad hoc)
# ---------------------------------------------------------------------
log "Signature ad hoc"
chmod -R u+w "$APP"     # certains fichiers du JRE sont en lecture seule
xattr -cr "$APP"
codesign --force --sign - "$APP/Contents/MacOS/modelio"
codesign --force --sign - "$APP" 2>/dev/null || true
rm -rf "$TMP"

if [ "${1:-}" = "--install" ]; then
    log "Installation dans /Applications"
    rm -rf /Applications/Modelio.app
    cp -R "$APP" /Applications/
fi

log "Terminé : $APP"
