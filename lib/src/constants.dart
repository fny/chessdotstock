import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const kLichessHost = String.fromEnvironment('LICHESS_HOST', defaultValue: 'lichess.org');

/// The websocket host used when the server could not tell which ones to use, or the one set with
/// `--dart-define=LICHESS_WS_HOST`, which overrides the hosts given by the server.
///
/// Defaults to the socket host of lichess.org and lichess.dev, and to [kLichessHost] itself for
/// any other server, such as a local one, which serves its websockets on the same host.
const kLichessWSHost = String.fromEnvironment(
  'LICHESS_WS_HOST',
  defaultValue: kLichessHost == 'lichess.org' || kLichessHost == 'lichess.dev'
      ? 'socket.$kLichessHost'
      : kLichessHost,
);

const kLichessCDNHost = String.fromEnvironment(
  'LICHESS_CDN_HOST',
  defaultValue: 'https://lichess.org',
);

const kLichessOpeningExplorerHost = String.fromEnvironment(
  'LICHESS_OPENING_EXPLORER_HOST',
  defaultValue: 'explorer.lichess.org',
);

const kLichessTablebaseHost = String.fromEnvironment(
  'LICHESS_TABLEBASE_HOST',
  defaultValue: 'tablebase.lichess.org',
);

const kSRIStorageKey = 'socket_random_identifier';

// UI
const double kCupertinoBarOpacity = 0.8;

const kGoldenRatio = 1.61803398875;

/// Use same box shadows as material widgets with elevation 1.
List<BoxShadow> get boardShadows =>
    defaultTargetPlatform == .iOS ? const <BoxShadow>[] : kElevationToShadow[1]!;

const kEmptyWidget = SizedBox.shrink();
const kTabletBoardTableSidePadding = 16.0;

/// Horizontal margin around the board on phones in portrait orientation, on screens where the board
/// does not span the whole screen width (analysis, learn, practice...).
///
/// It makes the board smaller, which leaves more vertical space below it.
const kPhoneBoardSideMargin = 12.0;

/// Horizontal margin around the board on phones with a short screen (`isShortVerticalScreen`) in
/// portrait orientation, wider than [kPhoneBoardSideMargin] to leave enough vertical space below
/// the board.
const kShortScreenBoardSideMargin = 32.0;

const kBottomBarHeight = 56.0;
const kMaterialPopupMenuMaxWidth = 500.0;

/// The threshold to detect screens with a small remaining height minus board.
const kSmallHeightMinusBoard = 200;

/// Whether the app asks Lichess for the evaluations that it stores ("cloud"), on the analysis
/// board and in the analysis of a game. Off as a test: everything is computed on the device.
///
/// Not a constant: the tests of the code that uses the cloud turn it on.
bool lichessCloudEnabled = false;
