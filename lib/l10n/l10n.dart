import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'l10n_af.dart';
import 'l10n_ar.dart';
import 'l10n_az.dart';
import 'l10n_be.dart';
import 'l10n_bg.dart';
import 'l10n_bn.dart';
import 'l10n_bs.dart';
import 'l10n_ca.dart';
import 'l10n_cs.dart';
import 'l10n_da.dart';
import 'l10n_de.dart';
import 'l10n_el.dart';
import 'l10n_en.dart';
import 'l10n_eo.dart';
import 'l10n_es.dart';
import 'l10n_et.dart';
import 'l10n_eu.dart';
import 'l10n_fa.dart';
import 'l10n_fi.dart';
import 'l10n_fr.dart';
import 'l10n_gl.dart';
import 'l10n_gsw.dart';
import 'l10n_he.dart';
import 'l10n_hi.dart';
import 'l10n_hr.dart';
import 'l10n_hu.dart';
import 'l10n_hy.dart';
import 'l10n_id.dart';
import 'l10n_it.dart';
import 'l10n_ja.dart';
import 'l10n_kk.dart';
import 'l10n_ko.dart';
import 'l10n_lt.dart';
import 'l10n_lv.dart';
import 'l10n_mk.dart';
import 'l10n_nb.dart';
import 'l10n_nl.dart';
import 'l10n_pl.dart';
import 'l10n_pt.dart';
import 'l10n_ro.dart';
import 'l10n_ru.dart';
import 'l10n_sk.dart';
import 'l10n_sl.dart';
import 'l10n_sq.dart';
import 'l10n_sr.dart';
import 'l10n_sv.dart';
import 'l10n_tr.dart';
import 'l10n_uk.dart';
import 'l10n_uz.dart';
import 'l10n_vi.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('af'),
    Locale('ar'),
    Locale('az'),
    Locale('be'),
    Locale('bg'),
    Locale('bn'),
    Locale('bs'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('eo'),
    Locale('es'),
    Locale('et'),
    Locale('eu'),
    Locale('fa'),
    Locale('fi'),
    Locale('fr'),
    Locale('gl'),
    Locale('gsw'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('hy'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('kk'),
    Locale('ko'),
    Locale('lt'),
    Locale('lv'),
    Locale('mk'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sq'),
    Locale('sr'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
    Locale('uz'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW')
  ];

  /// No description provided for @mobileAmoledBlack.
  ///
  /// In en, this message translates to:
  /// **'Amoled black'**
  String get mobileAmoledBlack;

  /// No description provided for @mobileAreYouSureDownloadNnue.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to download the NNUE file ({param})?'**
  String mobileAreYouSureDownloadNnue(String param);

  /// No description provided for @mobileBoardPositionLandscape.
  ///
  /// In en, this message translates to:
  /// **'Board position in landscape mode'**
  String get mobileBoardPositionLandscape;

  /// No description provided for @mobileBoardSettings.
  ///
  /// In en, this message translates to:
  /// **'Board settings'**
  String get mobileBoardSettings;

  /// No description provided for @mobileChessEngine.
  ///
  /// In en, this message translates to:
  /// **'Chess engine'**
  String get mobileChessEngine;

  /// No description provided for @mobileChooseCustomBackground.
  ///
  /// In en, this message translates to:
  /// **'Choose a custom background'**
  String get mobileChooseCustomBackground;

  /// No description provided for @mobileClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get mobileClearButton;

  /// No description provided for @mobileCustomizeButton.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get mobileCustomizeButton;

  /// No description provided for @mobileNextMistake.
  ///
  /// In en, this message translates to:
  /// **'Next mistake'**
  String get mobileNextMistake;

  /// No description provided for @mobileOkButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get mobileOkButton;

  /// No description provided for @mobileOpeningExplorerNotAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Opening Explorer is not available offline.'**
  String get mobileOpeningExplorerNotAvailableOffline;

  /// No description provided for @mobilePgnCopied.
  ///
  /// In en, this message translates to:
  /// **'PGN copied.'**
  String get mobilePgnCopied;

  /// No description provided for @mobilePositionLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get mobilePositionLeft;

  /// No description provided for @mobilePositionRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get mobilePositionRight;

  /// No description provided for @mobilePrefMagnifyDraggedPiece.
  ///
  /// In en, this message translates to:
  /// **'Magnify dragged piece'**
  String get mobilePrefMagnifyDraggedPiece;

  /// No description provided for @mobilePreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get mobilePreviousPage;

  /// No description provided for @mobileServerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Server analysis'**
  String get mobileServerAnalysis;

  /// No description provided for @mobileSettingsCustomBackgroundPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get mobileSettingsCustomBackgroundPresets;

  /// No description provided for @mobileSettingsDrawnShapeColor.
  ///
  /// In en, this message translates to:
  /// **'Drawn shape color'**
  String get mobileSettingsDrawnShapeColor;

  /// No description provided for @mobileSettingsDrawnShapeColorHelp.
  ///
  /// In en, this message translates to:
  /// **'This color is used for shapes drawn by hand using two fingers.'**
  String get mobileSettingsDrawnShapeColorHelp;

  /// No description provided for @mobileSettingsPickAnImageSwipeToDisplay.
  ///
  /// In en, this message translates to:
  /// **'Swipe to display other backgrounds'**
  String get mobileSettingsPickAnImageSwipeToDisplay;

  /// No description provided for @mobileSettingsPieceShiftMethodEither.
  ///
  /// In en, this message translates to:
  /// **'Either tap or drag'**
  String get mobileSettingsPieceShiftMethodEither;

  /// No description provided for @mobileSettingsPieceShiftMethodTapTwoSquares.
  ///
  /// In en, this message translates to:
  /// **'Tap two squares'**
  String get mobileSettingsPieceShiftMethodTapTwoSquares;

  /// No description provided for @mobileSettingsShapeDrawing.
  ///
  /// In en, this message translates to:
  /// **'Shape drawing'**
  String get mobileSettingsShapeDrawing;

  /// No description provided for @mobileSettingsShapeDrawingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draw shapes using two fingers: maintain one finger on an empty square and drag another finger to draw a shape.'**
  String get mobileSettingsShapeDrawingSubtitle;

  /// No description provided for @mobileSettingsShowBorder.
  ///
  /// In en, this message translates to:
  /// **'Show border'**
  String get mobileSettingsShowBorder;

  /// No description provided for @mobileSettingsTouchFeedback.
  ///
  /// In en, this message translates to:
  /// **'Touch feedback'**
  String get mobileSettingsTouchFeedback;

  /// No description provided for @mobileSettingsTouchFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When enabled, the device will vibrate shortly when you move or capture a piece.'**
  String get mobileSettingsTouchFeedbackSubtitle;

  /// No description provided for @mobileShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get mobileShare;

  /// No description provided for @mobileShareGamePGN.
  ///
  /// In en, this message translates to:
  /// **'Share PGN'**
  String get mobileShareGamePGN;

  /// No description provided for @mobileShareGameURL.
  ///
  /// In en, this message translates to:
  /// **'Share game URL'**
  String get mobileShareGameURL;

  /// No description provided for @mobileShareLocalAnalysisPgn.
  ///
  /// In en, this message translates to:
  /// **'Share local analysis PGN'**
  String get mobileShareLocalAnalysisPgn;

  /// No description provided for @mobileSharePositionAsFEN.
  ///
  /// In en, this message translates to:
  /// **'Share position as FEN'**
  String get mobileSharePositionAsFEN;

  /// No description provided for @mobileShowComments.
  ///
  /// In en, this message translates to:
  /// **'Show comments'**
  String get mobileShowComments;

  /// No description provided for @mobileShowEngineLines.
  ///
  /// In en, this message translates to:
  /// **'Show engine lines'**
  String get mobileShowEngineLines;

  /// No description provided for @mobileShowEvaluationGauge.
  ///
  /// In en, this message translates to:
  /// **'Show evaluation gauge'**
  String get mobileShowEvaluationGauge;

  /// No description provided for @mobileSmallBoard.
  ///
  /// In en, this message translates to:
  /// **'Small board'**
  String get mobileSmallBoard;

  /// No description provided for @mobileSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get mobileSomethingWentWrong;

  /// No description provided for @mobileStopShowingThreat.
  ///
  /// In en, this message translates to:
  /// **'Stop showing threat'**
  String get mobileStopShowingThreat;

  /// No description provided for @mobileTablebaseOffline.
  ///
  /// In en, this message translates to:
  /// **'Tablebase is not available offline.'**
  String get mobileTablebaseOffline;

  /// No description provided for @mobileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get mobileTheme;

  /// No description provided for @preferencesDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get preferencesDisplay;

  /// No description provided for @preferencesPieceAnimation.
  ///
  /// In en, this message translates to:
  /// **'Piece animation'**
  String get preferencesPieceAnimation;

  /// No description provided for @preferencesBoardHighlights.
  ///
  /// In en, this message translates to:
  /// **'Board highlights (last move and check)'**
  String get preferencesBoardHighlights;

  /// No description provided for @preferencesPieceDestinations.
  ///
  /// In en, this message translates to:
  /// **'Piece destinations (valid moves and premoves)'**
  String get preferencesPieceDestinations;

  /// No description provided for @preferencesBoardCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Board coordinates (A-H, 1-8)'**
  String get preferencesBoardCoordinates;

  /// No description provided for @preferencesPgnPieceNotation.
  ///
  /// In en, this message translates to:
  /// **'Move notation'**
  String get preferencesPgnPieceNotation;

  /// No description provided for @preferencesChessPieceSymbol.
  ///
  /// In en, this message translates to:
  /// **'Chess piece symbol'**
  String get preferencesChessPieceSymbol;

  /// No description provided for @preferencesPgnLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter (K, Q, R, B, N)'**
  String get preferencesPgnLetter;

  /// No description provided for @preferencesHowDoYouMovePieces.
  ///
  /// In en, this message translates to:
  /// **'How do you move pieces?'**
  String get preferencesHowDoYouMovePieces;

  /// No description provided for @preferencesDragPiece.
  ///
  /// In en, this message translates to:
  /// **'Drag a piece'**
  String get preferencesDragPiece;

  /// No description provided for @puzzleGoodMove.
  ///
  /// In en, this message translates to:
  /// **'Good move'**
  String get puzzleGoodMove;

  /// No description provided for @puzzleBestMove.
  ///
  /// In en, this message translates to:
  /// **'Best move!'**
  String get puzzleBestMove;

  /// No description provided for @puzzleNotTheMove.
  ///
  /// In en, this message translates to:
  /// **'That\'s not the move!'**
  String get puzzleNotTheMove;

  /// No description provided for @settingsSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsSettings;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate'**
  String get checkmate;

  /// No description provided for @stalemate.
  ///
  /// In en, this message translates to:
  /// **'Stalemate'**
  String get stalemate;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @whiteIsVictorious.
  ///
  /// In en, this message translates to:
  /// **'White is victorious'**
  String get whiteIsVictorious;

  /// No description provided for @blackIsVictorious.
  ///
  /// In en, this message translates to:
  /// **'Black is victorious'**
  String get blackIsVictorious;

  /// No description provided for @cheatDetected.
  ///
  /// In en, this message translates to:
  /// **'Cheat Detected'**
  String get cheatDetected;

  /// No description provided for @kingInTheCenter.
  ///
  /// In en, this message translates to:
  /// **'King in the center'**
  String get kingInTheCenter;

  /// No description provided for @threeChecks.
  ///
  /// In en, this message translates to:
  /// **'Three checks'**
  String get threeChecks;

  /// No description provided for @raceFinished.
  ///
  /// In en, this message translates to:
  /// **'Race finished'**
  String get raceFinished;

  /// No description provided for @variantEnding.
  ///
  /// In en, this message translates to:
  /// **'Variant ending'**
  String get variantEnding;

  /// No description provided for @whiteResigned.
  ///
  /// In en, this message translates to:
  /// **'White resigned'**
  String get whiteResigned;

  /// No description provided for @blackResigned.
  ///
  /// In en, this message translates to:
  /// **'Black resigned'**
  String get blackResigned;

  /// No description provided for @whiteLeftTheGame.
  ///
  /// In en, this message translates to:
  /// **'White left the game'**
  String get whiteLeftTheGame;

  /// No description provided for @blackLeftTheGame.
  ///
  /// In en, this message translates to:
  /// **'Black left the game'**
  String get blackLeftTheGame;

  /// No description provided for @whiteDidntMove.
  ///
  /// In en, this message translates to:
  /// **'White didn\'t move'**
  String get whiteDidntMove;

  /// No description provided for @blackDidntMove.
  ///
  /// In en, this message translates to:
  /// **'Black didn\'t move'**
  String get blackDidntMove;

  /// No description provided for @requestAComputerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Request a computer analysis'**
  String get requestAComputerAnalysis;

  /// No description provided for @computerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Computer analysis'**
  String get computerAnalysis;

  /// No description provided for @computerAnalysisDisabled.
  ///
  /// In en, this message translates to:
  /// **'Computer analysis disabled'**
  String get computerAnalysisDisabled;

  /// No description provided for @analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis board'**
  String get analysis;

  /// No description provided for @depthX.
  ///
  /// In en, this message translates to:
  /// **'Depth {param}'**
  String depthX(String param);

  /// No description provided for @loadingEngine.
  ///
  /// In en, this message translates to:
  /// **'Loading engine...'**
  String get loadingEngine;

  /// No description provided for @calculatingMoves.
  ///
  /// In en, this message translates to:
  /// **'Calculating moves...'**
  String get calculatingMoves;

  /// No description provided for @cloudAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Cloud analysis'**
  String get cloudAnalysis;

  /// No description provided for @goDeeper.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get goDeeper;

  /// No description provided for @showThreat.
  ///
  /// In en, this message translates to:
  /// **'Show threat'**
  String get showThreat;

  /// No description provided for @toggleLocalEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Toggle local evaluation'**
  String get toggleLocalEvaluation;

  /// No description provided for @promoteVariation.
  ///
  /// In en, this message translates to:
  /// **'Promote variation'**
  String get promoteVariation;

  /// No description provided for @makeMainLine.
  ///
  /// In en, this message translates to:
  /// **'Make main line'**
  String get makeMainLine;

  /// No description provided for @deleteFromHere.
  ///
  /// In en, this message translates to:
  /// **'Delete from here'**
  String get deleteFromHere;

  /// No description provided for @collapseVariations.
  ///
  /// In en, this message translates to:
  /// **'Collapse variations'**
  String get collapseVariations;

  /// No description provided for @copyVariationPgn.
  ///
  /// In en, this message translates to:
  /// **'Copy variation PGN'**
  String get copyVariationPgn;

  /// No description provided for @copyMainLinePgn.
  ///
  /// In en, this message translates to:
  /// **'Copy main line PGN'**
  String get copyMainLinePgn;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @insufficientMaterial.
  ///
  /// In en, this message translates to:
  /// **'Insufficient material'**
  String get insufficientMaterial;

  /// No description provided for @pawnMove.
  ///
  /// In en, this message translates to:
  /// **'Pawn move'**
  String get pawnMove;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @winning.
  ///
  /// In en, this message translates to:
  /// **'Winning'**
  String get winning;

  /// No description provided for @losing.
  ///
  /// In en, this message translates to:
  /// **'Losing'**
  String get losing;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @whiteDrawBlack.
  ///
  /// In en, this message translates to:
  /// **'White / Draw / Black'**
  String get whiteDrawBlack;

  /// No description provided for @recentGames.
  ///
  /// In en, this message translates to:
  /// **'Recent games'**
  String get recentGames;

  /// No description provided for @topGames.
  ///
  /// In en, this message translates to:
  /// **'Top games'**
  String get topGames;

  /// No description provided for @noGameFound.
  ///
  /// In en, this message translates to:
  /// **'No games found'**
  String get noGameFound;

  /// No description provided for @maxDepthReached.
  ///
  /// In en, this message translates to:
  /// **'Max depth reached!'**
  String get maxDepthReached;

  /// No description provided for @openingExplorer.
  ///
  /// In en, this message translates to:
  /// **'Opening explorer'**
  String get openingExplorer;

  /// No description provided for @winPreventedBy50MoveRule.
  ///
  /// In en, this message translates to:
  /// **'Win prevented by 50-move rule'**
  String get winPreventedBy50MoveRule;

  /// No description provided for @lossSavedBy50MoveRule.
  ///
  /// In en, this message translates to:
  /// **'Loss prevented by 50-move rule'**
  String get lossSavedBy50MoveRule;

  /// No description provided for @unknownDueToRounding.
  ///
  /// In en, this message translates to:
  /// **'Due to possible rounding of DTZ values in Syzygy tablebases, a win/loss is only guaranteed if the recommended tablebase line has been followed since the last capture or pawn move.'**
  String get unknownDueToRounding;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @bestMoveArrow.
  ///
  /// In en, this message translates to:
  /// **'Best move arrow'**
  String get bestMoveArrow;

  /// No description provided for @multipleLines.
  ///
  /// In en, this message translates to:
  /// **'Multiple lines'**
  String get multipleLines;

  /// No description provided for @searchTime.
  ///
  /// In en, this message translates to:
  /// **'Search time'**
  String get searchTime;

  /// No description provided for @searchTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Set time to evaluate fresh positions'**
  String get searchTimeDescription;

  /// No description provided for @moveTimes.
  ///
  /// In en, this message translates to:
  /// **'Move times'**
  String get moveTimes;

  /// No description provided for @flipBoard.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get flipBoard;

  /// No description provided for @engineSettings.
  ///
  /// In en, this message translates to:
  /// **'Engine settings'**
  String get engineSettings;

  /// No description provided for @threefoldRepetition.
  ///
  /// In en, this message translates to:
  /// **'Threefold repetition'**
  String get threefoldRepetition;

  /// No description provided for @drawClaimed.
  ///
  /// In en, this message translates to:
  /// **'Draw claimed'**
  String get drawClaimed;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get draw;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @correspondence.
  ///
  /// In en, this message translates to:
  /// **'Correspondence'**
  String get correspondence;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @whiteRanOutOfTime.
  ///
  /// In en, this message translates to:
  /// **'White ran out of time'**
  String get whiteRanOutOfTime;

  /// No description provided for @blackRanOutOfTime.
  ///
  /// In en, this message translates to:
  /// **'Black ran out of time'**
  String get blackRanOutOfTime;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @playingRightNow.
  ///
  /// In en, this message translates to:
  /// **'Playing right now'**
  String get playingRightNow;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @gameAborted.
  ///
  /// In en, this message translates to:
  /// **'Game aborted'**
  String get gameAborted;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @casual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get casual;

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get rated;

  /// No description provided for @openingExplorerAndTablebase.
  ///
  /// In en, this message translates to:
  /// **'Opening explorer & tablebase'**
  String get openingExplorerAndTablebase;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get advancedSettings;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @movesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Moves played'**
  String get movesPlayed;

  /// No description provided for @startPosition.
  ///
  /// In en, this message translates to:
  /// **'Starting position'**
  String get startPosition;

  /// No description provided for @inlineNotation.
  ///
  /// In en, this message translates to:
  /// **'Inline notation'**
  String get inlineNotation;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @averageCentipawnLoss.
  ///
  /// In en, this message translates to:
  /// **'Average centipawn loss'**
  String get averageCentipawnLoss;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @toggleGlyphAnnotations.
  ///
  /// In en, this message translates to:
  /// **'Toggle move annotations'**
  String get toggleGlyphAnnotations;

  /// No description provided for @viewTheSolution.
  ///
  /// In en, this message translates to:
  /// **'View the solution'**
  String get viewTheSolution;

  /// No description provided for @anonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @deviceTheme.
  ///
  /// In en, this message translates to:
  /// **'Device theme'**
  String get deviceTheme;

  /// No description provided for @board.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get board;

  /// No description provided for @boardReset.
  ///
  /// In en, this message translates to:
  /// **'Reset colors to default'**
  String get boardReset;

  /// No description provided for @pieceSet.
  ///
  /// In en, this message translates to:
  /// **'Piece set'**
  String get pieceSet;

  /// No description provided for @bestWasX.
  ///
  /// In en, this message translates to:
  /// **'Best was {param}'**
  String bestWasX(String param);

  /// No description provided for @evaluatingYourMove.
  ///
  /// In en, this message translates to:
  /// **'Evaluating your move ...'**
  String get evaluatingYourMove;

  /// No description provided for @learnFromYourMistakes.
  ///
  /// In en, this message translates to:
  /// **'Learn from your mistakes'**
  String get learnFromYourMistakes;

  /// No description provided for @skipThisMove.
  ///
  /// In en, this message translates to:
  /// **'Skip this move'**
  String get skipThisMove;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @xWasPlayed.
  ///
  /// In en, this message translates to:
  /// **'{param} was played'**
  String xWasPlayed(String param);

  /// No description provided for @findBetterMoveForWhite.
  ///
  /// In en, this message translates to:
  /// **'Find a better move for white'**
  String get findBetterMoveForWhite;

  /// No description provided for @findBetterMoveForBlack.
  ///
  /// In en, this message translates to:
  /// **'Find a better move for black'**
  String get findBetterMoveForBlack;

  /// No description provided for @youCanDoBetter.
  ///
  /// In en, this message translates to:
  /// **'You can do better'**
  String get youCanDoBetter;

  /// No description provided for @tryAnotherMoveForWhite.
  ///
  /// In en, this message translates to:
  /// **'Try another move for white'**
  String get tryAnotherMoveForWhite;

  /// No description provided for @tryAnotherMoveForBlack.
  ///
  /// In en, this message translates to:
  /// **'Try another move for black'**
  String get tryAnotherMoveForBlack;

  /// No description provided for @solution.
  ///
  /// In en, this message translates to:
  /// **'Solution'**
  String get solution;

  /// No description provided for @noMistakesFoundForWhite.
  ///
  /// In en, this message translates to:
  /// **'No significant mistakes found for White'**
  String get noMistakesFoundForWhite;

  /// No description provided for @noMistakesFoundForBlack.
  ///
  /// In en, this message translates to:
  /// **'No significant mistakes found for Black'**
  String get noMistakesFoundForBlack;

  /// No description provided for @doneReviewingWhiteMistakes.
  ///
  /// In en, this message translates to:
  /// **'Done reviewing white\'s mistakes'**
  String get doneReviewingWhiteMistakes;

  /// No description provided for @doneReviewingBlackMistakes.
  ///
  /// In en, this message translates to:
  /// **'Done reviewing black\'s mistakes'**
  String get doneReviewingBlackMistakes;

  /// No description provided for @doItAgain.
  ///
  /// In en, this message translates to:
  /// **'Do it again'**
  String get doItAgain;

  /// No description provided for @reviewWhiteMistakes.
  ///
  /// In en, this message translates to:
  /// **'Review white\'s mistakes'**
  String get reviewWhiteMistakes;

  /// No description provided for @reviewBlackMistakes.
  ///
  /// In en, this message translates to:
  /// **'Review black\'s mistakes'**
  String get reviewBlackMistakes;

  /// No description provided for @advantage.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get advantage;

  /// No description provided for @opening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get opening;

  /// No description provided for @middlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get middlegame;

  /// No description provided for @endgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get endgame;

  /// No description provided for @ultraBullet.
  ///
  /// In en, this message translates to:
  /// **'UltraBullet'**
  String get ultraBullet;

  /// No description provided for @bullet.
  ///
  /// In en, this message translates to:
  /// **'Bullet'**
  String get bullet;

  /// No description provided for @blitz.
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get blitz;

  /// No description provided for @rapid.
  ///
  /// In en, this message translates to:
  /// **'Rapid'**
  String get rapid;

  /// No description provided for @classical.
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get classical;

  /// No description provided for @since.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get since;

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get until;

  /// No description provided for @numberBlunders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} Blunder} other{{count} Blunders}}'**
  String numberBlunders(int count);

  /// No description provided for @numberMistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} Mistake} other{{count} Mistakes}}'**
  String numberMistakes(int count);

  /// No description provided for @numberInaccuracies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} Inaccuracy} other{{count} Inaccuracies}}'**
  String numberInaccuracies(int count);

  /// No description provided for @nbDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day} other{{count} days}}'**
  String nbDays(int count);

  /// No description provided for @nbSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} second} other{{count} seconds}}'**
  String nbSeconds(int count);

  /// No description provided for @studyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get studyRemove;

  /// No description provided for @studyPgnTags.
  ///
  /// In en, this message translates to:
  /// **'PGN tags'**
  String get studyPgnTags;

  /// No description provided for @studyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get studyNext;

  /// No description provided for @studyBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get studyBack;

  /// No description provided for @timeagoRightNow.
  ///
  /// In en, this message translates to:
  /// **'right now'**
  String get timeagoRightNow;

  /// No description provided for @timeagoInNbSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} second} other{in {count} seconds}}'**
  String timeagoInNbSeconds(int count);

  /// No description provided for @timeagoInNbMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} minute} other{in {count} minutes}}'**
  String timeagoInNbMinutes(int count);

  /// No description provided for @timeagoInNbHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} hour} other{in {count} hours}}'**
  String timeagoInNbHours(int count);

  /// No description provided for @timeagoInNbDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} day} other{in {count} days}}'**
  String timeagoInNbDays(int count);

  /// No description provided for @timeagoInNbWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} week} other{in {count} weeks}}'**
  String timeagoInNbWeeks(int count);

  /// No description provided for @timeagoInNbMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in {count} month} other{in {count} months}}'**
  String timeagoInNbMonths(int count);

  /// No description provided for @timeagoNbMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute ago} other{{count} minutes ago}}'**
  String timeagoNbMinutesAgo(int count);

  /// No description provided for @timeagoNbHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour ago} other{{count} hours ago}}'**
  String timeagoNbHoursAgo(int count);

  /// No description provided for @timeagoNbDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day ago} other{{count} days ago}}'**
  String timeagoNbDaysAgo(int count);

  /// No description provided for @timeagoNbWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} week ago} other{{count} weeks ago}}'**
  String timeagoNbWeeksAgo(int count);

  /// No description provided for @timeagoNbMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} month ago} other{{count} months ago}}'**
  String timeagoNbMonthsAgo(int count);

  /// No description provided for @variantStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get variantStandard;

  /// No description provided for @variantStandardTitle.
  ///
  /// In en, this message translates to:
  /// **'Standard rules of chess (FIDE)'**
  String get variantStandardTitle;

  /// No description provided for @variantChess960.
  ///
  /// In en, this message translates to:
  /// **'Chess960'**
  String get variantChess960;

  /// No description provided for @variantChess960Title.
  ///
  /// In en, this message translates to:
  /// **'The starting position of the home rank pieces is randomized.'**
  String get variantChess960Title;

  /// No description provided for @variantKingOfTheHill.
  ///
  /// In en, this message translates to:
  /// **'King of the Hill'**
  String get variantKingOfTheHill;

  /// No description provided for @variantKingOfTheHillTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your King to the center to win the game.'**
  String get variantKingOfTheHillTitle;

  /// No description provided for @variantThreeCheck.
  ///
  /// In en, this message translates to:
  /// **'Three-Check'**
  String get variantThreeCheck;

  /// No description provided for @variantThreeCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your opponent 3 times to win the game.'**
  String get variantThreeCheckTitle;

  /// No description provided for @variantAntichess.
  ///
  /// In en, this message translates to:
  /// **'Antichess'**
  String get variantAntichess;

  /// No description provided for @variantAntichessTitle.
  ///
  /// In en, this message translates to:
  /// **'Lose all your pieces (or get stalemated) to win the game.'**
  String get variantAntichessTitle;

  /// No description provided for @variantAtomic.
  ///
  /// In en, this message translates to:
  /// **'Atomic'**
  String get variantAtomic;

  /// No description provided for @variantAtomicTitle.
  ///
  /// In en, this message translates to:
  /// **'Nuke your opponent\'s king to win.'**
  String get variantAtomicTitle;

  /// No description provided for @variantHorde.
  ///
  /// In en, this message translates to:
  /// **'Horde'**
  String get variantHorde;

  /// No description provided for @variantHordeTitle.
  ///
  /// In en, this message translates to:
  /// **'One side has a large number of pawns, the other has a normal army.'**
  String get variantHordeTitle;

  /// No description provided for @variantRacingKings.
  ///
  /// In en, this message translates to:
  /// **'Racing Kings'**
  String get variantRacingKings;

  /// No description provided for @variantRacingKingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Get your king to the other side of the board to win.'**
  String get variantRacingKingsTitle;

  /// No description provided for @variantCrazyhouse.
  ///
  /// In en, this message translates to:
  /// **'Crazyhouse'**
  String get variantCrazyhouse;

  /// No description provided for @variantCrazyhouseTitle.
  ///
  /// In en, this message translates to:
  /// **'Captured pieces can be dropped back on the board instead of moving a piece.'**
  String get variantCrazyhouseTitle;

  /// No description provided for @variantFromPosition.
  ///
  /// In en, this message translates to:
  /// **'From Position'**
  String get variantFromPosition;

  /// No description provided for @variantFromPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Standard chess from a custom position'**
  String get variantFromPositionTitle;

  /// No description provided for @inaccuracy.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracy'**
  String get inaccuracy;

  /// No description provided for @mistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get mistake;

  /// No description provided for @blunder.
  ///
  /// In en, this message translates to:
  /// **'Blunder'**
  String get blunder;

  /// No description provided for @victory.
  ///
  /// In en, this message translates to:
  /// **'Victory'**
  String get victory;

  /// No description provided for @defeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get defeat;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze Chess.com Games with Stockfish'**
  String get appTitle;

  /// No description provided for @appRunsOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Runs on your device'**
  String get appRunsOnDevice;

  /// No description provided for @appUsername.
  ///
  /// In en, this message translates to:
  /// **'Chess.com username'**
  String get appUsername;

  /// No description provided for @appLoadGames.
  ///
  /// In en, this message translates to:
  /// **'Load games'**
  String get appLoadGames;

  /// No description provided for @appUsernameRules.
  ///
  /// In en, this message translates to:
  /// **'A username only has letters, digits, - and _.'**
  String get appUsernameRules;

  /// No description provided for @appPlayerNotFound.
  ///
  /// In en, this message translates to:
  /// **'There is no player named “{param}” on Chess.com.'**
  String appPlayerNotFound(String param);

  /// No description provided for @appSwitchPlayer.
  ///
  /// In en, this message translates to:
  /// **'Switch player'**
  String get appSwitchPlayer;

  /// No description provided for @appAnotherUsername.
  ///
  /// In en, this message translates to:
  /// **'Another Chess.com username'**
  String get appAnotherUsername;

  /// No description provided for @appAddPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get appAddPlayer;

  /// No description provided for @appGamesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'The games could not be loaded from Chess.com. Check your connection.'**
  String get appGamesNotLoaded;

  /// No description provided for @appAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get appAll;

  /// No description provided for @appDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get appDaily;

  /// No description provided for @appOffline.
  ///
  /// In en, this message translates to:
  /// **'Chess.com is out of reach: these are the games already on this device.'**
  String get appOffline;

  /// No description provided for @appLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last updated by Chess.com: {param}'**
  String appLastUpdate(String param);

  /// No description provided for @appAllGamesShown.
  ///
  /// In en, this message translates to:
  /// **'These are all the games.'**
  String get appAllGamesShown;

  /// No description provided for @appNoRecentGames.
  ///
  /// In en, this message translates to:
  /// **'No recent games.'**
  String get appNoRecentGames;

  /// No description provided for @appNoOtherRecentGames.
  ///
  /// In en, this message translates to:
  /// **'No other recent games.'**
  String get appNoOtherRecentGames;

  /// No description provided for @appOlderGamesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Older games could not be loaded.'**
  String get appOlderGamesNotLoaded;

  /// No description provided for @appLookFurtherBack.
  ///
  /// In en, this message translates to:
  /// **'Look further back'**
  String get appLookFurtherBack;

  /// No description provided for @appNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get appNotSupported;

  /// No description provided for @appAnalyzeGame.
  ///
  /// In en, this message translates to:
  /// **'Analyze this game'**
  String get appAnalyzeGame;

  /// No description provided for @appCancelAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Cancel the analysis'**
  String get appCancelAnalysis;

  /// No description provided for @appOpenOnChessCom.
  ///
  /// In en, this message translates to:
  /// **'Open on Chess.com'**
  String get appOpenOnChessCom;

  /// No description provided for @appPausedForBoard.
  ///
  /// In en, this message translates to:
  /// **'Paused while the board uses the engine'**
  String get appPausedForBoard;

  /// No description provided for @appAnalyzingPosition.
  ///
  /// In en, this message translates to:
  /// **'Analyzing position {current} of {total}'**
  String appAnalyzingPosition(String current, String total);

  /// No description provided for @appAnalyzingGame.
  ///
  /// In en, this message translates to:
  /// **'Analyzing game {current} of {total}'**
  String appAnalyzingGame(String current, String total);

  /// No description provided for @appLichessCloud.
  ///
  /// In en, this message translates to:
  /// **'Lichess cloud'**
  String get appLichessCloud;

  /// No description provided for @appWaitingForTurn.
  ///
  /// In en, this message translates to:
  /// **'This game is waiting for its turn.'**
  String get appWaitingForTurn;

  /// No description provided for @appAnalyzeNow.
  ///
  /// In en, this message translates to:
  /// **'Analyze it now'**
  String get appAnalyzeNow;

  /// No description provided for @appAnalysisBy.
  ///
  /// In en, this message translates to:
  /// **'Analysis by {param}'**
  String appAnalysisBy(String param);

  /// No description provided for @appAnalyzeAgain.
  ///
  /// In en, this message translates to:
  /// **'Analyze again: {param}'**
  String appAnalyzeAgain(String param);

  /// No description provided for @appChangeLevel.
  ///
  /// In en, this message translates to:
  /// **'Change the level'**
  String get appChangeLevel;

  /// No description provided for @appGetLichessAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Get the analysis from Lichess'**
  String get appGetLichessAnalysis;

  /// No description provided for @appAnalysisLevel.
  ///
  /// In en, this message translates to:
  /// **'Analysis Level'**
  String get appAnalysisLevel;

  /// No description provided for @appLevelQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get appLevelQuick;

  /// No description provided for @appLevelQuickInfo.
  ///
  /// In en, this message translates to:
  /// **'Finds the obvious mistakes'**
  String get appLevelQuickInfo;

  /// No description provided for @appLevelStandardInfo.
  ///
  /// In en, this message translates to:
  /// **'A good balance'**
  String get appLevelStandardInfo;

  /// No description provided for @appLevelStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get appLevelStrong;

  /// No description provided for @appLevelStrongInfo.
  ///
  /// In en, this message translates to:
  /// **'Similar to a Lichess analysis'**
  String get appLevelStrongInfo;

  /// No description provided for @appLevelDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get appLevelDeep;

  /// No description provided for @appLevelDeepInfo.
  ///
  /// In en, this message translates to:
  /// **'For complex positions'**
  String get appLevelDeepInfo;

  /// No description provided for @appLevelMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get appLevelMaximum;

  /// No description provided for @appLevelMaximumInfo.
  ///
  /// In en, this message translates to:
  /// **'Slow, and hard on the battery'**
  String get appLevelMaximumInfo;

  /// No description provided for @appLevelCustomInfo.
  ///
  /// In en, this message translates to:
  /// **'Set your own limit'**
  String get appLevelCustomInfo;

  /// No description provided for @appCustomLimit.
  ///
  /// In en, this message translates to:
  /// **'Custom limit'**
  String get appCustomLimit;

  /// No description provided for @appNodes.
  ///
  /// In en, this message translates to:
  /// **'Nodes'**
  String get appNodes;

  /// No description provided for @appNodesX.
  ///
  /// In en, this message translates to:
  /// **'{param} nodes'**
  String appNodesX(String param);

  /// No description provided for @appNodesPerPosition.
  ///
  /// In en, this message translates to:
  /// **'Nodes per position'**
  String get appNodesPerPosition;

  /// No description provided for @appNodesPerPositionX.
  ///
  /// In en, this message translates to:
  /// **'{param} nodes per position'**
  String appNodesPerPositionX(String param);

  /// No description provided for @appDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get appDepth;

  /// No description provided for @appTimePerPosition.
  ///
  /// In en, this message translates to:
  /// **'Time per position'**
  String get appTimePerPosition;

  /// No description provided for @appPerPositionX.
  ///
  /// In en, this message translates to:
  /// **'{param} per position'**
  String appPerPositionX(String param);

  /// No description provided for @appComputing.
  ///
  /// In en, this message translates to:
  /// **'Computing'**
  String get appComputing;

  /// No description provided for @appProcessorCores.
  ///
  /// In en, this message translates to:
  /// **'Processor cores'**
  String get appProcessorCores;

  /// No description provided for @appProcessorCoresInfo.
  ///
  /// In en, this message translates to:
  /// **'More cores are faster, and use more battery.'**
  String get appProcessorCoresInfo;

  /// No description provided for @appProcessorCoresShared.
  ///
  /// In en, this message translates to:
  /// **'Also used by the analysis board.'**
  String get appProcessorCoresShared;

  /// No description provided for @appUseLichessCloud.
  ///
  /// In en, this message translates to:
  /// **'Use the Lichess cloud'**
  String get appUseLichessCloud;

  /// No description provided for @appUseLichessCloudInfo.
  ///
  /// In en, this message translates to:
  /// **'Takes deep evaluations of known openings from lichess.org instead of computing them. The positions are sent to Lichess, without your name.'**
  String get appUseLichessCloudInfo;

  /// No description provided for @appImportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Import this game to Lichess?'**
  String get appImportQuestion;

  /// No description provided for @appImportInfo.
  ///
  /// In en, this message translates to:
  /// **'Lichess can analyze the game on its servers, but it needs a copy of it. Anyone with the address of the copy will be able to see it, and it cannot be deleted.'**
  String get appImportInfo;

  /// No description provided for @appImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get appImport;

  /// No description provided for @appLichessAnalysisReceived.
  ///
  /// In en, this message translates to:
  /// **'This is now the analysis from Lichess.'**
  String get appLichessAnalysisReceived;

  /// No description provided for @appNotAnalyzedYet.
  ///
  /// In en, this message translates to:
  /// **'Not analyzed yet'**
  String get appNotAnalyzedYet;

  /// No description provided for @appNotAnalyzedYetInfo.
  ///
  /// In en, this message translates to:
  /// **'Open the game on Lichess, sign in, and tap “{param}”. Once it is done, come back and get the analysis again.'**
  String appNotAnalyzedYetInfo(String param);

  /// No description provided for @appOpenLichess.
  ///
  /// In en, this message translates to:
  /// **'Open Lichess'**
  String get appOpenLichess;

  /// No description provided for @appLichessTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests to Lichess. Try again in a minute.'**
  String get appLichessTooManyRequests;

  /// No description provided for @appLichessRefused.
  ///
  /// In en, this message translates to:
  /// **'Lichess refused the request ({param}).'**
  String appLichessRefused(String param);

  /// No description provided for @appLichessUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Lichess could not be reached.'**
  String get appLichessUnreachable;

  /// No description provided for @appAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get appAnalysis;

  /// No description provided for @appBoardEngine.
  ///
  /// In en, this message translates to:
  /// **'Analysis board engine'**
  String get appBoardEngine;

  /// No description provided for @appAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appAppearance;

  /// No description provided for @appData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get appData;

  /// No description provided for @appDeleteAnalyses.
  ///
  /// In en, this message translates to:
  /// **'Delete the analyses'**
  String get appDeleteAnalyses;

  /// No description provided for @appDeleteAllAnalyses.
  ///
  /// In en, this message translates to:
  /// **'Delete all the analyses'**
  String get appDeleteAllAnalyses;

  /// No description provided for @appAnalyzedGames.
  ///
  /// In en, this message translates to:
  /// **'Analyzed games: {param}'**
  String appAnalyzedGames(String param);

  /// No description provided for @appAboutInfo.
  ///
  /// In en, this message translates to:
  /// **'ChessDotStock is free software (GPL-3.0), made from the code of Lichess Mobile and with Stockfish. It is not affiliated with Lichess or Chess.com.'**
  String get appAboutInfo;

  /// No description provided for @appOriginalCode.
  ///
  /// In en, this message translates to:
  /// **'Original Lichess Mobile code'**
  String get appOriginalCode;

  /// No description provided for @appLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get appLicenses;

  /// No description provided for @appMovingPieces.
  ///
  /// In en, this message translates to:
  /// **'Moving pieces'**
  String get appMovingPieces;

  /// No description provided for @appSameAsDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as the device'**
  String get appSameAsDevice;

  /// No description provided for @appMasterGames.
  ///
  /// In en, this message translates to:
  /// **'Games of masters'**
  String get appMasterGames;

  /// No description provided for @appExplorerError.
  ///
  /// In en, this message translates to:
  /// **'Could not load opening explorer data.'**
  String get appExplorerError;

  /// No description provided for @appNotInTablebase.
  ///
  /// In en, this message translates to:
  /// **'Position not in tablebase.'**
  String get appNotInTablebase;

  /// No description provided for @appTablebaseError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tablebase data.'**
  String get appTablebaseError;

  /// No description provided for @appWinOr50MoveDraw.
  ///
  /// In en, this message translates to:
  /// **'Win or 50 move draw'**
  String get appWinOr50MoveDraw;

  /// No description provided for @appLossOr50MoveDraw.
  ///
  /// In en, this message translates to:
  /// **'Loss or 50 move draw'**
  String get appLossOr50MoveDraw;

  /// No description provided for @appDownloadingNnue.
  ///
  /// In en, this message translates to:
  /// **'Downloading NNUE file'**
  String get appDownloadingNnue;

  /// No description provided for @appDownloadNnue.
  ///
  /// In en, this message translates to:
  /// **'Download NNUE file'**
  String get appDownloadNnue;

  /// No description provided for @appDeleteNnue.
  ///
  /// In en, this message translates to:
  /// **'Delete unusable NNUE files'**
  String get appDeleteNnue;

  /// No description provided for @appDeleteNnueInfo.
  ///
  /// In en, this message translates to:
  /// **'Some NNUE files on this device cannot be used by the engine. Deleting them frees up space and lets you download them again.'**
  String get appDeleteNnueInfo;

  /// No description provided for @appEngineEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Engine evaluation'**
  String get appEngineEvaluation;

  /// No description provided for @appEngineStopped.
  ///
  /// In en, this message translates to:
  /// **'The chess engine stopped responding. Please restart the app to use it again.'**
  String get appEngineStopped;

  /// No description provided for @appGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get appGreen;

  /// No description provided for @appRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get appRed;

  /// No description provided for @appBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get appBlue;

  /// No description provided for @appYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get appYellow;

  /// No description provided for @appDimBoard.
  ///
  /// In en, this message translates to:
  /// **'Dim board in dark mode'**
  String get appDimBoard;

  /// No description provided for @appDimBoardInfo.
  ///
  /// In en, this message translates to:
  /// **'Not available while “{param}” is on'**
  String appDimBoardInfo(String param);

  /// No description provided for @appGameNotAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Could not analyze the game.'**
  String get appGameNotAnalyzed;

  /// No description provided for @appReasonNoMoves.
  ///
  /// In en, this message translates to:
  /// **'It has no moves.'**
  String get appReasonNoMoves;

  /// No description provided for @appReasonVariant.
  ///
  /// In en, this message translates to:
  /// **'This chess variant is not supported.'**
  String get appReasonVariant;

  /// No description provided for @appReasonUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This game could not be read.'**
  String get appReasonUnreadable;

  /// No description provided for @appReasonEngine.
  ///
  /// In en, this message translates to:
  /// **'The engine stopped.'**
  String get appReasonEngine;

  /// No description provided for @appMateUnavoidable.
  ///
  /// In en, this message translates to:
  /// **'Checkmate is now unavoidable'**
  String get appMateUnavoidable;

  /// No description provided for @appLostMate.
  ///
  /// In en, this message translates to:
  /// **'Lost forced checkmate sequence'**
  String get appLostMate;

  /// No description provided for @appLevelStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get appLevelStandard;

  /// No description provided for @appLevelCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get appLevelCustom;

  /// No description provided for @appTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get appTime;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['af', 'ar', 'az', 'be', 'bg', 'bn', 'bs', 'ca', 'cs', 'da', 'de', 'el', 'en', 'eo', 'es', 'et', 'eu', 'fa', 'fi', 'fr', 'gl', 'gsw', 'he', 'hi', 'hr', 'hu', 'hy', 'id', 'it', 'ja', 'kk', 'ko', 'lt', 'lv', 'mk', 'nb', 'nl', 'pl', 'pt', 'ro', 'ru', 'sk', 'sl', 'sq', 'sr', 'sv', 'tr', 'uk', 'uz', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt': {
  switch (locale.countryCode) {
    case 'BR': return AppLocalizationsPtBr();
   }
  break;
   }
    case 'zh': {
  switch (locale.countryCode) {
    case 'TW': return AppLocalizationsZhTw();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af': return AppLocalizationsAf();
    case 'ar': return AppLocalizationsAr();
    case 'az': return AppLocalizationsAz();
    case 'be': return AppLocalizationsBe();
    case 'bg': return AppLocalizationsBg();
    case 'bn': return AppLocalizationsBn();
    case 'bs': return AppLocalizationsBs();
    case 'ca': return AppLocalizationsCa();
    case 'cs': return AppLocalizationsCs();
    case 'da': return AppLocalizationsDa();
    case 'de': return AppLocalizationsDe();
    case 'el': return AppLocalizationsEl();
    case 'en': return AppLocalizationsEn();
    case 'eo': return AppLocalizationsEo();
    case 'es': return AppLocalizationsEs();
    case 'et': return AppLocalizationsEt();
    case 'eu': return AppLocalizationsEu();
    case 'fa': return AppLocalizationsFa();
    case 'fi': return AppLocalizationsFi();
    case 'fr': return AppLocalizationsFr();
    case 'gl': return AppLocalizationsGl();
    case 'gsw': return AppLocalizationsGsw();
    case 'he': return AppLocalizationsHe();
    case 'hi': return AppLocalizationsHi();
    case 'hr': return AppLocalizationsHr();
    case 'hu': return AppLocalizationsHu();
    case 'hy': return AppLocalizationsHy();
    case 'id': return AppLocalizationsId();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'kk': return AppLocalizationsKk();
    case 'ko': return AppLocalizationsKo();
    case 'lt': return AppLocalizationsLt();
    case 'lv': return AppLocalizationsLv();
    case 'mk': return AppLocalizationsMk();
    case 'nb': return AppLocalizationsNb();
    case 'nl': return AppLocalizationsNl();
    case 'pl': return AppLocalizationsPl();
    case 'pt': return AppLocalizationsPt();
    case 'ro': return AppLocalizationsRo();
    case 'ru': return AppLocalizationsRu();
    case 'sk': return AppLocalizationsSk();
    case 'sl': return AppLocalizationsSl();
    case 'sq': return AppLocalizationsSq();
    case 'sr': return AppLocalizationsSr();
    case 'sv': return AppLocalizationsSv();
    case 'tr': return AppLocalizationsTr();
    case 'uk': return AppLocalizationsUk();
    case 'uz': return AppLocalizationsUz();
    case 'vi': return AppLocalizationsVi();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
