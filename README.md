<p align="center">
  <img src="packaging/icons/xiso-studio-128.png" width="112" alt="XISO Studio"/>
</p>

<h1 align="center">XISO Studio</h1>

<p align="center">
  A modern Linux desktop GUI for <code>extract-xiso</code> —
  inspect, extract, create and optimize <strong>Xbox XISO</strong> disc images.<br/>
  Ships as <strong>one self-contained ELF</strong>: no GTK, Dart or Flutter to install.
</p>

<p align="center">
  <a href="https://github.com/LucianoSkx/xiso-studio/releases/latest"><img src="https://img.shields.io/github/v/release/LucianoSkx/xiso-studio?label=download&color=52B043" alt="Latest release"/></a>
  <img src="https://img.shields.io/badge/platform-linux--x86__64-52B043" alt="Linux x86_64"/>
  <img src="https://img.shields.io/badge/Flutter-3.47-027DFD" alt="Flutter"/>
  <img src="https://img.shields.io/badge/locales-EN%20%7C%20PT--BR%20%7C%20ES-1f6feb" alt="Locales"/>
  <a href="https://github.com/LucianoSkx/xiso-studio/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/LucianoSkx/xiso-studio/ci.yml?label=CI" alt="CI"/></a>
  <img src="https://img.shields.io/badge/license-MIT-orange" alt="MIT"/>
</p>

<p align="center">
  <img src="docs/screenshot.png" width="760" alt="XISO Studio — Extract page"/>
</p>

<p align="center">
  <a href="docs/screenshot.png">Screenshot</a> ·
  <a href="#install">Install</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#development">Development</a> ·
  <a href="#troubleshooting">Troubleshooting</a> ·
  <a href="#credits--license">Credits</a>
</p>

---

`extract-xiso` is the standard tool for Xbox disc images, but it is
command-line only: remembering `-x`, `-l`, `-c`, `-r`, `-d`, `-s`, `-m`, `-D`
and the argument order is easy to get wrong. XISO Studio wraps it in a desktop
app that makes the four operations obvious, shows live progress, and needs
nothing installed at runtime.

## Highlights

- **Four modes** — Extract, List, Create and Optimize, with no flags to memorize.
- **Batches** — select many images at once; each one can extract into its own
  subfolder.
- **Drag & drop** — drop images on the window (or a folder on the Create page)
  and they fill the current page.
- **Live log + cancel** — stdout/stderr streamed into the UI, `SIGTERM` on
  demand (`Esc`), a copyable console that follows the newest line
  (`Ctrl+L` clears it), and **Save log** to export the session as `.txt`.
- **Desktop notification** — the run result is announced when it ends, so the
  window can stay in the background.
- **Open folder** — after a run finishes, one click reveals the files it wrote.
- **Recent images** — the last eight images you used, one click away in the
  image field (stored in `~/.config/xiso-studio/settings.json`).
- **About and credits** — one footer button opens the About dialog with build
  details, credits, licensing and a shortcut to the GitHub repository.
- **Three languages** — English, Português (BR) and Español, switchable in-app
  and remembered between sessions.
- **One file to ship** — the embedded `extract-xiso` is cached per app version
  under `~/.cache/xiso-studio/extract-xiso-<version>`, so upgrades never reuse a
  stale binary.

## Install

### Option A — release build

