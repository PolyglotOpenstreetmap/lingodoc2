# PROJECT_INDEX.md — LingoDoc Flutter

> **Token Savings**: ~94% reduction — read this (~3K tokens) instead of scanning all source files (~58K tokens).
> **Updated**: 2026-12-21 | **Version**: 0.1.0+1 | **Source files**: 76 Dart (excl. codegen) · 23 test files

---

## 📁 Project Structure

```
lingodoc/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── app.dart                           # Root MaterialApp widget
│   ├── core/
│   │   ├── services/
│   │   │   └── timer_service.dart         # Singleton timer coordinator (prevents conflicts)
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Material 3 theme definition
│   │   └── utils/
│   │       └── path_validator.dart        # Security: path traversal prevention, ISO 639-1/2 validation
│   ├── features/
│   │   ├── editor/
│   │   │   ├── models/
│   │   │   │   ├── editor_tab.dart        # Tab state: filePath, content, isDirty, scrollOffset
│   │   │   │   ├── suggestion.dart        # Autocomplete suggestion model
│   │   │   │   └── typst_language_mode.dart # Typst highlight mode: code (#...) and body markup (headings, emphasis, lists, math, raw)
│   │   │   ├── services/
│   │   │   │   ├── autocomplete_service.dart  # Typst function + project terms autocomplete
│   │   │   │   ├── chapter_split_service.dart # Plans splitting a chapter at heading boundaries
│   │   │   │   ├── editor_service.dart        # EditorNotifier (Riverpod), tab CRUD, file I/O
│   │   │   │   └── search_provider.dart       # SearchNotifier + SearchState (Freezed), replaceVisibleProvider
│   │   │   └── widgets/
│   │   │       ├── editor_tabs.dart           # Tab bar widget
│   │   │       ├── highlighted_code_editor.dart # The editor: flutter_code_editor + gutter, find/replace, autocomplete, PDF sync
│   │   │       └── search_bar_widget.dart     # Find/replace bar widget
│   │   ├── preview/
│   │   │   ├── models/
│   │   │   │   ├── detachable_window_state.dart  # Freezed: isDetached, pdfPath, language, isCompiling
│   │   │   │   └── preview_state.dart            # Freezed: PdfPreviewState (pdfPath, isCompiling, error)
│   │   │   ├── services/
│   │   │   │   ├── auto_refresh_service.dart     # Debounce + 10s periodic compile timer
│   │   │   │   ├── detachable_window_service.dart # DetachableWindowNotifier (multi-window)
│   │   │   │   ├── preview_provider.dart          # PdfPreviewNotifier, typstCompilerProvider
│   │   │   │   ├── sync_anchor_injector.dart      # Injects #metadata line markers into source for sync
│   │   │   │   ├── sync_controller.dart           # syncControllerProvider: editor↔PDF scroll/caret bridge
│   │   │   │   └── sync_mapping_service.dart      # Builds SyncMap (source line ↔ PDF page+y) from anchors
│   │   │   └── widgets/
│   │   │       ├── detached_preview_window.dart   # Standalone preview window widget
│   │   │       ├── detached_window_entry.dart     # Entry point for detached window process
│   │   │       ├── language_grid.dart             # Multi-language PDF grid view
│   │   │       ├── pdf_viewer.dart                # pdfrx PDF viewer widget
│   │   │       └── preview_panel.dart             # Right-panel preview with language selector
│   │   ├── project/
│   │   │   ├── models/
│   │   │   │   ├── editor_settings.dart    # Freezed: theme, fontSize, lineNumbers, wordWrap
│   │   │   │   ├── file_tree_node.dart     # Tree node: name, path, isDirectory, children
│   │   │   │   ├── language_config.dart    # Freezed: code (String), name (String)
│   │   │   │   ├── models.dart             # Barrel export for project models
│   │   │   │   ├── project_config.dart     # Freezed: languages, languageOrder, editorSettings, projectSettings
│   │   │   │   └── project_settings.dart   # Freezed: defaultLanguage, outputDirectory, autoCompile, debounceMs
│   │   │   ├── services/
│   │   │   │   ├── chapter_creation_service.dart # File > New Chapter: next numbered chapter + #include in main.typ
│   │   │   │   ├── typst_migration_service.dart # On project open: finds/rewrites syntax current Typst rejects (outline indent bool, Linux Libertine)
│   │   │   │   ├── config_provider.dart    # projectConfigProvider (reads config.toml)
│   │   │   │   ├── config_service.dart     # TOML parser -> ProjectConfig
│   │   │   │   ├── file_system_service.dart # File tree traversal, file CRUD
│   │   │   │   ├── project_scaffolding_service.dart # Creates new project with template files
│   │   │   │   └── project_state.dart      # ProjectTreeNotifier: load, select file, refresh
│   │   │   └── widgets/
│   │   │       ├── chapter_split_dialog.dart # Pick sections to split into separate files
│   │   │       ├── new_project_wizard.dart # Multi-step new project creation dialog
│   │   │       ├── project_tree.dart       # File tree panel widget
│   │   │       └── typst_migration_dialog.dart # Lists outdated syntax found on open, offers to update the files
│   │   ├── screens/                        # Apollo III HTML screen library
│   │   │   ├── models/
│   │   │   │   └── screen_entry.dart       # ScreenEntry: number, title, availableLanguages
│   │   │   ├── services/
│   │   │   │   └── screen_library_service.dart # screenLibraryProvider: loads screens from configured dir
│   │   │   └── widgets/
│   │   │       └── screen_picker_dialog.dart   # Browse library, insert #screen(N) at cursor
│   │   ├── settings/
│   │   │   ├── models/
│   │   │   │   └── user_preferences.dart   # Freezed: themeMode, autoRefreshIntervalSeconds,
│   │   │   │                               #          enableAutoRefresh, retainPdfPage,
│   │   │   │                               #          editorFontSize, editorLineNumbers, editorWordWrap
│   │   │   ├── services/
│   │   │   │   └── settings_service.dart   # SharedPreferences persistence for UserPreferences
│   │   │   └── widgets/
│   │   │       └── settings_dialog.dart    # Settings UI dialog
│   │   ├── todo/                           # `// todo(user): …` markers + Tasks panel
│   │   │   ├── models/
│   │   │   │   └── todo_item.dart          # One TODO marker: file, line, assignee, message, block/language
│   │   │   ├── services/
│   │   │   │   ├── todo_scanner.dart       # Pure scanner for TODO comment markers in .typ source
│   │   │   │   ├── todo_provider.dart      # todoProvider: project-wide scan results
│   │   │   │   └── task_rows.dart          # Merges TODOs + stale translations into filtered rows
│   │   │   └── widgets/
│   │   │       └── tasks_panel.dart        # Unified work panel (filter by user, language, type)
│   │   ├── translation/                    # Translation-staleness tracking
│   │   │   ├── models/
│   │   │   │   └── translation_state.dart  # Freezed: per-file, per-block, per-language hashes + stale flags
│   │   │   └── services/
│   │   │       ├── translation_block_extractor.dart # Extracts `#let id = (en: [...], …)` blocks
│   │   │       ├── translation_staleness.dart       # Reconciles blocks against prior state (pure)
│   │   │       ├── translation_sidecar_service.dart # Reads/writes .lingodoc/translation-state.json
│   │   │       └── translation_state_provider.dart  # translationStateProvider
│   │   └── typst/
│   │       ├── models/
│   │       │   ├── compilation_result.dart # Freezed: success, pdfPath, errorMessage, languageCode
│   │       │   └── sync_anchor.dart        # SyncAnchor: filePath+line ↔ PDF page+y (editor↔PDF sync)
│   │       ├── services/
│   │       │   ├── typst_compiler.dart     # Runs `typst compile`, injects lang.typ, returns PDF path
│   │       │   ├── typst_installer.dart    # Downloads & installs Typst binary (with SHA256 verify)
│   │       │   ├── typst_path_resolver.dart # Finds typst executable (PATH -> app support dir)
│   │       │   └── typst_startup_check.dart # typstStatusProvider: is Typst installed, which version
│   │       └── widgets/
│   │           └── typst_install_dialog.dart # Install-prompt dialog
│   └── shared/
│       ├── providers/
│       │   ├── app_commands.dart           # appCommandProvider: menu → editor/preview commands (undo, redo, compile)
│       │   ├── app_providers.dart          # Barrel export: all Riverpod providers
│       │   └── status_providers.dart       # editorCursorProvider, compileStatusProvider (feed the status bar)
│       ├── services/
│       │   └── legacy_app_data.dart        # One-time copy of settings from the old app ID's data folder (Linux/Windows)
│       ├── utils/
│       │   └── platform_shortcuts.dart     # Ctrl vs Cmd: primary modifier, shortcut activators and menu labels per platform
│       └── widgets/
│           ├── app_startup.dart            # Kicks off the Typst check, then shows MainLayout (app works without Typst)
│           ├── app_status_bar.dart         # Bottom bar: cursor position, compile status, Typst version
│           └── main_layout.dart            # 3-panel split: ProjectTree | Editor | Preview
├── test/                                   # Unit and widget tests (mirrors lib/)
├── integration_test/
│   └── preview_update_test.dart            # Preview refresh end-to-end test
├── .github/workflows/ci.yml                # CI: analyze, test, Linux build (Flutter 3.41.9)
├── .github/workflows/release.yml           # On v* tags: Linux/Windows/macOS packages + draft release
├── linux/packaging/                        # .desktop entry, icon and install.sh for the Linux tarball
├── docs/
│   ├── known-issues.md
│   └── archive/                            # Old plans, kept for history only (not current)
├── CLAUDE.md                               # AI agent guidance (read first)
├── PROJECT_INDEX.md                        # This file
├── pubspec.yaml                            # Flutter dependencies
└── analysis_options.yaml                   # Dart linting rules
```

---

## 🚀 Entry Points

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry: initialises window_manager, runs `App` widget |
| `lib/app.dart` | `MaterialApp` with Riverpod, theme, routing |
| `lib/shared/widgets/app_startup.dart` | Starts the Typst check and shows the main layout |
| `lib/features/preview/widgets/detached_window_entry.dart` | Entry for detached PDF window process |

---

## 📦 Core Riverpod Providers

All re-exported from `lib/shared/providers/app_providers.dart`.

| Provider | Type | Location | Purpose |
|----------|------|----------|---------|
| `editorProvider` | `NotifierProvider<EditorNotifier, EditorState>` | `editor_service.dart` | Tab CRUD, file open/save/close |
| `searchProvider` | `NotifierProvider<SearchNotifier, SearchState>` | `search_provider.dart` | Find/replace UI state |
| `autoRefreshServiceProvider` | `Provider<AutoRefreshService>` | `auto_refresh_service.dart` | Debounce + periodic compile triggers |
| `detachableWindowProvider` | `NotifierProvider<DetachableWindowNotifier, DetachableWindowState>` | `detachable_window_service.dart` | Multi-window preview state |
| `pdfPreviewControllerProvider` | family, keyed by language code | `preview_provider.dart` | Compiles one language and tracks its PDF |
| `typstCompilerProvider` | `Provider<TypstCompiler>` | `preview_provider.dart` | TypstCompiler singleton |
| `projectConfigProvider` | `FutureProvider<ProjectConfig?>` | `config_provider.dart` | Reads & parses config.toml |
| `projectTreeProvider` | `NotifierProvider<ProjectTreeNotifier, ProjectTreeState>` | `project_state.dart` | File tree load/select/refresh |
| `settingsServiceProvider` | `Provider<SettingsService>` | `settings_service.dart` | SharedPreferences adapter |
| `userPreferencesProvider` | `NotifierProvider<…, UserPreferences>` | `settings_service.dart` | Live user preferences state |
| `typstPathResolverProvider` | `Provider<TypstPathResolver>` | `typst_path_resolver.dart` | Executable lookup |
| `typstStatusProvider` | `NotifierProvider<TypstStatusNotifier, TypstStatus>` | `typst_startup_check.dart` | Is Typst installed, version, re-check after install |
| `typstInstallerProvider` | `Provider<TypstInstaller>` | `typst_startup_check.dart` | Checksum-verified Typst download |
| `appCommandProvider` | `NotifierProvider<AppCommandNotifier, AppCommandRequest?>` | `app_commands.dart` | Menu/shortcut commands for the editor and preview |
| `replaceVisibleProvider` | `NotifierProvider<ReplaceVisibleNotifier, bool>` | `search_provider.dart` | Whether the replace row is shown |
| `previewEnabledProvider` | `NotifierProvider<PreviewEnabledNotifier, bool>` | `shared/widgets/main_layout.dart` | Preview panel shown/hidden |
| `translationStateProvider` | `NotifierProvider` | `translation_state_provider.dart` | Translation staleness per file/block/language |
| `todoProvider` | `NotifierProvider` | `todo_provider.dart` | TODO markers found in the project |
| `syncControllerProvider` | `Provider<SyncController>` | `sync_controller.dart` | Editor↔PDF scroll/caret bridge (streams, not state) |
| `screenLibraryPathProvider` | `Provider<String?>` | `screen_library_service.dart` | Screen library dir from prefs |
| `screenLibraryProvider` | `FutureProvider<List<ScreenEntry>>` | `screen_library_service.dart` | Loads Apollo III screens from library |

---

## 🧊 Freezed Models

| Model | Key Fields | File |
|-------|-----------|------|
| `LanguageConfig` | `code`, `name` | `project/models/language_config.dart` |
| `EditorSettings` | `theme`, `fontSize`, `lineNumbers`, `wordWrap`, `autoSaveInterval` | `project/models/editor_settings.dart` |
| `ProjectSettings` | `defaultLanguage`, `outputDirectory`, `autoCompile`, `compileDebouncMs` | `project/models/project_settings.dart` |
| `ProjectConfig` | `languages`, `languageOrder`, `editorSettings`, `projectSettings` | `project/models/project_config.dart` |
| `CompilationResult` | `success`, `pdfPath`, `errorMessage`, `languageCode` | `typst/models/compilation_result.dart` |
| `PdfPreviewState` | `pdfPath`, `languageCode`, `isCompiling`, `errorMessage`, `lastCompiled` | `preview/models/preview_state.dart` |
| `DetachableWindowState` | `isDetached`, `pdfPath`, `selectedLanguage`, `isCompiling` | `preview/models/detachable_window_state.dart` |
| `SearchState` | `isVisible`, `searchQuery`, `currentMatchIndex`, `totalMatches`, `caseSensitive`, `wholeWord`, `useRegex` | `editor/services/search_provider.dart` |
| `UserPreferences` | `themeMode`, `autoRefreshIntervalSeconds`, `enableAutoRefresh`, `rememberWindowState`, `editorFontSize`, `editorLineNumbers`, `editorWordWrap`, `retainPdfPage`, `screenLibraryPath`, `lastProjectPath` | `settings/models/user_preferences.dart` |

> Plain (non-Freezed) data classes: `SyncAnchor` (`filePath`, `line`, `page`, `y` — `typst/models/sync_anchor.dart`); `SyncMap`/`SyncTarget`/`SyncSourceLocation` (`preview/services/sync_mapping_service.dart`); `ScreenEntry` (`number`, `title`, `availableLanguages` — `screens/models/screen_entry.dart`); `SplitPlan` (`editor/services/chapter_split_service.dart`).

---

## 🔧 Key Services

| Service | Singleton? | Purpose |
|---------|-----------|---------|
| `TimerService` | Yes (Dart singleton) | Central timer registry — prevents conflicts between debounce/periodic timers |
| `TypstCompiler` | Via provider | `typst compile` subprocess; injects `lang.typ`; SHA256-verified install |
| `TypstInstaller` | Via provider | Downloads the pinned Typst release (`typstVersion`) for the detected OS/architecture, verifies its SHA-256, installs to `~/.local/bin` (Linux/macOS) or the app support dir (Windows) |
| `TypstPathResolver` | Via provider | Finds typst: PATH → `~/.local/bin` → app support dir |
| `AutoRefreshService` | Via provider | Debounce (file change) + 10s periodic timer -> triggers compile |
| `ConfigService` | Stateless | TOML parsing -> `ProjectConfig` |
| `FileSystemService` | Via provider | Directory traversal -> `FileTreeNode` list; file CRUD |
| `ProjectScaffoldingService` | Stateless | Generates `config.toml`, `lang.typ`, `main.typ`, `terms.typ`, optional sample chapter |
| `SettingsService` | Via provider | JSON <-> `SharedPreferences` for `UserPreferences` |
| `PathValidator` | Static util | ISO 639-1/2 language code validation; path traversal prevention |
| `AutocompleteService` | Per-editor | Typst built-ins + project `terms.typ` suggestions with 150ms debounce |
| `SyncController` | Via provider | Editor↔PDF bridge: forward (caret→PDF scroll) + inverse (PDF tap→caret) streams |
| `SyncAnchorInjector` | Stateless | Injects line-tagged `#metadata` markers into chapter source pre-compile |
| `SyncMappingService` | Stateless | Builds `SyncMap` from compiled PDF metadata query (line ↔ page+y) |
| `ChapterSplitService` | Stateless | Plans a `SplitPlan` from caret position; splits at heading (level ≤ 3) boundaries |
| `ScreenLibraryService` | Via provider | Loads `ScreenEntry` list from configured Apollo III HTML screen library |
| `ChapterCreationService` | Stateless | Creates the next numbered chapter file and adds its `#include` to `main.typ` |
| `TodoScanner` | Stateless | Finds `// todo`, `// todo(user): …` markers and their block/language |
| `TranslationBlockExtractor` / `reconcile…` | Stateless | Hashes each language of each multilingual block; flags siblings as stale when one changes |
| `TranslationSidecarService` | Via provider | Persists staleness in `<project>/.lingodoc/translation-state.json` (meant to be committed) |

