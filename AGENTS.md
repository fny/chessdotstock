# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## Project Overview

chess[dot]stock is an iOS app made with Flutter (the version is in `.fvmrc`). It loads the games of a chess.com player and analyzes them on the analysis board of Lichess with Stockfish. It is a cut-down copy of Lichess Mobile: only what the app uses was kept. It uses Riverpod for state management, Freezed for immutable data classes, code generation (data classes, JSON, localization) and Stockfish via `multistockfish`.

The names `lichess_mobile` (the Dart package) and `Lichess...` (classes) come from the original.

## Development Setup

```bash
./scripts/fetch-nnue.sh       # the Stockfish network, not in git
flutter pub get
dart run build_runner build   # required before first run; or `watch`
flutter run
```

## Testing & Quality

```bash
flutter test test/model/engine/engine_test.dart                   # single file
flutter test test/model/engine/engine_test.dart --name "test name" # single test
```

In tests, mock at the HTTP layer (override `httpClientFactoryProvider`) rather than overriding Riverpod providers. Games are the exception: they come from the device, so use `gameRepositoryOverride` (`test/model/game/fake_game_repository.dart`).

### Analysis Rules (CRITICAL)

**Always run `flutter analyze` on every file you edit, including test files, before finishing.**

- Strict mode: `strict-casts`, `strict-inference`, `strict-raw-types`. Single quotes, package
  imports only (no relative imports). Generated files are excluded from analysis.
- **`const` constructors**: use `const` (not `final`) when constructing a const-capable class
  (`prefer_const_constructors`), including in test files. When the enclosing expression is not
  `const` (e.g. a non-const record or class), constructor calls inside it still need their own
  explicit `const` — e.g. `(time: const Duration(minutes: 3), increment: const Duration(seconds: 2))`.
- **No leading underscores for local identifiers**: reserve `_` for library-private top-level or
  class members.

### Formatting Rules (CRITICAL)

**Always run `dart format path/to/file.dart` on every file you edit before finishing.**  `dart format lib/src test` formats everything.

- **Page width: 100 characters** (`analysis_options.yaml`).
- **Trailing commas drive formatting**: a trailing comma after the last argument/parameter forces
  one item per line; without it the formatter keeps items on one line if they fit.
- **Do not manually wrap lines**: the formatter reflows them. It may also reformat untouched code
  in the same expression.
- **Comments are the exception: the formatter never reflows them, so they are yours to wrap.**
  Wrap `//` and `///` comments to the same 100 character width, not 80. Fill each line before
  wrapping to the next.

## Translations (i18n)

`lib/l10n/app_*.arb` has the translations of Lichess for the strings that the app uses, and only them. `app_en.arb` is in American English. In it, the names of settings, menu items, buttons, tabs and screens are in Title Case ("Share Position as FEN", "Learn from Your Mistakes"); descriptions and messages are in sentence case. The other languages keep their own rules. To use another string of Lichess, copy it to all the files from the same files of Lichess Mobile; remove from all of them a string that is not used any more. Then run `flutter gen-l10n`: its output is in git.

The text that only this app has is there too, in the strings whose name starts with `app`. Do not write text for the user in the widgets. A string must be in all the files of the languages of `test/l10n_test.dart`, which are translated completely; the other languages show it in English.

## Architecture

```
lib/src/
├── model/          # Business logic, Riverpod providers, by domain (analysis, chesscom, engine,
│                   #   explorer, game, settings, common); never imports view/ or widgets/
│   └── ui_events.dart  # UI event bus: lets the model layer ask the view to show a snackbar
├── service/        # Long-running app services and cross-cutting helpers (may depend on view/)
├── view/           # UI screens and pages, by feature
├── widgets/        # Reusable UI components
├── network/        # HTTP client, WebSocket, connectivity
├── utils/          # Helper functions and utilities
├── styles/         # Theme, colors, icons
├── db/             # The database of chess openings (sqflite)
├── binding/        # Plugin/API abstraction layer
├── chessdotstock_app.dart  # Main app widget
├── constants.dart  # App-wide constants
└── ui_event_coordinator.dart  # Turns UI events from the model layer into snackbars
```

The code that is not from Lichess Mobile is in `chessdotstock_app.dart`, `model/chesscom/`, `view/chesscom/` and `service/local_analysis_service.dart`. It analyzes games on the device and publishes the results in the format of the Lichess server, for the screens made for Lichess games to work with them.

