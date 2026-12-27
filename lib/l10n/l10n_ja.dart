// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get mobileAmoledBlack => 'AMOLED用ブラック';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'ほんとうにNNUEファイル($param)をダウンロードしますか？';
  }

  @override
  String get mobileBoardPositionLandscape => '横置きモードでのボードの位置';

  @override
  String get mobileBoardSettings => '盤面の設定';

  @override
  String get mobileChessEngine => 'チェスエンジン';

  @override
  String get mobileChooseCustomBackground => 'カスタム背景を選択';

  @override
  String get mobileClearButton => 'クリア';

  @override
  String get mobileCustomizeButton => 'カスタマイズ';

  @override
  String get mobileNextMistake => '次の悪手';

  @override
  String get mobileOkButton => 'OK';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'エクスプローラーはオフラインでは利用できません。';

  @override
  String get mobilePgnCopied => 'PGNをコピーしました。';

  @override
  String get mobilePositionLeft => '左';

  @override
  String get mobilePositionRight => '右';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'ドラッグ中の駒を拡大';

  @override
  String get mobilePreviousPage => '前';

  @override
  String get mobileServerAnalysis => 'サーバ解析';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'プリセット';

  @override
  String get mobileSettingsDrawnShapeColor => '描画形状の色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '二本の指を使って手描きした形がこの色になります。';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'スワイプして他の背景を表示';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'タップとドラッグの両方';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '2つのマスをタップ';

  @override
  String get mobileSettingsShapeDrawing => '図形の描画';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '2本の指を使って図形を描くことができます。まず、片方の指で何も無いマスに触れ続けます。その状態で、もう一方の指で盤面をドラッグすると図形を描けます。';

  @override
  String get mobileSettingsShowBorder => '盤面のフチの表示';

  @override
  String get mobileSettingsTouchFeedback => '触覚フィードバック';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '有効にすると、着手・捕獲したときに端末が少し震えます。';

  @override
  String get mobileShare => 'シェアする';

  @override
  String get mobileShareGamePGN => 'PGN を共有';

  @override
  String get mobileShareGameURL => 'ゲーム URLを共有';

  @override
  String get mobileShareLocalAnalysisPgn => 'ローカル解析 PGN をシェア';

  @override
  String get mobileSharePositionAsFEN => '局面を FEN で共有';

  @override
  String get mobileShowComments => 'コメントを表示';

  @override
  String get mobileShowEngineLines => 'エンジンの手順を表示';

  @override
  String get mobileShowEvaluationGauge => '評価値ゲージを表示';

  @override
  String get mobileSmallBoard => '小さなボード';

  @override
  String get mobileSomethingWentWrong => '問題が発生しました。';

  @override
  String get mobileStopShowingThreat => '狙いの表示をやめる';

  @override
  String get mobileTablebaseOffline => 'テーブルベースはオフラインでは利用できません。';

  @override
  String get mobileTheme => 'テーマ';

  @override
  String get preferencesDisplay => '表示';

  @override
  String get preferencesPieceAnimation => '駒のアニメーション速度';

  @override
  String get preferencesBoardHighlights => '盤上のハイライト表示（最後の手、チェック）';

  @override
  String get preferencesPieceDestinations => '駒の行き先（ルール上動けるマス、プリムーブ）';

  @override
  String get preferencesBoardCoordinates => 'マスの座標（A-H, 1-8）';

  @override
  String get preferencesPgnPieceNotation => 'PGN 駒表示方法';

  @override
  String get preferencesChessPieceSymbol => 'チェス駒シンボル';

  @override
  String get preferencesPgnLetter => '文字（K, Q, R, B, N）';

  @override
  String get preferencesGameBehavior => '対局中の動作';

  @override
  String get preferencesHowDoYouMovePieces => '駒の移動方法';

  @override
  String get preferencesDragPiece => '駒をドラッグ';

  @override
  String get puzzleGoodMove => '好手';

  @override
  String get puzzleBestMove => '最善手！';

  @override
  String get puzzleNotTheMove => 'その手は違います！';

  @override
  String get settingsSettings => '設定';

  @override
  String get waiting => '待機中';

  @override
  String get strength => '強さ';

  @override
  String get checkmate => 'チェックメイト';

  @override
  String get stalemate => 'ステイルメイト';

  @override
  String get white => '白';

  @override
  String get black => '黒';

  @override
  String get whiteIsVictorious => '白の勝ちです';

  @override
  String get blackIsVictorious => '黒の勝ちです';

  @override
  String get cheatDetected => '不正行為検出';

  @override
  String get kingInTheCenter => 'キングが中央マスに入りました';

  @override
  String get threeChecks => '3 回チェック成功';

  @override
  String get raceFinished => 'レースが終了しました';

  @override
  String get variantEnding => 'バリアントエンディング';

  @override
  String get whiteResigned => '白が投了しました';

  @override
  String get blackResigned => '黒が投了しました';

  @override
  String get whiteLeftTheGame => '白が退席しました';

  @override
  String get blackLeftTheGame => '黒が退席しました';

  @override
  String get whiteDidntMove => '白、手を指さず';

  @override
  String get blackDidntMove => '黒、手を指さず';

  @override
  String get requestAComputerAnalysis => 'コンピューター解析をリクエスト';

  @override
  String get computerAnalysis => 'コンピューター解析';

  @override
  String get computerAnalysisDisabled => 'コンピュータ解析は不使用です';

  @override
  String get analysis => '棋譜解析';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get loadingEngine => 'エンジン読込中…';

  @override
  String get calculatingMoves => '手を読んでいます…';

  @override
  String get cloudAnalysis => 'クラウド解析';

  @override
  String get goDeeper => 'より深く';

  @override
  String get showThreat => '狙いを表示';

  @override
  String get toggleLocalEvaluation => 'ローカル評価値のオン/オフ';

  @override
  String get promoteVariation => '変化を主手順にする';

  @override
  String get makeMainLine => '主手順にする';

  @override
  String get deleteFromHere => 'これ以降を削除';

  @override
  String get collapseVariations => '変化手順をかくす';

  @override
  String get copyVariationPgn => '手順の PGN をコピー';

  @override
  String get copyMainLinePgn => '主手順の PGN をコピー';

  @override
  String get move => '手';

  @override
  String get insufficientMaterial => '戦力不足';

  @override
  String get pawnMove => 'ポーンの手';

  @override
  String get capture => '駒取り';

  @override
  String get winning => '勝勢';

  @override
  String get losing => '敗勢';

  @override
  String get unknown => '不明';

  @override
  String get whiteDrawBlack => '白勝 / ドロー / 黒勝';

  @override
  String get recentGames => '最近の対局';

  @override
  String get topGames => 'トップの対局';

  @override
  String get noGameFound => '対局が見つかりません';

  @override
  String get maxDepthReached => '最大深度に到達！';

  @override
  String get openingExplorer => 'オープニング探索';

  @override
  String get winPreventedBy50MoveRule => '勝勢ながら 50 手ルールでドロー';

  @override
  String get lossSavedBy50MoveRule => '敗勢ながら 50 手ルールでドロー';

  @override
  String get unknownDueToRounding => '勝ち／負けが確実なのは、最後の駒取りかポーンの移動からずっとテーブルベースの推奨ラインに従った場合のみです（丸めの可能性のため）。';

  @override
  String get enable => '解析する';

  @override
  String get bestMoveArrow => '最善手を表示';

  @override
  String get multipleLines => '解析ライン数';

  @override
  String get searchTime => '検索時間';

  @override
  String get searchTimeDescription => '新しい局面を評価するための時間を設定';

  @override
  String get moveTimes => '消費時間';

  @override
  String get flipBoard => '盤の上下反転';

  @override
  String get engineSettings => 'エンジンの設定';

  @override
  String get threefoldRepetition => '同形三復';

  @override
  String get drawClaimed => 'ドロー申立て';

  @override
  String get draw => '引き分け';

  @override
  String get games => '局';

  @override
  String get yesterday => '昨日';

  @override
  String get correspondence => '通信チェス';

  @override
  String get cancel => 'キャンセル';

  @override
  String get whiteRanOutOfTime => '白が時間切れになりました';

  @override
  String get blackRanOutOfTime => '黒が時間切れになりました';

  @override
  String get accept => '承諾';

  @override
  String get playingRightNow => '対局中';

  @override
  String get finished => '終了したトーナメント';

  @override
  String get gameAborted => '対局を中止しました';

  @override
  String get standard => 'スタンダード';

  @override
  String get casual => '非レート戦';

  @override
  String get rated => 'レート戦';

  @override
  String get openingExplorerAndTablebase => 'オープニング探索 & テーブルベース';

  @override
  String get retry => 'もう一度';

  @override
  String get more => 'さらに表示';

  @override
  String get duration => '対局継続時間';

  @override
  String get advancedSettings => '高度な設定';

  @override
  String get stop => 'Stop';

  @override
  String get movesPlayed => '総手数';

  @override
  String get startPosition => '開始局面';

  @override
  String get inlineNotation => '棋譜を行書き';

  @override
  String get privacyPolicy => 'プライバシー・ポリシー';

  @override
  String get sound => '音声';

  @override
  String get menu => 'メニュー';

  @override
  String get about => 'Lichess 概要';

  @override
  String get sourceCode => 'ソースコード';

  @override
  String get averageCentipawnLoss => '平均センチポーン差';

  @override
  String get accuracy => '正確度';

  @override
  String get toggleGlyphAnnotations => '記号での注釈を切り替え';

  @override
  String get viewTheSolution => '解答を見る';

  @override
  String get anonymous => '匿名';

  @override
  String get language => '言語';

  @override
  String get background => '背景';

  @override
  String get light => '明るい';

  @override
  String get dark => '暗い';

  @override
  String get deviceTheme => 'デバイスの設定に従う';

  @override
  String get board => '盤のデザイン';

  @override
  String get boardReset => '色をデフォルトに戻す';

  @override
  String get pieceSet => '駒のデザイン';

  @override
  String bestWasX(String param) {
    return '最善手は $param';
  }

  @override
  String get evaluatingYourMove => 'あなたの手を評価中…';

  @override
  String get learnFromYourMistakes => '自分の悪手に学ぼう';

  @override
  String get skipThisMove => 'この手を飛ばす';

  @override
  String get next => '次';

  @override
  String xWasPlayed(String param) {
    return '指されたのは $param';
  }

  @override
  String get findBetterMoveForWhite => '白のもっといい手を見つけてください';

  @override
  String get findBetterMoveForBlack => '黒のもっといい手を見つけてください';

  @override
  String get youCanDoBetter => 'もっといい手があります';

  @override
  String get tryAnotherMoveForWhite => '白の別の手を考えてください';

  @override
  String get tryAnotherMoveForBlack => '黒の別の手を考えてください';

  @override
  String get solution => '答え';

  @override
  String get noMistakesFoundForWhite => '白に悪手はありませんでした';

  @override
  String get noMistakesFoundForBlack => '黒に悪手はありませんでした';

  @override
  String get doneReviewingWhiteMistakes => '白の悪手チェックが終了';

  @override
  String get doneReviewingBlackMistakes => '黒の悪手チェックが終了';

  @override
  String get doItAgain => 'もう一度どうぞ';

  @override
  String get reviewWhiteMistakes => '白の悪手をチェックする';

  @override
  String get reviewBlackMistakes => '黒の悪手をチェックする';

  @override
  String get advantage => '優位';

  @override
  String get opening => '序盤';

  @override
  String get middlegame => '中盤';

  @override
  String get endgame => '終盤';

  @override
  String get ultraBullet => 'ウルトラブレット';

  @override
  String get bullet => 'ブレット';

  @override
  String get blitz => 'ブリッツ';

  @override
  String get rapid => 'ラピッド';

  @override
  String get classical => 'クラシカル';

  @override
  String get since => '開始';

  @override
  String get until => '終了';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 大悪手',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 悪手',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 緩手',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String get studyRemove => 'Remove';

  @override
  String get studyPgnTags => 'PGN タグ';

  @override
  String get studyNext => '次';

  @override
  String get studyBack => '戻る';

  @override
  String get timeagoRightNow => 'たった今';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 週後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か月後',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 時間前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 週前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か月前',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => 'スタンダード';

  @override
  String get variantStandardTitle => 'チェスの標準ルール (FIDE)';

  @override
  String get variantChess960 => 'チェス960';

  @override
  String get variantChess960Title => '1 段目の駒の配置がランダムになります。';

  @override
  String get variantKingOfTheHill => 'キング・オブ・ザ・ヒル';

  @override
  String get variantKingOfTheHillTitle => 'キングを中央のマスに進めると勝ち。';

  @override
  String get variantThreeCheck => 'スリーチェック';

  @override
  String get variantThreeCheckTitle => '先に 3 回チェックした方が勝ち。';

  @override
  String get variantAntichess => 'アンチチェス';

  @override
  String get variantAntichessTitle => 'すべての駒を取られる（またはステイルメイトされる）と勝ち。';

  @override
  String get variantAtomic => 'アトミック';

  @override
  String get variantAtomicTitle => '相手のキングを「吹き飛ばす」と勝ち。';

  @override
  String get variantHorde => 'ホード';

  @override
  String get variantHordeTitle => '一方はポーンだけ、他方はふつうの駒で戦う。';

  @override
  String get variantRacingKings => 'キング・レース';

  @override
  String get variantRacingKingsTitle => 'キングをボードの向こうの端まで進めると勝ち。';

  @override
  String get variantCrazyhouse => 'クレージーハウス';

  @override
  String get variantCrazyhouseTitle => '取った駒を自分の手番に盤上に打つことができる。';

  @override
  String get variantFromPosition => '特定の局面から';

  @override
  String get variantFromPositionTitle => '指定した局面からのふつうのチェス';
}