---

## 🗺️ Implementation Status (16-Step Roadmap)

| Step | Status | Description |
|------|--------|-------------|
| 1 | done | Project setup, dependencies, folder structure |
| 2 | done | Core Freezed models (ProjectConfig, LanguageConfig, etc.) |
| 3 | done | TOML config service |
| 4 | done | Main layout: 3-panel split (ProjectTree | Editor | Preview) |
| 5 | done | Project file tree with expand/collapse |
| 6 | done | Plain text editor, file tabs |
| 7 | done | Typst binary installer (download + SHA256 verify) |
| 8 | done | Typst compilation -> PDF |
| 9 | done | PDF preview (pdfrx) |
| 10 | done | Multi-language preview grid (grid toggle in the preview toolbar) |
| 11 | done | Syntax highlighting (custom regex Typst mode via flutter_code_editor) |
| 12 | done | Autocomplete for Typst functions and project terms |
| 13 | done | Auto-refresh: debounce + 10s periodic timer; page retention on language change |
| 14 | done | Detachable preview window (desktop_multi_window) |
| 15 | done | Settings dialog (UserPreferences + SharedPreferences) |
| 16 | partial | Polish: menus and keyboard shortcuts are wired; visual polish ongoing |

### Beyond the roadmap (recent)

| Feature | Status | Key files |
|---------|--------|-----------|
| Editor↔PDF bidirectional sync | done | `preview/services/sync_controller.dart`, `sync_anchor_injector.dart`, `sync_mapping_service.dart`, `typst/models/sync_anchor.dart` |
| Chapter splitting at headings | done | `editor/services/chapter_split_service.dart`, `project/widgets/chapter_split_dialog.dart` |
| Apollo III screen library (`#screen(N)`) | done | `screens/` feature (model, service, picker dialog) |
| Reopen last project on startup | done | `lastProjectPath` pref + `main_layout.dart` |
| Translation staleness tracking | done | `translation/` feature; state in `.lingodoc/translation-state.json` |
| TODO markers + Tasks panel | done | `todo/` feature |
| Find and replace, New Chapter, wired menus/shortcuts | done | `highlighted_code_editor.dart`, `search_bar_widget.dart`, `chapter_creation_service.dart`, `main_layout.dart` |
| Continuous integration | done | `.github/workflows/ci.yml` |
| Release packaging | done (macOS build not yet verified) | `.github/workflows/release.yml`, `linux/packaging/` |
| Status bar, body-text highlighting, works without Typst | done | `app_status_bar.dart`, `typst_language_mode.dart`, `preview_panel.dart` |
| Large-file handling | done | editor open/save path |