The test tree mirrors this layout: tests for `lib/src/service/foo_service.dart` live in
`test/service/foo_service_test.dart`, along with the service fakes (`fake_opening_service.dart`, ...).

**State Management**: Riverpod providers throughout `lib/src/model/`. Controllers, repositories,
and services are implemented as providers. State is immutable and managed with Freezed classes.

**Riverpod 3.x good practices (CRITICAL)** (`flutter_riverpod 3.x` / `riverpod 3.x`):

- **Reading async data**: `AsyncValue<T>.value` returns `T?`, which is `null` while loading or on
  error. Use it when you only need the data, and `switch` on the `AsyncValue` when loading and
  error states must be rendered. Pattern match the `AsyncValue` (`AsyncData(:final value)`,
  `AsyncError(:final error)`, `AsyncLoading()`) rather than its callback methods (`when`, `map`,
  `whenData`...), including to transform it (e.g. in a `select`).
- **Don't name provider types**: `ProviderListenable<T>` and the type returned by `.select()` are
  internal, so never use them as type annotations. Pass providers and `select` results straight to
  `ref.watch`/`ref.read`/`ref.listenManual`. Where a signature would need such a type (e.g. an
  abstract method), expose two concrete methods instead (`readCurrentState()` +
  `listenToStateChanges()`).
- **Explicit type on nullable `listenManual`**: when the selected value is nullable (e.g.
  `provider.select((v) => v.value)` → `T?`), Dart cannot infer the listener's type, so write it
  out: `ref.listenManual<T?>(provider.select(...), listener)`.
- **`listenManual` in `ConsumerState`**: subscriptions made in `initState()` with
  `ref.listenManual` are cancelled automatically when the widget is disposed; don't store or
  cancel them yourself.

**Binding Layer**: `LichessBinding` (`binding.dart`) abstracts plugins and external APIs
(SharedPreferences, Stockfish) for testability. Use
`AppLichessBinding.ensureInitialized()` in production, `TestLichessBinding` in tests.

**Network Layer**: HTTP in `lib/src/network/http.dart` (Cupertino); WebSocket in `lib/src/network/socket.dart` (ping/pong, acks, reconnection,
event versioning). Build URIs with `lichessUri(path, queryParams)` / `lichessWSUri(...)`.

**Layering**: `model/` holds business logic and must not import `view/` or `widgets/` (enforced by
`test/model/model_layer_test.dart`). `view/` and `service/` may depend on `model/`, and services
may depend on the view layer (to navigate, show dialogs, etc.). Model code that needs to tell
the user something goes through the UI event bus instead of a `BuildContext`.

**Services** (`lib/src/service/`): app-wide services, one file per service. The long-running ones are started in `initState()` in `chessdotstock_app.dart`.

**UI events**: the model layer emits `UiEvent`s on `uiEventBusProvider`
(`lib/src/model/ui_events.dart`); `UiEventCoordinator` (`lib/src/ui_event_coordinator.dart`),
started first in `initState()` in `chessdotstock_app.dart`, listens to them and shows them. The bus is deliberately limited to snackbars (`ShowErrorEvent`): navigation,
dialogs and confirmations belong at the view layer call site, not on the bus.

**Async**: the Stockfish engine runs on native threads and reports through ports. Never schedule
recursive microtasks (they starve the event queue and freeze the UI), and always cancel stream
subscriptions.

**Hot reload and hot restart are safe with an engine running** (multistockfish 0.7+): after a
change, reload the app even on a screen that runs Stockfish (analysis...).

## Coding Standards

- **Immutability (required)**: all fields `final` or `late final`. Use Freezed for data classes
  and `fast_immutable_collections` in public APIs (plain `List`/`Map` only in local scopes).
- **Strong typing**: prefer strong types over primitives (e.g., `Duration` instead of `int`).
- **Dot shorthand (Dart 3.10+)**: write `.foo` when the type can be inferred from context (enums,
  named constructors, static members, switch cases, widget properties): `Status current =
  .running;`, `mainAxisAlignment: .center`, `if (color == .red)`. The shorthand only works on the
  right side of `==` and cannot start an expression statement.
- **Functional style**: prefer collection `if`/`for` in list literals over building a list
  imperatively with `add`.
- **Widgets**: no functions returning widgets, no private widget used only once (inline it).

## Code Generation

Run `dart run build_runner build` (or `watch`) after modifying Freezed classes, JSON
serialization, or other annotated models. Generated files are NOT committed to git. Never edit
generated files: anything ending in `.g.dart`, `.freezed.dart`, or in `lib/l10n/`.
