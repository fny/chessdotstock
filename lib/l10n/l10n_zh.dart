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
  String get preferencesGameBehavior => '对局行为';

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
  String get mobileSharePositionAsFEN => '以 FEN 分享棋局位置';

  @override
  String get mobileShowComments => '顯示留言';

  @override
  String get mobileSomethingWentWrong => '發生了一些問題。';

  @override
  String get mobileStopShowingThreat => '停止顯示威脅';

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
  String get preferencesGameBehavior => '對局行為';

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
}