---

## 🧪 Test Coverage (23 files)

| Test file | Covers |
|-----------|--------|
| `test/core/utils/path_validator_test.dart` | Path traversal + language code validation |
| `test/core/services/timer_service_test.dart` | Timer registry conflict prevention |
| `test/features/editor/models/typst_language_mode_test.dart` | Highlight classes for code and body markup |
| `test/features/editor/services/editor_notifier_test.dart` | Tab CRUD / dirty state |
| `test/features/editor/services/chapter_split_service_test.dart` | Split-plan generation |
| `test/features/editor/widgets/highlighted_code_editor_test.dart` | Opening a file does not mark it modified |
| `test/features/preview/services/sync_anchor_injector_test.dart` | Metadata marker injection |
| `test/features/preview/services/sync_mapping_service_test.dart` | Source↔PDF mapping |
| `test/features/project/services/chapter_creation_service_test.dart` | Chapter naming, template, `#include` insertion |
| `test/features/project/services/config_service_test.dart` | TOML → ProjectConfig parsing |
| `test/features/project/services/typst_migration_service_test.dart` | Outdated-syntax detection and rewriting |
| `test/features/todo/services/*_test.dart` (3) | TODO scanning, provider, task-row filtering |
| `test/features/translation/services/*_test.dart` (4) | Block extraction, staleness, sidecar file, notifier |
| `test/features/typst/services/typst_installer_checksum_test.dart` | SHA-256 table, verification, platform detection |
| `test/features/typst/services/typst_path_resolver_test.dart` | Executable lookup |
| `test/shared/services/legacy_app_data_test.dart` | Old-data-folder migration, never overwrites |
| `test/shared/status_providers_test.dart` | Cursor line/column and compile-status state |
| `test/shared/utils/platform_shortcuts_test.dart` | Per-platform modifiers and shortcut labels |

