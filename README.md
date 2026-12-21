# LingoDoc

A cross-platform desktop application for authoring multilingual technical documentation using [Typst](https://typst.app).

All language versions of a chapter live side by side in one `.typ` file. LingoDoc edits them, compiles the document per language, and shows the PDF next to the source.

## Features

- **Typst editor**: syntax highlighting, autocomplete for Typst functions and project terms, find and replace
- **Multilingual projects**: every language of a chapter in one file; switch the preview language or view several side by side
- **Live preview**: the PDF recompiles as you save, with jump-to-source in both directions between editor and PDF
- **Translation tracking**: flags translations that have fallen behind after a sibling language changed
- **Tasks panel**: collects `// todo(user): …` markers and out-of-date translations across the project
- **Chapter tools**: new numbered chapters, splitting a chapter at its headings
- **Detachable preview**: move the PDF to its own window on a second monitor
- **Project configuration**: languages and settings in a `config.toml`

Typst itself is a separate program. If it is not installed, LingoDoc offers to download a pinned, checksum-verified release.

## Keyboard shortcuts

| Action | Shortcut |
|--------|----------|
| New project / Open project | Ctrl+Shift+N / Ctrl+O |
| New chapter | Ctrl+N |
| Save | Ctrl+S |
| Undo / Redo | Ctrl+Z / Ctrl+Y |
| Find / Replace | Ctrl+F / Ctrl+H |
| Next / previous match | F3 / Shift+F3 |
| Insert screen | Ctrl+Shift+S |
| Compile and preview | F5 |
| Detach preview | Ctrl+D |
| Settings | Ctrl+, |
| Exit | Ctrl+Q |

## Quick Start

### Prerequisites
- Flutter SDK 3.41.9 (the version `pubspec.lock` resolves on; CI uses the same)
- Desktop development enabled (Linux/macOS/Windows)
- Linux: `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev`

### Installation

```bash
# Clone repository
git clone <repo-url>
cd lingodoc

# Install dependencies
flutter pub get

# Run application
flutter run -d linux  # or macos, windows
```

The generated Freezed/JSON files are committed. Regenerate them only after changing a model:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Project Structure

**File → New Project** creates a project like this:

```
your-project/
├── config.toml              # Project configuration
├── main.typ                 # Document entry point
├── lang.typ                 # Language selector (auto-modified)
├── terms.typ                # Project terminology
├── chapters/                # Document chapters
│   ├── 01-introduction.typ
│   └── ...
├── templates/               # Reusable templates
├── output/                  # Generated PDFs
└── .lingodoc/               # Translation state (commit this)
```

## Configuration

Edit `config.toml` to configure languages, editor settings, and project defaults.

See [CLAUDE.md](CLAUDE.md) for detailed documentation.

## Development

```bash
flutter analyze
flutter test
```

Both run in CI on every pull request, together with a Linux release build.

See [CLAUDE.md](CLAUDE.md) for development setup and architecture, and [PROJECT_INDEX.md](PROJECT_INDEX.md) for a map of the code.

## Releases

Pushing a tag that matches the `version` in `pubspec.yaml` (for example
`v0.1.0`) runs `.github/workflows/release.yml`, which builds Linux, Windows
and macOS packages and attaches them to a draft GitHub release:

- **Linux**: `lingodoc-<version>-linux-x64.tar.gz`. Unpack and run
  `./lingodoc`, or `./install.sh` to add a menu entry for the current user.
- **Windows**: `lingodoc-<version>-windows-x64.zip`. Unpack and run
  `lingodoc.exe`.
- **macOS**: `lingodoc-<version>-macos.zip`. The app is not signed or
  notarized, so the first start needs right-click → Open.

The application ID is `io.github.lingodoc.lingodoc`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
