// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get mobileAmoledBlack => 'Amoled 纯黑';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return '您确定要下载 NNUE 文件 ($param) 吗？';
  }

  @override
  String get mobileBoardPositionLandscape => '横屏模式下的棋盘位置';

  @override
  String get mobileBoardSettings => '棋盘设置';

  @override
  String get mobileChessEngine => '国际象棋引擎';

  @override
  String get mobileChooseCustomBackground => '选择自定义背景';

  @override
  String get mobileClearButton => '清空';

  @override
  String get mobileCustomizeButton => '自定义';

  @override
  String get mobileNextMistake => '下一个错着';

  @override
  String get mobileOkButton => '确定';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => '离线状态下无法使用开局探索器';

  @override
  String get mobilePgnCopied => 'PGN 复制成功！';

  @override
  String get mobilePositionLeft => '左侧';

  @override
  String get mobilePositionRight => '右侧';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大拖动的棋子';

  @override
  String get mobilePreviousPage => '上一页';

  @override
  String get mobileServerAnalysis => '服务器分析';

  @override
  String get mobileSettingsCustomBackgroundPresets => '预设方案';

  @override
  String get mobileSettingsDrawnShapeColor => '绘制图形颜色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '该颜色将用于通过双指绘制的图形。';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑动切换其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '点击或拖动';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '点击两个棋格';

  @override
  String get mobileSettingsShapeDrawing => '棋盘标记';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '使用双指绘制图形：一指按住空白格，另一指拖动即可绘制。';

  @override
  String get mobileSettingsShowBorder => '显示边框';

  @override
  String get mobileSettingsTouchFeedback => '触控反馈';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '启用后，移动或吃子时设备将短暂振动。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareGamePGN => '分享 PGN';

  @override
  String get mobileShareGameURL => '分享对局链接';

  @override
  String get mobileShareLocalAnalysisPgn => '分享本地分析 PGN';

  @override
  String get mobileSharePositionAsFEN => '分享 FEN 对局代码';

  @override
  String get mobileShowComments => '显示评论';

  @override
  String get mobileShowEngineLines => '显示引擎线路';

  @override
  String get mobileShowEvaluationGauge => '显示局面评估';

  @override
  String get mobileSmallBoard => '小棋盘';

  @override
  String get mobileSomethingWentWrong => '出现错误';

  @override
  String get mobileStopShowingThreat => '停止显示威胁';

  @override
  String get mobileTablebaseOffline => '残局库在离线状态下不可用！';

  @override
  String get mobileTheme => '主题';

  @override
  String get preferencesDisplay => '界面设置';

  @override
  String get preferencesPieceAnimation => '棋子动画';

  @override
  String get preferencesBoardHighlights => '棋盘高亮（最后一步与将军）';

  @override
  String get preferencesPieceDestinations => '棋子落点（有效着法及预走棋）';

  @override
  String get preferencesBoardCoordinates => '棋盘坐标 (A-H, 1-8)';

  @override
  String get preferencesPgnPieceNotation => '记谱方式';

  @override
  String get preferencesChessPieceSymbol => '棋子符号';

  @override
  String get preferencesPgnLetter => '字母 (K, Q, R, B, N)';

  @override
  String get preferencesHowDoYouMovePieces => '您想如何移动棋子？';

  @override
  String get preferencesDragPiece => '拖动棋子';

  @override
  String get puzzleGoodMove => '好着';

  @override
  String get puzzleBestMove => '最佳着法！';

  @override
  String get puzzleNotTheMove => '不是最佳着法';

  @override
  String get settingsSettings => '设置';

  @override
  String get waiting => '等待中';

  @override
  String get strength => '强度';

  @override
  String get checkmate => '将杀';

  @override
  String get stalemate => '逼和';

  @override
  String get white => '白方';

  @override
  String get black => '黑方';

  @override
  String get whiteIsVictorious => '白方胜局';

  @override
  String get blackIsVictorious => '黑方胜局';

  @override
  String get cheatDetected => '检测到作弊';

  @override
  String get kingInTheCenter => '王占中央';

  @override
  String get threeChecks => '三次将军';

  @override
  String get raceFinished => '竞王结束';

  @override
  String get variantEnding => '变体终局';

  @override
  String get whiteResigned => '白方认输';

  @override
  String get blackResigned => '黑方认输';

  @override
  String get whiteLeftTheGame => '白方离开对局';

  @override
  String get blackLeftTheGame => '黑方离开对局';

  @override
  String get whiteDidntMove => '白方未走棋';

  @override
  String get blackDidntMove => '黑方未走棋';

  @override
  String get requestAComputerAnalysis => '请求电脑分析';

  @override
  String get computerAnalysis => '电脑分析';

  @override
  String get computerAnalysisDisabled => '电脑分析已禁用';

  @override
  String get analysis => '分析面板';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get loadingEngine => '正在加载引擎...';

  @override
  String get calculatingMoves => '正在计算着法...';

  @override
  String get cloudAnalysis => '云分析';

  @override
  String get goDeeper => '深度分析';

  @override
  String get showThreat => '显示威胁';

  @override
  String get toggleLocalEvaluation => '切换到本地分析';

  @override
  String get promoteVariation => '提升变着';

  @override
  String get makeMainLine => '设为主线';

  @override
  String get deleteFromHere => '从此处开始删除';

  @override
  String get collapseVariations => '折叠变着';

  @override
  String get copyVariationPgn => '复制变着 PGN';

  @override
  String get copyMainLinePgn => '复制主线 PGN';

  @override
  String get move => '着法';

  @override
  String get insufficientMaterial => '子力不足';

  @override
  String get pawnMove => '走兵';

  @override
  String get capture => '吃子';

  @override
  String get winning => '胜势';

  @override
  String get losing => '败势';

  @override
  String get unknown => '未知';

  @override
  String get whiteDrawBlack => '白胜 / 和棋 / 黑胜';

  @override
  String get recentGames => '最近对局';

  @override
  String get topGames => '名局';

  @override
  String get noGameFound => '未找到对局';

  @override
  String get maxDepthReached => '已达最大深度！';

  @override
  String get openingExplorer => '开局探索器';

  @override
  String get winPreventedBy50MoveRule => '因 50 步规则而阻止的胜局';

  @override
  String get lossSavedBy50MoveRule => '因 50 步规则而避免的负局';

  @override
  String get unknownDueToRounding => '仅在自上次吃子或走兵以来遵循了推荐的残局库着法时，才能保证胜负结果，因为 Syzygy 残局库中的 DTZ 值可能存在舍入。';

  @override
  String get enable => '启用';

  @override
  String get bestMoveArrow => '最佳着法指示';

  @override
  String get multipleLines => '多线分析';

  @override
  String get searchTime => '搜索时间';

  @override
  String get searchTimeDescription => '设置评估新局面的时间';

  @override
  String get moveTimes => '走棋用时';

  @override
  String get flipBoard => '翻转棋盘';

  @override
  String get engineSettings => '引擎设置';

  @override
  String get threefoldRepetition => '三次重复局面';

  @override
  String get drawClaimed => '平局声明';

  @override
  String get draw => '平局';

  @override
  String get games => '对局';

  @override
  String get yesterday => '昨天';

  @override
  String get correspondence => '通讯棋';

  @override
  String get cancel => '取消';

  @override
  String get whiteRanOutOfTime => '白方超时';

  @override
  String get blackRanOutOfTime => '黑方超时';

  @override
  String get accept => '接受';

  @override
  String get playingRightNow => '正在对局';

  @override
  String get finished => '已结束';

  @override
  String get gameAborted => '对局已终止';

  @override
  String get standard => '标准棋';

  @override
  String get casual => '休闲';

  @override
  String get rated => '排位';

  @override
  String get openingExplorerAndTablebase => '开局探索器和残局数据库';

  @override
  String get retry => '重试';

  @override
  String get more => '更多';

  @override
  String get duration => '时长';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get stop => '停止';

  @override
  String get movesPlayed => '已走棋步数';

  @override
  String get startPosition => '起始局面';

  @override
  String get inlineNotation => '紧凑棋谱';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get sound => '音效';

  @override
  String get menu => '菜单';

  @override
  String get about => '关于';

  @override
  String get sourceCode => '源代码';

  @override
  String get averageCentipawnLoss => '平均厘兵损失';

  @override
  String get accuracy => '准确度';

  @override
  String get toggleGlyphAnnotations => '开启着法评注';

  @override
  String get viewTheSolution => '查看解答';

  @override
  String get anonymous => '匿名';

  @override
  String get language => '语言';

  @override
  String get background => '背景';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get deviceTheme => '跟随系统';

  @override
  String get board => '棋盘';

  @override
  String get boardReset => '恢复默认';

  @override
  String get pieceSet => '棋子样式';

  @override
  String bestWasX(String param) {
    return '最佳着法是 $param';
  }

  @override
  String get evaluatingYourMove => '正在评估您的着法...';

  @override
  String get learnFromYourMistakes => '从您的失误中学习';

  @override
  String get skipThisMove => '跳过此步';

  @override
  String get next => '继续';

  @override
  String xWasPlayed(String param) {
    return '走了 $param';
  }

  @override
  String get findBetterMoveForWhite => '为白方找到更好的着法';

  @override
  String get findBetterMoveForBlack => '为黑方找到更好的着法';

  @override
  String get youCanDoBetter => '加油！有更好的一步棋！';

  @override
  String get tryAnotherMoveForWhite => '为白方另寻着法';

  @override
  String get tryAnotherMoveForBlack => '为黑方另寻着法';

  @override
  String get solution => '解法';

  @override
  String get noMistakesFoundForWhite => '未找到白方失误';

  @override
  String get noMistakesFoundForBlack => '未找到黑方失误';

  @override
  String get doneReviewingWhiteMistakes => '白方失误回顾完成';

  @override
  String get doneReviewingBlackMistakes => '黑方失误回顾完成';

  @override
  String get doItAgain => '再来一次';

  @override
  String get reviewWhiteMistakes => '回顾白方失误';

  @override
  String get reviewBlackMistakes => '回顾黑方失误';

  @override
  String get advantage => '优势';

  @override
  String get opening => '开局';

  @override
  String get middlegame => '中局';

  @override
  String get endgame => '残局';

  @override
  String get ultraBullet => '超子弹棋';

  @override
  String get bullet => '子弹棋';

  @override
  String get blitz => '超快棋';

  @override
  String get rapid => '快棋';

  @override
  String get classical => '慢棋';

  @override
  String get since => '自';

  @override
  String get until => '至';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次败着',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次错着',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次失准',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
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
  String get studyRemove => '移除';

  @override
  String get studyPgnTags => 'PGN 标签';

  @override
  String get studyNext => '下一页';

  @override
  String get studyBack => '返回';

  @override
  String get timeagoRightNow => '正在进行';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周后',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月后',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 月前',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => '标准棋';

  @override
  String get variantStandardTitle => '国际象棋标准规则（国际棋联）';

  @override
  String get variantChess960 => 'Chess960';

  @override
  String get variantChess960Title => '底线棋子的起始位置随机生成';

  @override
  String get variantKingOfTheHill => '山丘之王';

  @override
  String get variantKingOfTheHillTitle => '将您的王移至中心区域即可获胜';

  @override
  String get variantThreeCheck => '三次将军';

  @override
  String get variantThreeCheckTitle => '将军对手 3 次即可获胜';

  @override
  String get variantAntichess => '弃子棋';

  @override
  String get variantAntichessTitle => '输掉所有棋子（或被逼和）即可获胜';

  @override
  String get variantAtomic => '原子棋';

  @override
  String get variantAtomicTitle => '“核爆”对手的王即可获胜';

  @override
  String get variantHorde => '部落棋';

  @override
  String get variantHordeTitle => '一方拥有大量兵，另一方拥有常规军队';

  @override
  String get variantRacingKings => '竞王棋';

  @override
  String get variantRacingKingsTitle => '将您的王移动至棋盘另一侧即可获胜';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => '被吃掉的棋子可以放回棋盘上，代替走子';

  @override
  String get variantFromPosition => '自定义局面';

  @override
  String get variantFromPositionTitle => '来自自定义局面的标准国际象棋';

  @override
  String get inaccuracy => '失准';

  @override
  String get mistake => '错着';

  @override
  String get blunder => '败着';

  @override
  String get victory => '胜局';

  @override
  String get defeat => '负局';

  @override
  String get appTitle => '用 Stockfish 分析 Chess.com 对局';

  @override
  String get appRunsOnDevice => '在您的设备上运行';

  @override
  String get appUsername => 'Chess.com 用户名';

  @override
  String get appLoadGames => '加载对局';

  @override
  String get appUsernameRules => '用户名只能包含字母、数字、- 和 _。';

  @override
  String appPlayerNotFound(String param) {
    return 'Chess.com 上没有名为“$param”的棋手。';
  }

  @override
  String get appSwitchPlayer => '切换棋手';

  @override
  String get appAnotherUsername => '其他 Chess.com 用户名';

  @override
  String get appAddPlayer => '添加棋手';

  @override
  String get appGamesNotLoaded => '无法从 Chess.com 加载对局。请检查网络连接。';

  @override
  String get appAll => '全部';

  @override
  String get appDaily => '每日棋';

  @override
  String get appOffline => '无法访问 Chess.com：以下是此设备上已有的对局。';

  @override
  String appLastUpdate(String param) {
    return 'Chess.com 上次更新：$param';
  }

  @override
  String get appAllGamesShown => '以上是全部对局。';

  @override
  String get appNoRecentGames => '没有近期对局。';

  @override
  String get appNoOtherRecentGames => '没有其他近期对局。';

  @override
  String get appOlderGamesNotLoaded => '无法加载更早的对局。';

  @override
  String get appLookFurtherBack => '继续往前查找';

  @override
  String get appNotSupported => '不支持';

  @override
  String get appAnalyzeGame => '分析此对局';

  @override
  String get appCancelAnalysis => '取消分析';

  @override
  String get appOpenOnChessCom => '在 Chess.com 上打开';

  @override
  String get appPausedForBoard => '棋盘正在使用引擎，分析已暂停';

  @override
  String appAnalyzingPosition(String current, String total) {
    return '正在分析局面 $current/$total';
  }

  @override
  String appAnalyzingGame(String current, String total) {
    return '正在分析对局 $current/$total';
  }

  @override
  String get appLichessCloud => 'Lichess 云端';

  @override
  String get appWaitingForTurn => '此对局正在排队等待。';

  @override
  String get appAnalyzeNow => '立即分析';

  @override
  String appAnalysisBy(String param) {
    return '分析引擎：$param';
  }

  @override
  String appAnalyzeAgain(String param) {
    return '重新分析：$param';
  }

  @override
  String get appChangeLevel => '更改级别';

  @override
  String get appGetLichessAnalysis => '获取 Lichess 的分析';

  @override
  String get appAnalysisLevel => '分析级别';

  @override
  String get appLevelQuick => '快速';

  @override
  String get appLevelQuickInfo => '找出明显的错误';

  @override
  String get appLevelStandardInfo => '均衡之选';

  @override
  String get appLevelStrong => '强';

  @override
  String get appLevelStrongInfo => '与 Lichess 的分析相近';

  @override
  String get appLevelDeep => '深入';

  @override
  String get appLevelDeepInfo => '适合复杂局面';

  @override
  String get appLevelMaximum => '最高';

  @override
  String get appLevelMaximumInfo => '速度慢，且耗电量大';

  @override
  String get appLevelCustomInfo => '自行设定限制';

  @override
  String get appCustomLimit => '自定义限制';

  @override
  String get appNodes => '节点数';

  @override
  String appNodesX(String param) {
    return '$param 节点';
  }

  @override
  String get appNodesPerPosition => '每个局面的节点数';

  @override
  String appNodesPerPositionX(String param) {
    return '每个局面 $param 节点';
  }

  @override
  String get appDepth => '深度';

  @override
  String get appTimePerPosition => '每个局面的时间';

  @override
  String appPerPositionX(String param) {
    return '每个局面 $param';
  }

  @override
  String get appComputing => '计算';

  @override
  String get appProcessorCores => '处理器核心';

  @override
  String get appProcessorCoresInfo => '核心越多，速度越快，耗电也越多。';

  @override
  String get appProcessorCoresShared => '分析棋盘也使用此设置。';

  @override
  String get appUseLichessCloud => '使用 Lichess 云端';

  @override
  String get appUseLichessCloudInfo => '从 lichess.org 获取常见开局的深度评估，而不是自行计算。局面会发送给 Lichess，但不包含您的名字。';

  @override
  String get appImportQuestion => '将此对局导入 Lichess？';

  @override
  String get appImportInfo => 'Lichess 可以在其服务器上分析此对局，但需要一份副本。任何拥有副本地址的人都能看到它，而且无法删除。';

  @override
  String get appImport => '导入';

  @override
  String get appLichessAnalysisReceived => '现在显示的是 Lichess 的分析。';

  @override
  String get appNotAnalyzedYet => '尚未分析';

  @override
  String appNotAnalyzedYetInfo(String param) {
    return '在 Lichess 上打开此对局，登录后点按“$param”。分析完成后，返回此处重新获取。';
  }

  @override
  String get appOpenLichess => '打开 Lichess';

  @override
  String get appLichessTooManyRequests => '向 Lichess 发送的请求过多。请一分钟后重试。';

  @override
  String appLichessRefused(String param) {
    return 'Lichess 拒绝了请求（$param）。';
  }

  @override
  String get appLichessUnreachable => '无法连接到 Lichess。';

  @override
  String get appAnalysis => '分析';

  @override
  String get appBoardEngine => '分析棋盘引擎';

  @override
  String get appAppearance => '外观';

  @override
  String get appData => '数据';

  @override
  String get appDeleteAnalyses => '删除分析';

  @override
  String get appDeleteAllAnalyses => '删除所有分析';

  @override
  String appAnalyzedGames(String param) {
    return '已分析的对局：$param';
  }

  @override
  String get appAboutInfo => 'ChessDotStock 是自由软件（GPL-3.0），基于 Lichess Mobile 的代码并使用 Stockfish 制作。它与 Lichess 或 Chess.com 没有关联。';

  @override
  String get appOriginalCode => 'Lichess Mobile 原始代码';

  @override
  String get appLicenses => '许可证';

  @override
  String get appMovingPieces => '移动棋子';

  @override
  String get appSameAsDevice => '与设备相同';

  @override
  String get appMasterGames => '大师对局';

  @override
  String get appExplorerError => '无法加载开局浏览器数据。';

  @override
  String get appNotInTablebase => '残局库中没有此局面。';

  @override
  String get appTablebaseError => '无法加载残局库数据。';

  @override
  String get appWinOr50MoveDraw => '获胜或因 50 步规则和棋';

  @override
  String get appLossOr50MoveDraw => '落败或因 50 步规则和棋';

  @override
  String get appDownloadingNnue => '正在下载 NNUE 文件';

  @override
  String get appDownloadNnue => '下载 NNUE 文件';

  @override
  String get appDeleteNnue => '删除无法使用的 NNUE 文件';

  @override
  String get appDeleteNnueInfo => '引擎无法使用此设备上的部分 NNUE 文件。删除它们可以释放空间，并可重新下载。';

  @override
  String get appEngineEvaluation => '引擎评估';

  @override
  String get appEngineStopped => '国际象棋引擎已停止响应。请重新启动应用以继续使用。';

  @override
  String get appGreen => '绿色';

  @override
  String get appRed => '红色';

  @override
  String get appBlue => '蓝色';

  @override
  String get appYellow => '黄色';

  @override
  String get appDimBoard => '深色模式下调暗棋盘';

  @override
  String appDimBoardInfo(String param) {
    return '“$param”开启时不可用';
  }

  @override
  String get appGameNotAnalyzed => '无法分析此对局。';

  @override
  String get appReasonNoMoves => '对局中没有着法。';

  @override
  String get appReasonVariant => '不支持此国际象棋变体。';

  @override
  String get appReasonUnreadable => '无法读取此对局。';

  @override
  String get appReasonEngine => '引擎已停止。';

  @override
  String get appMateUnavoidable => '将杀已不可避免';

  @override
  String get appLostMate => '错失强制将杀';

  @override
  String get appLevelStandard => '标准';

  @override
  String get appLevelCustom => '自定义';

  @override
  String get appTime => '时间';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw(): super('zh_TW');

  @override
  String get mobileAmoledBlack => '黑色主題';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return '您確定要下載 NNUE檔案（$param）嗎？';
  }

  @override
  String get mobileBoardPositionLandscape => '橫向模式下的棋盤位置';

  @override
  String get mobileBoardSettings => '棋盤設定';

  @override
  String get mobileChessEngine => '象棋引擎';

  @override
  String get mobileChooseCustomBackground => '選擇背景';

  @override
  String get mobileClearButton => '清除';

  @override
  String get mobileCustomizeButton => '自訂';

  @override
  String get mobileNextMistake => '下一個錯著';

  @override
  String get mobileOkButton => '確認';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => '開局瀏覽器無法在離線狀態下使用。';

  @override
  String get mobilePgnCopied => '已複製 PGN。';

  @override
  String get mobilePositionLeft => '靠左';

  @override
  String get mobilePositionRight => '靠右';

  @override
  String get mobilePrefMagnifyDraggedPiece => '放大被拖曳的棋子';

  @override
  String get mobilePreviousPage => '上一頁';

  @override
  String get mobileServerAnalysis => '伺服器分析';

  @override
  String get mobileSettingsCustomBackgroundPresets => '預設集';

  @override
  String get mobileSettingsDrawnShapeColor => '繪製圖形的顏色';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '此顏色用於以兩指手繪的圖形。';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '滑動以顯示其他背景';

  @override
  String get mobileSettingsPieceShiftMethodEither => '點擊或拖曳';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '點擊方格';

  @override
  String get mobileSettingsShapeDrawing => '繪製標記';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '用雙指繪製標記：將一指按住空格，再用另一指拖曳繪製。';

  @override
  String get mobileSettingsShowBorder => '顯示邊框';

  @override
  String get mobileSettingsTouchFeedback => '震動回饋';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '啟用後，移動棋子或吃子時裝置會短暫震動。';

  @override
  String get mobileShare => '分享';

  @override
  String get mobileShareGamePGN => '分享 PGN';

  @override
  String get mobileShareGameURL => '分享對局網址';

  @override
  String get mobileShareLocalAnalysisPgn => '分享本機分析的 PGN';

  @override
  String get mobileSharePositionAsFEN => '以 FEN 分享棋局位置';

  @override
  String get mobileShowComments => '顯示留言';

  @override
  String get mobileShowEngineLines => '顯示引擎變化';

  @override
  String get mobileShowEvaluationGauge => '顯示評估條';

  @override
  String get mobileSmallBoard => '小棋盤';

  @override
  String get mobileSomethingWentWrong => '發生了一些問題。';

  @override
  String get mobileStopShowingThreat => '停止顯示威脅';

  @override
  String get mobileTablebaseOffline => '殘局庫無法離線使用。';

  @override
  String get mobileTheme => '佈景主題';

  @override
  String get preferencesDisplay => '顯示';

  @override
  String get preferencesPieceAnimation => '棋子動畫';

  @override
  String get preferencesBoardHighlights => '國王紅色亮光（最後一步與將軍）';

  @override
  String get preferencesPieceDestinations => '棋子目的地（有效走法與預先走棋）';

  @override
  String get preferencesBoardCoordinates => '棋盤座標（A-H, 1-8）';

  @override
  String get preferencesPgnPieceNotation => '棋譜記法';

  @override
  String get preferencesChessPieceSymbol => '棋子符號';

  @override
  String get preferencesPgnLetter => '字母 (K, Q, R, B, N)';

  @override
  String get preferencesHowDoYouMovePieces => '移動棋子方式？';

  @override
  String get preferencesDragPiece => '拖曳棋子';

  @override
  String get puzzleGoodMove => '好棋';

  @override
  String get puzzleBestMove => '最佳走法!';

  @override
  String get puzzleNotTheMove => '不是這步!';

  @override
  String get settingsSettings => '設定';

  @override
  String get waiting => '等待對手確認中';

  @override
  String get strength => '強度';

  @override
  String get checkmate => '將死';

  @override
  String get stalemate => '逼和';

  @override
  String get white => '執白';

  @override
  String get black => '執黑';

  @override
  String get whiteIsVictorious => '白方勝';

  @override
  String get blackIsVictorious => '黑方勝';

  @override
  String get cheatDetected => '偵測到作弊行為';

  @override
  String get kingInTheCenter => '王居中';

  @override
  String get threeChecks => '三次將軍';

  @override
  String get raceFinished => '競賽結束';

  @override
  String get variantEnding => '變體終局';

  @override
  String get whiteResigned => '白方認輸';

  @override
  String get blackResigned => '黑方認輸';

  @override
  String get whiteLeftTheGame => '白方棄賽';

  @override
  String get blackLeftTheGame => '黑方棄賽';

  @override
  String get whiteDidntMove => '白方沒有走棋';

  @override
  String get blackDidntMove => '黑方沒有走棋';

  @override
  String get requestAComputerAnalysis => '請求電腦分析';

  @override
  String get computerAnalysis => '電腦分析';

  @override
  String get computerAnalysisDisabled => '未啟用電腦分析';

  @override
  String get analysis => '分析棋局';

  @override
  String depthX(String param) {
    return '深度 $param';
  }

  @override
  String get loadingEngine => '正在載入引擎……';

  @override
  String get calculatingMoves => '計算著法中...';

  @override
  String get cloudAnalysis => '雲端分析';

  @override
  String get goDeeper => '深入分析';

  @override
  String get showThreat => '顯示敵方威脅';

  @override
  String get toggleLocalEvaluation => '使用您當地的伺服器分析';

  @override
  String get promoteVariation => '升級變化';

  @override
  String get makeMainLine => '將這步棋導入主要流程中';

  @override
  String get deleteFromHere => '從這處開始刪除';

  @override
  String get collapseVariations => '隱藏變體';

  @override
  String get copyVariationPgn => '複製變體 PGN';

  @override
  String get copyMainLinePgn => '複製主線 PGN';

  @override
  String get move => '走棋';

  @override
  String get insufficientMaterial => '子力不足和局';

  @override
  String get pawnMove => '走兵';

  @override
  String get capture => '吃子';

  @override
  String get winning => '贏棋';

  @override
  String get losing => '輸棋';

  @override
  String get unknown => '未知';

  @override
  String get whiteDrawBlack => '白棋獲勝 / 平局 / 黑棋獲勝';

  @override
  String get recentGames => '最近的棋局';

  @override
  String get topGames => '評分最高的棋局';

  @override
  String get noGameFound => '未找到棋局';

  @override
  String get maxDepthReached => '已達到最大深度！';

  @override
  String get openingExplorer => '開局瀏覽器';

  @override
  String get winPreventedBy50MoveRule => '因五十步規則判勝';

  @override
  String get lossSavedBy50MoveRule => '因 50 步規則判和';

  @override
  String get unknownDueToRounding => '由於 Syzygy 終局庫中的 DTZ 值可能經過四捨五入，只有在您從上次吃子或進兵之後都完全遵循其推薦的最佳路線，勝負結果才能保證成立。';

  @override
  String get enable => '啟用';

  @override
  String get bestMoveArrow => '最佳著法箭頭';

  @override
  String get multipleLines => '路線分析線';

  @override
  String get searchTime => '搜尋時間';

  @override
  String get searchTimeDescription => '設定評估新局面的時間';

  @override
  String get moveTimes => '走棋時間';

  @override
  String get flipBoard => '翻轉棋盤';

  @override
  String get engineSettings => '引擎設定';

  @override
  String get threefoldRepetition => '三次重複局面';

  @override
  String get drawClaimed => '和棋生效';

  @override
  String get draw => '和棋';

  @override
  String get games => '棋局';

  @override
  String get yesterday => '昨天';

  @override
  String get correspondence => '通信棋局';

  @override
  String get cancel => '取消';

  @override
  String get whiteRanOutOfTime => '白方已經超時了';

  @override
  String get blackRanOutOfTime => '黑方已經超時了';

  @override
  String get accept => '接受';

  @override
  String get playingRightNow => '正在對局';

  @override
  String get finished => '已結束';

  @override
  String get gameAborted => '棋局已中止';

  @override
  String get standard => '標準';

  @override
  String get casual => '休閒';

  @override
  String get rated => '排位賽';

  @override
  String get openingExplorerAndTablebase => '開局瀏覽器 & 總局資料庫';

  @override
  String get retry => '重試';

  @override
  String get more => '更多';

  @override
  String get duration => '持續時間';

  @override
  String get advancedSettings => '進階設定';

  @override
  String get stop => '停止';

  @override
  String get movesPlayed => '步數';

  @override
  String get startPosition => '初始佈局';

  @override
  String get inlineNotation => '棋譜集中顯示';

  @override
  String get privacyPolicy => '隱私條款';

  @override
  String get sound => '音效';

  @override
  String get menu => '選單';

  @override
  String get about => '關於';

  @override
  String get sourceCode => '原始碼';

  @override
  String get averageCentipawnLoss => '平均厘兵損失';

  @override
  String get accuracy => '精準度';

  @override
  String get toggleGlyphAnnotations => '顯示圖形標註';

  @override
  String get viewTheSolution => '看解答';

  @override
  String get anonymous => '匿名用户';

  @override
  String get language => '語言';

  @override
  String get background => '背景';

  @override
  String get light => '亮';

  @override
  String get dark => '暗';

  @override
  String get deviceTheme => '設備主題';

  @override
  String get board => '棋盤外觀';

  @override
  String get boardReset => '回復預設顏色設定';

  @override
  String get pieceSet => '棋子外觀設定';

  @override
  String bestWasX(String param) {
    return '最好的一步是$param';
  }

  @override
  String get evaluatingYourMove => '分析您的移動';

  @override
  String get learnFromYourMistakes => '從您的失誤中學習';

  @override
  String get skipThisMove => '跳過這一步';

  @override
  String get next => '下一個';

  @override
  String xWasPlayed(String param) {
    return '走了$param';
  }

  @override
  String get findBetterMoveForWhite => '找出白方的最佳著法';

  @override
  String get findBetterMoveForBlack => '找出黑方的最佳著法';

  @override
  String get youCanDoBetter => '還有更好的移動';

  @override
  String get tryAnotherMoveForWhite => '嘗試白方更好其他的著法';

  @override
  String get tryAnotherMoveForBlack => '嘗試黑方更好其他的著法';

  @override
  String get solution => '解決方案';

  @override
  String get noMistakesFoundForWhite => '沒有找到白方的失誤';

  @override
  String get noMistakesFoundForBlack => '沒有找到黑方的失誤';

  @override
  String get doneReviewingWhiteMistakes => '已完成觀看白方的失誤';

  @override
  String get doneReviewingBlackMistakes => '已完成觀看黑方的失誤';

  @override
  String get doItAgain => '再試一次';

  @override
  String get reviewWhiteMistakes => '複習白方失誤';

  @override
  String get reviewBlackMistakes => '複習黑方失誤';

  @override
  String get advantage => '優勢';

  @override
  String get opening => '開局';

  @override
  String get middlegame => '中場';

  @override
  String get endgame => '殘局';

  @override
  String get ultraBullet => 'UltraBullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => '快速模式';

  @override
  String get classical => '經典';

  @override
  String get since => '自';

  @override
  String get until => '直到';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次漏著',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次失誤',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次輕微失誤',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天',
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
  String get studyRemove => '移除';

  @override
  String get studyPgnTags => 'PGN 標籤';

  @override
  String get studyNext => '下一頁';

  @override
  String get studyBack => '返回';

  @override
  String get timeagoRightNow => '正在進行';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count秒後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週後',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月後',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分鐘前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小時前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週前',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個月前',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => '標準';

  @override
  String get variantStandardTitle => '標準西洋棋規則（國際棋聯）';

  @override
  String get variantChess960 => 'Chess960';

  @override
  String get variantChess960Title => '棋子的初始排列順序為隨機產生。';

  @override
  String get variantKingOfTheHill => '山丘之王';

  @override
  String get variantKingOfTheHillTitle => '將國王移至中心即可獲勝。';

  @override
  String get variantThreeCheck => '三將';

  @override
  String get variantThreeCheckTitle => '將軍對手 3 次即可獲勝。';

  @override
  String get variantAntichess => '有子必吃（反西洋棋）';

  @override
  String get variantAntichessTitle => '失去所有棋子（或被逼和）即可獲勝。';

  @override
  String get variantAtomic => '原子棋';

  @override
  String get variantAtomicTitle => '炸毀對手的國王即可獲勝。';

  @override
  String get variantHorde => '部落棋';

  @override
  String get variantHordeTitle => '一方擁有大量的兵，另一方則擁有標準陣容。';

  @override
  String get variantRacingKings => '競速棋';

  @override
  String get variantRacingKingsTitle => '將國王移至棋盤的另一端即可獲勝。';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => '除了移動棋子以外，也可將吃掉的棋子打入回盤面。';

  @override
  String get variantFromPosition => '自定義局面';

  @override
  String get variantFromPositionTitle => '從自訂局面開始的標準西洋棋';

  @override
  String get inaccuracy => '輕微失誤';

  @override
  String get mistake => '錯誤';

  @override
  String get blunder => '漏著';

  @override
  String get victory => '勝利';

  @override
  String get defeat => '戰敗';

  @override
  String get appTitle => '用 Stockfish 分析 Chess.com 棋局';

  @override
  String get appRunsOnDevice => '在您的裝置上執行';

  @override
  String get appUsername => 'Chess.com 使用者名稱';

  @override
  String get appLoadGames => '載入棋局';

  @override
  String get appUsernameRules => '使用者名稱只能包含字母、數字、- 和 _。';

  @override
  String appPlayerNotFound(String param) {
    return 'Chess.com 上沒有名為「$param」的棋手。';
  }

  @override
  String get appSwitchPlayer => '切換棋手';

  @override
  String get appAnotherUsername => '其他 Chess.com 使用者名稱';

  @override
  String get appAddPlayer => '新增棋手';

  @override
  String get appGamesNotLoaded => '無法從 Chess.com 載入棋局。請檢查網路連線。';

  @override
  String get appAll => '全部';

  @override
  String get appDaily => '每日棋';

  @override
  String get appOffline => '無法連上 Chess.com：以下是此裝置上已有的棋局。';

  @override
  String appLastUpdate(String param) {
    return 'Chess.com 上次更新：$param';
  }

  @override
  String get appAllGamesShown => '以上是所有棋局。';

  @override
  String get appNoRecentGames => '沒有近期棋局。';

  @override
  String get appNoOtherRecentGames => '沒有其他近期棋局。';

  @override
  String get appOlderGamesNotLoaded => '無法載入更早的棋局。';

  @override
  String get appLookFurtherBack => '繼續往前尋找';

  @override
  String get appNotSupported => '不支援';

  @override
  String get appAnalyzeGame => '分析此棋局';

  @override
  String get appCancelAnalysis => '取消分析';

  @override
  String get appOpenOnChessCom => '在 Chess.com 上開啟';

  @override
  String get appPausedForBoard => '棋盤正在使用引擎，分析已暫停';

  @override
  String appAnalyzingPosition(String current, String total) {
    return '正在分析局面 $current/$total';
  }

  @override
  String appAnalyzingGame(String current, String total) {
    return '正在分析棋局 $current/$total';
  }

  @override
  String get appLichessCloud => 'Lichess 雲端';

  @override
  String get appWaitingForTurn => '此棋局正在排隊等候。';

  @override
  String get appAnalyzeNow => '立即分析';

  @override
  String appAnalysisBy(String param) {
    return '分析引擎：$param';
  }

  @override
  String appAnalyzeAgain(String param) {
    return '重新分析：$param';
  }

  @override
  String get appChangeLevel => '變更等級';

  @override
  String get appGetLichessAnalysis => '取得 Lichess 的分析';

  @override
  String get appAnalysisLevel => '分析等級';

  @override
  String get appLevelQuick => '快速';

  @override
  String get appLevelQuickInfo => '找出明顯的錯誤';

  @override
  String get appLevelStandardInfo => '均衡之選';

  @override
  String get appLevelStrong => '強';

  @override
  String get appLevelStrongInfo => '與 Lichess 的分析相近';

  @override
  String get appLevelDeep => '深入';

  @override
  String get appLevelDeepInfo => '適合複雜局面';

  @override
  String get appLevelMaximum => '最高';

  @override
  String get appLevelMaximumInfo => '速度慢，且耗電量大';

  @override
  String get appLevelCustomInfo => '自行設定限制';

  @override
  String get appCustomLimit => '自訂限制';

  @override
  String get appNodes => '節點數';

  @override
  String appNodesX(String param) {
    return '$param 節點';
  }

  @override
  String get appNodesPerPosition => '每個局面的節點數';

  @override
  String appNodesPerPositionX(String param) {
    return '每個局面 $param 節點';
  }

  @override
  String get appDepth => '深度';

  @override
  String get appTimePerPosition => '每個局面的時間';

  @override
  String appPerPositionX(String param) {
    return '每個局面 $param';
  }

  @override
  String get appComputing => '運算';

  @override
  String get appProcessorCores => '處理器核心';

  @override
  String get appProcessorCoresInfo => '核心越多，速度越快，耗電也越多。';

  @override
  String get appProcessorCoresShared => '分析棋盤也使用此設定。';

  @override
  String get appUseLichessCloud => '使用 Lichess 雲端';

  @override
  String get appUseLichessCloudInfo => '從 lichess.org 取得常見開局的深度評估，而不是自行計算。局面會傳送給 Lichess，但不包含您的名字。';

  @override
  String get appImportQuestion => '將此棋局匯入 Lichess？';

  @override
  String get appImportInfo => 'Lichess 可以在其伺服器上分析此棋局，但需要一份副本。任何擁有副本網址的人都能看到它，而且無法刪除。';

  @override
  String get appImport => '匯入';

  @override
  String get appLichessAnalysisReceived => '現在顯示的是 Lichess 的分析。';

  @override
  String get appNotAnalyzedYet => '尚未分析';

  @override
  String appNotAnalyzedYetInfo(String param) {
    return '在 Lichess 上開啟此棋局，登入後點一下「$param」。分析完成後，返回此處重新取得。';
  }

  @override
  String get appOpenLichess => '開啟 Lichess';

  @override
  String get appLichessTooManyRequests => '向 Lichess 傳送的要求過多。請一分鐘後再試。';

  @override
  String appLichessRefused(String param) {
    return 'Lichess 拒絕了要求（$param）。';
  }

  @override
  String get appLichessUnreachable => '無法連上 Lichess。';

  @override
  String get appAnalysis => '分析';

  @override
  String get appBoardEngine => '分析棋盤引擎';

  @override
  String get appAppearance => '外觀';

  @override
  String get appData => '資料';

  @override
  String get appDeleteAnalyses => '刪除分析';

  @override
  String get appDeleteAllAnalyses => '刪除所有分析';

  @override
  String appAnalyzedGames(String param) {
    return '已分析的棋局：$param';
  }

  @override
  String get appAboutInfo => 'ChessDotStock 是自由軟體（GPL-3.0），以 Lichess Mobile 的程式碼為基礎並使用 Stockfish 製作。它與 Lichess 或 Chess.com 沒有關聯。';

  @override
  String get appOriginalCode => 'Lichess Mobile 原始程式碼';

  @override
  String get appLicenses => '授權條款';

  @override
  String get appMovingPieces => '移動棋子';

  @override
  String get appSameAsDevice => '與裝置相同';

  @override
  String get appMasterGames => '大師棋局';

  @override
  String get appExplorerError => '無法載入開局瀏覽器資料。';

  @override
  String get appNotInTablebase => '殘局庫中沒有此局面。';

  @override
  String get appTablebaseError => '無法載入殘局庫資料。';

  @override
  String get appWinOr50MoveDraw => '獲勝或因 50 步規則和棋';

  @override
  String get appLossOr50MoveDraw => '落敗或因 50 步規則和棋';

  @override
  String get appDownloadingNnue => '正在下載 NNUE 檔案';

  @override
  String get appDownloadNnue => '下載 NNUE 檔案';

  @override
  String get appDeleteNnue => '刪除無法使用的 NNUE 檔案';

  @override
  String get appDeleteNnueInfo => '引擎無法使用此裝置上的部分 NNUE 檔案。刪除它們可以釋出空間，並可重新下載。';

  @override
  String get appEngineEvaluation => '引擎評估';

  @override
  String get appEngineStopped => '西洋棋引擎已停止回應。請重新啟動應用程式以繼續使用。';

  @override
  String get appGreen => '綠色';

  @override
  String get appRed => '紅色';

  @override
  String get appBlue => '藍色';

  @override
  String get appYellow => '黃色';

  @override
  String get appDimBoard => '深色模式下調暗棋盤';

  @override
  String appDimBoardInfo(String param) {
    return '「$param」開啟時無法使用';
  }

  @override
  String get appGameNotAnalyzed => '無法分析此棋局。';

  @override
  String get appReasonNoMoves => '棋局中沒有棋步。';

  @override
  String get appReasonVariant => '不支援此西洋棋變體。';

  @override
  String get appReasonUnreadable => '無法讀取此棋局。';

  @override
  String get appReasonEngine => '引擎已停止。';

  @override
  String get appMateUnavoidable => '將死已無法避免';

  @override
  String get appLostMate => '錯失強制將死';

  @override
  String get appLevelStandard => '標準';

  @override
  String get appLevelCustom => '自訂';

  @override
  String get appTime => '時間';
}