`integration_test/preview_update_test.dart` needs a desktop device and is not run in CI.

---

## Language Injection Mechanism

1. User selects language in UI
2. App writes `#let current-lang = "en"` into `lang.typ`
3. `typst compile` runs against `main.typ`
4. PDF generated with selected language content
5. `pdfrx` viewer loads the resulting PDF

---

## ⚙️ Configuration Schema (`config.toml`)

```toml
[[languages]]
code = "en"
name = "English"

language_order = ["en", "es", "fr"]

[editor_settings]
theme = "vs-dark"
font_size = 14
line_numbers = true
word_wrap = true
auto_save_interval = 1

[project_settings]
default_language = { code = "en", name = "English" }
output_directory = "output"
auto_compile = true
compile_debounce_ms = 500
```

---

## 📚 Key Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^3.1.0 | State management / DI |
| `freezed_annotation` | ^3.1.0 | Immutable model codegen |
| `toml` | ^0.17.0 | config.toml parsing |
| `pdfrx` | ^1.0.82 | PDF viewer widget |
| `flutter_code_editor` | ^0.3.0 | Syntax-highlighted editor |
| `flutter_highlight` / `highlight` | ^0.7.0 | Code highlighting engine |
| `desktop_multi_window` | ^0.2.0 | Detachable preview window |
| `window_manager` | ^0.5.1 | Desktop window control |
| `path_provider` | ^2.1.2 | App support directory (Typst install) |
| `file_picker` | ^10.3.8 | Open project dialog |
| `http` + `archive` | ^1.2.0 / ^4.0.7 | Typst binary download |
| `crypto` | ^3.0.3 | SHA256 checksum verification |
| `shared_preferences` | ^2.2.0 | UserPreferences persistence |
| `split_view` | ^3.2.1 | Resizable 3-panel layout |