Every release publishes `XISO-Studio-<version>-x86_64.AppImage` and its
`.zsync` sidecar. Download the latest one from
[Releases](https://github.com/LucianoSkx/xiso-studio/releases/latest):

```bash
VERSION=1.0.3   # replace with the release you want
curl -L -o "XISO-Studio-$VERSION-x86_64.AppImage" \
  "https://github.com/LucianoSkx/xiso-studio/releases/download/v$VERSION/XISO-Studio-$VERSION-x86_64.AppImage"
chmod +x "XISO-Studio-$VERSION-x86_64.AppImage"
./XISO-Studio-$VERSION-x86_64.AppImage
```

The AppImage embeds update information, so
[AppImageUpdate](https://github.com/AppImageCommunity/AppImageUpdate) can fetch
only the changed blocks instead of the whole ~10 MB:

```bash
appimageupdatetool "XISO-Studio-$VERSION-x86_64.AppImage"
```

To add a menu entry and icons, clone the repository and run
`./packaging/install.sh` (see Option B): it installs the AppImage under
`~/AppImages`, copies every icon size into `~/.local/share/icons/hicolor`,
writes the `.desktop` file and refreshes the GTK and KDE caches. If your panel
keeps an older icon, restart it once with `plasmashell --replace &`.

### Option B — build from source

```bash
git clone https://github.com/LucianoSkx/xiso-studio.git
cd xiso-studio
flutter pub get

flutter run -d linux              # development
flutter build linux --release     # bundle in build/linux/x64/release/bundle
./packaging/build-appimage.sh     # single ELF in dist/
./packaging/install.sh            # AppImage + icons + menu entry
```

Toolchain: Flutter (Linux desktop), `cmake`, `ninja`, `clang`, `libgtk-3-dev`,
`squashfs-tools`, `curl`.

**Requirements:** Linux x86_64, X11 or Wayland, OpenGL. No other runtime
packages.

## Usage

| Mode | What it does | Flags |
|------|--------------|-------|
| **Extract** | Expands one or more images into folders | `-x`, `-s`, `-d` |
| **List** | Shows the file tree without extracting anything | `-l` |
| **Create** | Builds a new image from a folder of game files | `-c`, `-s`, `-m` |
| **Optimize** | Rewrites the filesystem layout to shrink the image | `-r`, `-D`, `-d` |

Typical round trip:

1. **Extract** → pick `game.iso`, choose a destination, press *Extract*.
2. Edit the files with any tool.
3. **Create** → point at the edited folder, choose where the new `.iso` goes.
4. **Optimize** → rewrite the result; the output is usually smaller.

Options that mirror the CLI:

| UI option | Flag | Meaning |
|---|---|---|
| Skip the `$SystemUpdate` folder | `-s` | Do not extract the bundled dashboard updates |
| Do not patch media flags on `.xbe` | `-m` | *Not recommended* — the game may not be recognized |
| One subfolder per image | — | Keeps batch extractions from mixing together |
| Delete the original after optimizing | `-D` | Irreversible |

## How it works

```
XISO-Studio-1.0.3-x86_64.AppImage  ← one ELF: runtime + squashfs (+ .zsync)
└── usr/bin/
    ├── xiso_studio           ← Flutter runner
    ├── data/                 ← assets, fonts, icudtl
    │   └── flutter_assets/assets/bin/extract-xiso  ← static binary, ~970 KB
    └── lib/                  ← libapp.so, engine
```

`extract-xiso` v2.7.1 is compiled once with
`gcc -O2 -D__LINUX__ -static extract-xiso.c` (no shared libraries at all), shipped
as a Flutter asset and materialized with `chmod +x` into
`~/.cache/xiso-studio/extract-xiso-<version>` on startup (the app version is in
the name, so upgrading the app never reuses an old tool). The app then runs it as
a child process and streams the output into the UI.

To refresh the bundled tool:

```bash
cd /path/to/extract-xiso && git pull
gcc -O2 -D__LINUX__ -static -o /path/to/xiso-studio/assets/bin/extract-xiso extract-xiso.c
cd /path/to/xiso-studio && ./packaging/build-appimage.sh
```

## Internationalization

`flutter gen-l10n` + three ARB files in [`lib/l10n/`](lib/l10n). The sidebar
picker stores the choice in `~/.config/xiso-studio/settings.json`. Adding a
language is one new `app_xx.arb` file — the test suite fails if a locale has
missing keys, empty strings or mismatched `{placeholders}`.

## Development

```
lib/main.dart          app shell: theme, sidebar, log panel, status bar, shortcuts
lib/pages.dart         the four mode pages
lib/widgets.dart       PathPicker, OptionTile, LogPanel, ProgressStrip
lib/about_dialog.dart  About dialog and the repository helper
lib/credits_dialog.dart in-app credits with the project acknowledgements
lib/state.dart         AppState: run orchestration, progress, log, cancel
lib/args.dart          pure argument builders (unit-tested)
lib/xiso.dart          embedded-tool extraction, process runner, progress parsing
lib/settings.dart      persisted preferences
lib/l10n/              ARB sources + generated localizations
assets/bin/            the statically linked extract-xiso
packaging/             AppImage build + install scripts, icon source (SVG → PNGs)
```

## Quality

```bash
flutter analyze    # must report no issues
flutter test       # full suite; the CI runs both on every push
```

`ci.yml` runs `flutter analyze` plus the whole suite on Ubuntu 24.04 with
Flutter stable; a red check blocks the merge. `release.yml` is dispatched
manually (Actions → *Release* → *Run workflow* with the version as input),
builds the AppImage and publishes the `v<version>` release. Bump
`pubspec.yaml` and `lib/version.dart` together — `version_test` enforces they
match.

| Suite | Covers |
|---|---|
| `args_test` | every mode's argv, including the `-c`-swallows-the-next-arg trap |
| `progress_test` | parsing real tool output: per-file lines, summaries, `\r` chunks |
| `l10n_test` | identical keys, no empty strings, matching placeholders across locales |
| `version_test` | displayed version equals `pubspec.yaml` |
| `state_test` | batching keeps one run busy and one notification; cancel survives |
| `log_panel_test` | console scrolls to the newest line and truncates old ones |
| `widget_test` | shell renders, language switch (pt→en→es, persisted), progress bar |
| `flow_test` | end-to-end through the UI: type paths, click Extract, verify files on disk; Create a real XISO and list it back |
| `xiso_test` | embedded tool extraction, create/list/extract against a real image |

## Troubleshooting

**`AppImages require FUSE to run`** — install `fuse2`/`libfuse2`, or run
`./XISO-Studio-<version>-x86_64.AppImage --appimage-extract-and-run`.

**Nothing happens on Wayland** — the app uses the native Wayland backend; if your
compositor has issues, force XWayland with
`GDK_BACKEND=x11 ./XISO-Studio-<version>-x86_64.AppImage`.

**`extract-xiso: cannot execute`** — delete the cache with
`rm -rf ~/.cache/xiso-studio` and start the app again; the embedded binary is
re-extracted automatically.

**The tool refuses my image** — XISO Studio is a front-end; anything `extract-xiso`
rejects will show up verbatim in the log panel. Check the image is really an Xbox
XISO (`-l` should list files).

## Contributing

Issues and pull requests are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).
Run `flutter analyze && flutter test` before opening a PR.

## Credits & license

XISO Studio is a front-end. The heavy lifting is done by other people's work, and
this section exists to say so plainly.

| Component | Author | License |
| --- | --- | --- |
| **XISO Studio** | [LucianoSkx](https://github.com/LucianoSkx) | [MIT](LICENSE) |
| **extract-xiso** | *in* &lt;in@fishtank.com&gt; · [XboxDev](https://github.com/XboxDev/extract-xiso) | Own license — [NOTICE](NOTICE-extract-xiso.txt) |
| **Flutter / Dart** | Google · [flutter.dev](https://flutter.dev) | BSD-3-Clause |
| **file_selector** | Flutter team · [pub.dev](https://pub.dev/packages/file_selector) | BSD-3-Clause |

<sub>Copyright © 2026 LucianoSkx and contributors.</sub>

> **Not affiliated with Microsoft.** Xbox and XISO are trademarks of Microsoft
> Corporation. This is an independent project with no endorsement from or
> connection to Microsoft.
