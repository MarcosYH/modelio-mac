# Modelio pour macOS (Apple Silicon)

Fabrique une application **Modelio.app native pour Mac M1/M2/M3/M4** à partir de la
dernière version officielle de [Modelio Open Source](https://github.com/ModelioOpenSource/Modelio),
qui n'est publiée que pour Windows et Linux.

- Modelio **6.2.0**, toutes fonctionnalités (Java Designer, SysML, TOGAF…)
- Java 21 **arm64** embarqué : pas besoin de Rosetta ni d'installer Java
- Lanceur natif, icône, mode clair forcé

## Construire l'application

```bash
./build.sh             # crée dist/Modelio.app
./build.sh --install   # crée l'app et la copie dans /Applications
```

Le premier build télécharge environ 650 Mo (mis en cache dans `work/downloads/`).

Prérequis : macOS 12+ sur Apple Silicon, `curl`, `unzip` (fournis avec macOS).

## Installer sur un autre Mac

Le dépôt est privé : il faut d'abord être ajouté comme collaborateur.

```bash
brew install gh                       # si GitHub CLI n'est pas installé
gh auth login                         # se connecter à son compte GitHub
gh repo clone MarcosYH/modelio-mac
cd modelio-mac
./build.sh --install                  # construit l'app et l'installe dans /Applications
```

Modelio apparaît ensuite dans le Launchpad / Spotlight. Comme l'app est construite
localement, macOS ne la bloque pas (pas d'avertissement Gatekeeper).

Pour mettre à jour plus tard : `git pull && ./build.sh --install`.

## Comment ça marche

Modelio est une application Eclipse RCP écrite en Java : presque tout est indépendant du système.
`build.sh` part de la version **Linux** officielle et remplace uniquement les pièces propres au système :

| Pièce Linux                                   | Remplacée par (source officielle)                              |
|-----------------------------------------------|----------------------------------------------------------------|
| JRE 21 Linux x86_64                           | JRE 21 macOS aarch64 (Adoptium Temurin)                         |
| `org.eclipse.swt.gtk.linux.x86_64` 3.133.0    | `org.eclipse.swt.cocoa.macosx.aarch64` 3.133.0 (même version)   |
| Lanceur natif GTK                             | Lanceur natif Cocoa aarch64 (Eclipse 4.31)                      |
| `org.eclipse.e4.ui.swt.gtk`                   | `org.eclipse.e4.ui.workbench.renderers.swt.cocoa`               |
| `org.eclipse.core.filesystem.linux.x86_64`    | `org.eclipse.core.filesystem.macosx`                            |
| `org.eclipse.equinox.security.linux`          | `org.eclipse.equinox.security.macosx`                           |
| `org.eclipse.core.net.linux`                  | (supprimé, pas d'équivalent macOS)                              |
| `org.modelio.astyle.linux.gtk.x86_64`         | (supprimé, voir limitations)                                    |

La liste des bundles (`configuration/.../bundles.info`) est mise à jour en conséquence.

## Mettre à jour vers une nouvelle version de Modelio

1. Changer `MODELIO_VERSION` en haut de `build.sh`.
2. Regarder la version du SWT GTK dans la nouvelle version Linux
   (`plugins/org.eclipse.swt.gtk.linux.x86_64_<version>.jar`) et mettre la même dans `SWT_VERSION`.
3. Si la plateforme Eclipse a changé (version du `org.eclipse.equinox.launcher_*.jar`),
   mettre à jour `ECLIPSE_REPO` et les noms de bundles associés.
4. Relancer `./build.sh`.

## Données utilisateur

- Projets : `~/modelio/workspace`
- Configuration et journaux : `~/.modelio/6.2/` (journal : `opensource-cache/data/.metadata/.log`)

## Limitations connues

- **astyle** (mise en forme du code généré) : seule la version Linux est fournie par Modelio ;
  elle est retirée.
- **JNA 4.5.1** (ancienne bibliothèque) n'a pas de version Apple Silicon : une erreur sans
  conséquence apparaît dans le journal. JNA 5.14, aussi fourni, fonctionne.
- Signature *ad hoc* uniquement (usage personnel, pas de notarisation Apple).

## Licence

Modelio est distribué sous licence GPL-3.0 par Modeliosoft. Ce dépôt ne contient que des
scripts de packaging, aucun binaire de Modelio.
