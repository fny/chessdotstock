# ChessDotStock

An iOS app that loads the games of a chess.com player and analyzes them on the analysis board of Lichess, with Stockfish 19 on the device.

It is a modified copy of [Lichess Mobile](https://github.com/lichess-org/mobile). It is not affiliated with Lichess or Chess.com.

## What it does

- Loads the games of any chess.com username from the public chess.com API, newest first, and keeps them for offline use. For the current month it combines the two lists of chess.com, JSON and PGN, because each can be out of date for a while.
- Opens them on the Lichess analysis board: evaluation bar, engine lines, opening explorer, evaluation graph, accuracy, and "learn from your mistakes".
- Analyzes whole games ahead of time ("precompute") with the bundled Stockfish 19. The strength goes from 100k to 20M nodes per position, or a custom number of nodes, depth or time.
- Uses the public Lichess cloud evaluations for known openings (this can be turned off).
- Replaces an analysis by the one of the Lichess servers. The game must be imported to Lichess first, which makes it public, so the app asks before. Lichess only starts an analysis for a signed-in user, on its website.

The inaccuracies, mistakes, blunders and accuracy are computed with the same formulas as the Lichess server (`lib/src/model/chesscom/lila_analysis.dart`).

## Build

You need Xcode and Flutter (the version is in `.fvmrc`).

```bash
./scripts/fetch-nnue.sh          # the Stockfish network, about 100MB, not in git
flutter pub get
dart run build_runner build
flutter run --release            # on a connected iPhone
```

Choose your own team and bundle identifier in `ios/Runner.xcworkspace` to sign the app.

Use a release build to judge the speed: Stockfish is compiled without optimizations in debug builds, and the simulator only runs those. On the simulator, `FLUTTER_XCODE_GCC_OPTIMIZATION_LEVEL=3 flutter run` gives a fast engine.

If the build says that it cannot find the iOS SDK, the active developer directory is the one of the command line tools. Fix it with `sudo xcode-select -s /Applications/Xcode.app`.

## Tests

```bash
flutter test
flutter test integration_test -d <device> --dart-define=PLAYER=<username>   # uses the real servers
```

## Differences with Lichess Mobile

Made from commit `272c59a58284cb3646a6259669f8724af4ec3f67` (version 0.33.1).

- New: `lib/src/chessdotstock_app.dart`, `lib/src/model/chesscom/`, `lib/src/view/chesscom/`, `lib/src/service/local_analysis_service.dart`.
- Kept: the analysis board, the engine, the opening explorer, the endgame tablebase, the board and sound settings, and the widgets they need.
- Removed: everything else, with its tests. That is accounts, play, puzzles, studies, tournaments, broadcasts, the board editor, notifications, Firebase, the Android project, the home screen widgets, and the Maia opponents.
- Translations: only the strings that the app uses were kept. The text that is new in this app was translated by machine into 30 languages, along with the strings that Lichess lacks in them, and has not been reviewed by native speakers. In the other languages, it is in English.

## Releases

Each release has a tag, `v` and its version in `pubspec.yaml`: the app links to the code of its own version. Push the tag before the app is distributed.

## License

GPL-3.0 or later, like Lichess Mobile and Stockfish: see [LICENSE](LICENSE). If you distribute the app, you must offer its source code. Some pieces, boards and sounds have their own licenses: see [COPYING.md](COPYING.md).
