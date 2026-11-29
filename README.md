# V I O L E T

**A handcrafted desktop experience for KDE Plasma.**

Violet is a modular desktop customization project inspired by Violet Noir, Persona 5 and the worlds of Key. It keeps KDE's native desktop and authentication backends while giving each part of the experience its own identity.

> **Experimental source preview — Debian 13 / Plasma 6.3.6.** The original local bundle passed 62 individual filesystem tests and eight integration stages on its reference workstation. The portable layout and appearance have not yet been graphically validated on a clean machine. This repository is not a ready-to-install binary release.

## Components

| Component | Purpose |
|---|---|
| Charlotte | Lock screen |
| Kanon | SDDM login theme |
| Oracle | Kitty terminal and custom tabs |
| Iwasawa | Native KRunner command palette |
| Yui | Notification popups and history |
| Yuri | System OSD and Acrylic blur |
| Ayu | Session control, with an interactive taiyaki |
| Violet Core | Clock, music, telemetry, workspaces and Violet Noir colors |

## Repository layout

- `bundle/`: source payloads, component installers, exact version manifests and native patches from the tested local package. Three compiled artifacts are intentionally absent.
- `profiles/`: optional desktop layout and appearance tools; not applied by the component installer.
- `tools/assemble-local.py`: reconstructs the exact tested bundle using the three matching native artifacts from an existing local bundle. It does not install anything.
- `docs/BUILD.md`: build notes and limitations.
- `docs/DISTRIBUTION.md`: publication and licensing checklist.

## Compatibility

Initial target: Debian 13 (Trixie), KDE Plasma 6.3.6, Qt 6, amd64. Individual package manifests specify exact Debian versions. Oracle expects Kitty 0.41.1 and ComicShannsMono Nerd Font Mono. The visual profile uses Inter, JetBrains Mono, Papirus-Dark and Moga-Light-Pink; these are external dependencies, not bundled fonts or cursors.

The source preview is intentionally incomplete: fresh-clone compilation and packaging of native artifacts remain to be validated. Do not run the incomplete `bundle/install.sh`. See the build notes first.

## Usage of the assembled local bundle

After reconstructing a complete, verified bundle, run these commands from its root:

```sh
./install.sh --verify
./install.sh --list
./install.sh --interactive --dry-run
```

Only after reviewing the results, on a disposable compatible desktop:

```sh
./install.sh --all
```

`--all` installs the seven user components, not Kanon. Each component can be selected separately; `--uninstall` is supported. Kanon is limited to isolated filesystem tests in the current unified installer. No automatic service restart is performed. Global transactional rollback and clean-machine graphical acceptance tests remain pending. Do not install over an existing custom desktop without reviewing conflicts.

## Credits and licensing

Based on KDE Plasma, KRunner, KDE notifications, Breeze, SDDM and Kitty. Existing copyright and license notices are retained. Violet's own licensing and the provenance of all derived files and artwork must be resolved before public distribution. See `docs/DISTRIBUTION.md`. No blanket license is asserted over third-party work.

Made with love, caffeine and taiyaki.

P.S. Hey Thadah, if you're reading this, ur cool! :3