---

## 🐛 Known Issues & Locations

| Issue | Location |
|-------|---------|
| Page retention after recompiling is unreliable (see `docs/known-issues.md`) | `preview/widgets/pdf_viewer.dart` |
| Detached window state sync can desync on rapid attach/detach | `preview/services/detachable_window_service.dart` |
| Startup falls back to a `sample-project/` folder that is not in the repository | `shared/widgets/main_layout.dart` (`_autoRestoreProject`) |
| `integration_test/` is not run in CI | `.github/workflows/ci.yml` |

See also: `docs/known-issues.md`. Documents under `docs/archive/` are historical.

---

## 🛠️ Common Operations

```bash
# Get dependencies exactly as locked (Flutter 3.41.9; other versions rewrite pubspec.lock)
flutter pub get --enforce-lockfile

# Run on Linux
flutter run -d linux

# Regenerate Freezed/JSON models (required after editing @freezed classes)
flutter pub run build_runner build --delete-conflicting-outputs

# Analyze code
flutter analyze

# Run tests
flutter test
```

---

## 📝 Files to Read for Common Tasks

| Task | Primary Files |
|------|--------------|
| Add new setting | `settings/models/user_preferences.dart` -> `settings/services/settings_service.dart` -> `settings/widgets/settings_dialog.dart` |
| Modify compilation | `typst/services/typst_compiler.dart` |
| Change auto-refresh behavior | `preview/services/auto_refresh_service.dart`, `core/services/timer_service.dart` |
| Add editor feature | `editor/services/editor_service.dart`, `editor/widgets/highlighted_code_editor.dart` |
| Add Typst autocomplete snippets | `editor/services/autocomplete_service.dart` |
| Modify project tree | `project/services/project_state.dart`, `project/widgets/project_tree.dart` |
| Change layout | `shared/widgets/main_layout.dart` |
| Add Riverpod provider | `shared/providers/app_providers.dart` (barrel export) |
| New project wizard | `project/services/project_scaffolding_service.dart`, `project/widgets/new_project_wizard.dart` |
| PDF viewer behavior | `preview/widgets/pdf_viewer.dart`, `preview/widgets/preview_panel.dart` |
| Config parsing | `project/services/config_service.dart`, `project/services/config_provider.dart` |
| Editor↔PDF sync | `preview/services/sync_controller.dart` → `sync_anchor_injector.dart` / `sync_mapping_service.dart` |
| Chapter splitting | `editor/services/chapter_split_service.dart`, `project/widgets/chapter_split_dialog.dart` |
| Screen library (`#screen(N)`) | `screens/services/screen_library_service.dart`, `screens/widgets/screen_picker_dialog.dart` |
| Syntax highlighting rules | `editor/models/typst_language_mode.dart` |
| Menus and global shortcuts | `shared/widgets/main_layout.dart`, `shared/providers/app_commands.dart` |
| Typst version / checksums | `typst/services/typst_installer.dart` (`typstVersion`, `checksums`) |
| Translation staleness | `translation/services/translation_staleness.dart`, `translation_state_provider.dart` |
| TODO markers / Tasks panel | `todo/services/todo_scanner.dart`, `todo/widgets/tasks_panel.dart` |
