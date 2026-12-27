// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get mobileAmoledBlack => 'Темна aMOLED';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Ви справді хочете завантажити файл NNUE ($param)?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Позиція шахівниці в альбомному режимі';

  @override
  String get mobileBoardSettings => 'Налаштування дошки';

  @override
  String get mobileChessEngine => 'Шаховий рушій';

  @override
  String get mobileChooseCustomBackground => 'Вибрати власний фон або Вибрати власне тло';

  @override
  String get mobileClearButton => 'Очистити';

  @override
  String get mobileCustomizeButton => 'Змінити';

  @override
  String get mobileNextMistake => 'Наступна помилка';

  @override
  String get mobileOkButton => 'Гаразд';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'Довідник дебютів недоступний в режимі офлайн.';

  @override
  String get mobilePgnCopied => '• \nPGN скопійовано.\n';

  @override
  String get mobilePositionLeft => 'Ліворуч';

  @override
  String get mobilePositionRight => 'Праворуч';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Збільшувати розмір фігури при перетягуванні';

  @override
  String get mobilePreviousPage => 'Попередня';

  @override
  String get mobileServerAnalysis => 'Аналіз на сервері';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Шаблони';

  @override
  String get mobileSettingsDrawnShapeColor => 'Колір намальованої фігури';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'Цей колір використовуватиметься для фігур, намальованих уручну двома пальцями.';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Проведіть для показу інших фонів';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Натисніть або перенесіть';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Натиснути на два поля';

  @override
  String get mobileSettingsShapeDrawing => 'Малювання фігур';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Намалюйте фігури за допомогою двох пальців: прикладіть палець до порожнього квадрата та перетягніть інший палець, щоб намалювати форму.';

  @override
  String get mobileSettingsShowBorder => 'Показувати межі дошки';

  @override
  String get mobileSettingsTouchFeedback => 'Тактильний зворотний зв\'язок';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Коли активовано, пристрій вібруватиме при русі або захопленні фігури.';

  @override
  String get mobileShare => 'Поділитися';

  @override
  String get mobileShareGamePGN => 'Поділитися PGN';

  @override
  String get mobileShareGameURL => 'Поділитися посиланням на гру';

  @override
  String get mobileShareLocalAnalysisPgn => '• \nПоділитися PGN локального аналізу\n';

  @override
  String get mobileSharePositionAsFEN => 'Поділитися FEN';

  @override
  String get mobileShowComments => 'Показати коментарі';

  @override
  String get mobileShowEngineLines => 'Показувати лінії рушія';

  @override
  String get mobileShowEvaluationGauge => 'Показувати шкалу оцінки';

  @override
  String get mobileSmallBoard => 'Мала шахівниця';

  @override
  String get mobileSomethingWentWrong => 'Щось пішло не так.';

  @override
  String get mobileStopShowingThreat => 'Не показувати загрози';

  @override
  String get mobileTablebaseOffline => 'Ендшпільні таблиці недоступні офлайн.';

  @override
  String get mobileTheme => 'Тема';

  @override
  String get preferencesDisplay => 'Відображення';

  @override
  String get preferencesPieceAnimation => 'Анімація ходів';

  @override
  String get preferencesBoardHighlights => 'Підсвітлення кольором (останнього ходу та шаху)';

  @override
  String get preferencesPieceDestinations => 'Поля для ходів (можливі ходи та ходи на випередження)';

  @override
  String get preferencesBoardCoordinates => 'Координати (A-H, 1-8)';

  @override
  String get preferencesPgnPieceNotation => 'Нотація ходів';

  @override
  String get preferencesChessPieceSymbol => 'Символ шахової фігури';

  @override
  String get preferencesPgnLetter => 'Літера (K, Q, R, B, N)';

  @override
  String get preferencesHowDoYouMovePieces => 'Як Ви пересуваєте фігури?';

  @override
  String get preferencesDragPiece => 'Перетягування фігури';

  @override
  String get puzzleGoodMove => 'Хороший хід';

  @override
  String get puzzleBestMove => 'Найкращий хід!';

  @override
  String get puzzleNotTheMove => 'Поганий хід!';

  @override
  String get settingsSettings => 'Налаштування';

  @override
  String get waiting => 'Очікування';

  @override
  String get strength => 'Сила';

  @override
  String get checkmate => 'Мат';

  @override
  String get stalemate => 'Пат';

  @override
  String get white => 'Білі';

  @override
  String get black => 'Чорні';

  @override
  String get whiteIsVictorious => 'Білі перемогли';

  @override
  String get blackIsVictorious => 'Чорні перемогли';

  @override
  String get cheatDetected => 'Виявлено нечесну гру';

  @override
  String get kingInTheCenter => 'Король у центрі';

  @override
  String get threeChecks => 'Три шахи';

  @override
  String get raceFinished => 'Перегони завершено';

  @override
  String get variantEnding => 'Гру завершено';

  @override
  String get whiteResigned => 'Білі здалися';

  @override
  String get blackResigned => 'Чорні здалися';

  @override
  String get whiteLeftTheGame => 'Білі залишили гру';

  @override
  String get blackLeftTheGame => 'Чорні залишили гру';

  @override
  String get whiteDidntMove => 'Білі не зробили хід';

  @override
  String get blackDidntMove => 'Чорні не зробили хід';

  @override
  String get requestAComputerAnalysis => 'Зробити запит на комп’ютерний аналіз';

  @override
  String get computerAnalysis => 'Комп’ютерний аналіз';

  @override
  String get computerAnalysisDisabled => 'Комп\'ютерний аналіз вимкнено';

  @override
  String get analysis => 'Аналіз';

  @override
  String depthX(String param) {
    return 'Глибина $param';
  }

  @override
  String get loadingEngine => 'Завантаження рушія...';

  @override
  String get calculatingMoves => 'Розрахунок ходів...';

  @override
  String get cloudAnalysis => 'Хмарний аналіз';

  @override
  String get goDeeper => 'Ще глибше';

  @override
  String get showThreat => 'Показати загрозу';

  @override
  String get toggleLocalEvaluation => 'Включити локальний аналіз';

  @override
  String get promoteVariation => 'Підвищити пріоритет варіанта';

  @override
  String get makeMainLine => 'Зробити варіант основним';

  @override
  String get deleteFromHere => 'Видалити з цього місця';

  @override
  String get collapseVariations => 'Згорнути варіанти';

  @override
  String get copyVariationPgn => 'Скопіювати PGN варіанту';

  @override
  String get copyMainLinePgn => 'Копіювати PGN основної лінії';

  @override
  String get move => 'Хід';

  @override
  String get insufficientMaterial => 'Недостатньо матеріалу';

  @override
  String get pawnMove => 'Хід пішака';

  @override
  String get capture => 'Взяття';

  @override
  String get winning => 'Виграш';

  @override
  String get losing => 'Програш';

  @override
  String get unknown => 'Невідомо';

  @override
  String get whiteDrawBlack => 'Білі / Нічия / Чорні';

  @override
  String get recentGames => 'Останні ігри';

  @override
  String get topGames => 'Найкращі ігри';

  @override
  String get noGameFound => 'Ігор не знайдено';

  @override
  String get maxDepthReached => 'Максимальна глибина досягнута!';

  @override
  String get openingExplorer => 'Дослідження дебютів';

  @override
  String get winPreventedBy50MoveRule => 'Перемогу попереджено правилом 50-го ходу';

  @override
  String get lossSavedBy50MoveRule => 'Поразку попереджено правилом 50-го ходу';

  @override
  String get unknownDueToRounding => 'Через можливе округлення значень DTZ у табличних базах Syzygy, перемога/поразка гарантуються лише в тому випадку, якщо з моменту останнього взяття або ходу пішака дотримувалася рекомендована лінія з табличної бази.';

  @override
  String get enable => 'Увімкнути';

  @override
  String get bestMoveArrow => 'Стрілка «Найкращий хід»';

  @override
  String get multipleLines => 'Кількість стрілок';

  @override
  String get searchTime => 'Час пошуку';

  @override
  String get searchTimeDescription => 'Установити час для оцінки нових позицій';

  @override
  String get moveTimes => 'Час на хід';

  @override
  String get flipBoard => 'Перевернути дошку';

  @override
  String get engineSettings => 'Налаштування рушія';

  @override
  String get threefoldRepetition => 'Триразове повторення';

  @override
  String get drawClaimed => 'Оголошена нічия';

  @override
  String get draw => 'Нічия';

  @override
  String get games => 'Партії';

  @override
  String get yesterday => 'Вчора';

  @override
  String get correspondence => 'Заочні';

  @override
  String get cancel => 'Скасувати';

  @override
  String get whiteRanOutOfTime => 'У білих вичерпався час';

  @override
  String get blackRanOutOfTime => 'У чорних вичерпався час';

  @override
  String get accept => 'Прийняти';

  @override
  String get playingRightNow => 'Грається зараз';

  @override
  String get finished => 'Завершено';

  @override
  String get gameAborted => 'Гру скасовано';

  @override
  String get standard => 'Стандартний';

  @override
  String get casual => 'Дружня гра';

  @override
  String get rated => 'Рейтингова';

  @override
  String get openingExplorerAndTablebase => 'Дослідження дебютів та ендшпілів';

  @override
  String get retry => 'Спробуйте ще';

  @override
  String get more => 'Більше';

  @override
  String get duration => 'Тривалість';

  @override
  String get advancedSettings => 'Додаткові налаштування';

  @override
  String get stop => 'Зупинити';

  @override
  String get movesPlayed => 'Ходів зіграно';

  @override
  String get startPosition => 'Початкова позиція';

  @override
  String get inlineNotation => 'Вбудована нотація';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get sound => 'Звук';

  @override
  String get menu => 'Меню';

  @override
  String get about => 'Про сайт';

  @override
  String get sourceCode => 'Вихідний код';

  @override
  String get averageCentipawnLoss => 'Середня втрата сотих пішаків';

  @override
  String get accuracy => 'Точність';

  @override
  String get toggleGlyphAnnotations => 'Перемкнути анотації ходів';

  @override
  String get viewTheSolution => 'Дивитись рішення';

  @override
  String get anonymous => 'Анонім';

  @override
  String get language => 'Мова';

  @override
  String get background => 'Фон';

  @override
  String get light => 'Світлий';

  @override
  String get dark => 'Темний';

  @override
  String get deviceTheme => 'Тема пристрою';

  @override
  String get board => 'Дошка';

  @override
  String get boardReset => 'Застосувати кольори за замовчуванням';

  @override
  String get pieceSet => 'Набір фігур';

  @override
  String bestWasX(String param) {
    return 'Найкращим був: $param';
  }

  @override
  String get evaluatingYourMove => 'Оцінка вашого ходу...';

  @override
  String get learnFromYourMistakes => 'Робота над помилками';

  @override
  String get skipThisMove => 'Пропустити цей хід';

  @override
  String get next => 'Далі';

  @override
  String xWasPlayed(String param) {
    return 'Було зіграно $param';
  }

  @override
  String get findBetterMoveForWhite => 'Знайдіть кращий хід за білих';

  @override
  String get findBetterMoveForBlack => 'Знайдіть кращий хід за чорних';

  @override
  String get youCanDoBetter => 'Є сильніший хід';

  @override
  String get tryAnotherMoveForWhite => 'Спробуйте інший хід за білих';

  @override
  String get tryAnotherMoveForBlack => 'Спробуйте інший хід за чорних';

  @override
  String get solution => 'Рішення';

  @override
  String get noMistakesFoundForWhite => 'Помилок білих не знайдено';

  @override
  String get noMistakesFoundForBlack => 'Помилок чорних не знайдено';

  @override
  String get doneReviewingWhiteMistakes => 'Помилки білих розібрані';

  @override
  String get doneReviewingBlackMistakes => 'Помилки чорних розібрані';

  @override
  String get doItAgain => 'Ще раз';

  @override
  String get reviewWhiteMistakes => 'Розібрати помилки білих';

  @override
  String get reviewBlackMistakes => 'Розібрати помилки чорних';

  @override
  String get advantage => 'Перевага';

  @override
  String get opening => 'Дебют';

  @override
  String get middlegame => 'Мітельшпіль';

  @override
  String get endgame => 'Ендшпіль';

  @override
  String get ultraBullet => 'Ультракуля';

  @override
  String get bullet => 'Куля';

  @override
  String get blitz => 'Бліц';

  @override
  String get rapid => 'Швидкі';

  @override
  String get classical => 'Класичні';

  @override
  String get since => 'Від';

  @override
  String get until => 'До';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Грубих помилок',
      many: '$count Грубих помилок',
      few: '$count Грубі помилки',
      one: '$count Груба помилка',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Помилок',
      many: '$count Помилок',
      few: '$count Помилки',
      one: '$count Помилка',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Неточностей',
      many: '$count Неточностей',
      few: '$count Неточності',
      one: '$count Неточність',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count секунд',
      many: '$count секунд',
      few: '$count секунди',
      one: '$count секунда',
    );
    return '$_temp0';
  }

  @override
  String get studyRemove => 'Видалити';

  @override
  String get studyPgnTags => 'Теги PGN';

  @override
  String get studyNext => 'Наступна';

  @override
  String get studyBack => 'Назад';

  @override
  String get timeagoRightNow => 'зараз';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count секунди',
      many: 'за $count секунд',
      few: 'за $count секунди',
      one: 'за $count секунду',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count хвилини',
      many: 'за $count хвилин',
      few: 'за $count хвилини',
      one: 'за $count хвилину',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count години',
      many: 'за $count годин',
      few: 'за $count години',
      one: 'за $count годину',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count дня',
      many: 'за $count днів',
      few: 'за $count дні',
      one: 'за $count день',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count тижня',
      many: 'за $count тижнів',
      few: 'за $count тижні',
      one: 'за $count тиждень',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'за $count місяця',
      many: 'за $count місяців',
      few: 'за $count місяці',
      one: 'за $count місяць',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилини тому',
      many: '$count хвилин тому',
      few: '$count хвилини тому',
      one: '$count хвилину тому',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count години тому',
      many: '$count годин тому',
      few: '$count години тому',
      one: '$count годину тому',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня тому',
      many: '$count днів тому',
      few: '$count дні тому',
      one: '$count день тому',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тижня тому',
      many: '$count тижнів тому',
      few: '$count тижні тому',
      one: '$count тиждень тому',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count місяця тому',
      many: '$count місяців тому',
      few: '$count місяці тому',
      one: '$count місяць тому',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => 'Стандартні шахи';

  @override
  String get variantStandardTitle => 'Стандартні правила шахів (FIDE)';

  @override
  String get variantChess960 => 'Шахи-960';

  @override
  String get variantChess960Title => 'Початкова позиція фігур задається випадково.';

  @override
  String get variantKingOfTheHill => 'Король гори';

  @override
  String get variantKingOfTheHillTitle => 'Перемістіть свого короля до центру, щоб перемогти.';

  @override
  String get variantThreeCheck => 'До трьох шахів';

  @override
  String get variantThreeCheckTitle => 'Поставте шах супернику 3 рази, щоб перемогти.';

  @override
  String get variantAntichess => 'Антишахи';

  @override
  String get variantAntichessTitle => 'Утратьте всі свої фігури (або хай вам поставлять пат), щоб перемогти.';

  @override
  String get variantAtomic => 'Атомічні шахи';

  @override
  String get variantAtomicTitle => 'Підірвіть короля суперника, щоб перемогти.';

  @override
  String get variantHorde => 'Орда';

  @override
  String get variantHordeTitle => 'Одна сторона має багато пішаків, а інша — звичайну армію.';

  @override
  String get variantRacingKings => 'Королівські перегони';

  @override
  String get variantRacingKingsTitle => 'Перемістіть короля на інший бік дошки, щоб перемогти.';

  @override
  String get variantCrazyhouse => 'Шалені шахи';

  @override
  String get variantCrazyhouseTitle => 'Замість звичайного ходу можна поставити захоплену ворожу фігуру.';

  @override
  String get variantFromPosition => 'З позиції';

  @override
  String get variantFromPositionTitle => 'Звичайні шахи із власної позиції';

  @override
  String get inaccuracy => 'Неточність';

  @override
  String get mistake => 'Помилка';

  @override
  String get blunder => 'Груба помилка';

  @override
  String get victory => 'Перемога';

  @override
  String get defeat => 'Поразка';

  @override
  String get appTitle => 'Аналіз партій Chess.com зі Stockfish';

  @override
  String get appRunsOnDevice => 'Працює на вашому пристрої';

  @override
  String get appUsername => 'Ім\'я користувача на Chess.com';

  @override
  String get appLoadGames => 'Завантажити партії';

  @override
  String get appUsernameRules => 'Ім\'я користувача містить лише літери, цифри, - та _.';

  @override
  String appPlayerNotFound(String param) {
    return 'На Chess.com немає гравця з іменем «$param».';
  }

  @override
  String get appSwitchPlayer => 'Змінити гравця';

  @override
  String get appAnotherUsername => 'Інше ім\'я користувача на Chess.com';

  @override
  String get appAddPlayer => 'Додати гравця';

  @override
  String get appGamesNotLoaded => 'Не вдалося завантажити партії з Chess.com. Перевірте з\'єднання.';

  @override
  String get appAll => 'Усі';

  @override
  String get appDaily => 'Щоденні';

  @override
  String get appOffline => 'Chess.com недоступний: це партії, які вже є на цьому пристрої.';

  @override
  String appLastUpdate(String param) {
    return 'Останнє оновлення на Chess.com: $param';
  }

  @override
  String get appAllGamesShown => 'Це всі партії.';

  @override
  String get appNoRecentGames => 'Немає недавніх партій.';

  @override
  String get appNoOtherRecentGames => 'Інших недавніх партій немає.';

  @override
  String get appOlderGamesNotLoaded => 'Не вдалося завантажити старіші партії.';

  @override
  String get appLookFurtherBack => 'Шукати раніші';

  @override
  String get appNotSupported => 'Не підтримується';

  @override
  String get appAnalyzeGame => 'Аналізувати цю партію';

  @override
  String get appCancelAnalysis => 'Скасувати аналіз';

  @override
  String get appOpenOnChessCom => 'Відкрити на Chess.com';

  @override
  String get appPausedForBoard => 'Призупинено, поки дошка використовує рушій';

  @override
  String appAnalyzingPosition(String current, String total) {
    return 'Аналіз позиції $current з $total';
  }

  @override
  String appAnalyzingGame(String current, String total) {
    return 'Аналіз партії $current з $total';
  }

  @override
  String get appLichessCloud => 'Хмара Lichess';

  @override
  String get appWaitingForTurn => 'Ця партія чекає своєї черги.';

  @override
  String get appAnalyzeNow => 'Аналізувати зараз';

  @override
  String appAnalysisBy(String param) {
    return 'Аналіз: $param';
  }

  @override
  String appAnalyzeAgain(String param) {
    return 'Аналізувати знову: $param';
  }

  @override
  String get appChangeLevel => 'Змінити рівень';

  @override
  String get appGetLichessAnalysis => 'Отримати аналіз із Lichess';

  @override
  String get appAnalysisLevel => 'Рівень аналізу';

  @override
  String get appLevelQuick => 'Швидкий';

  @override
  String get appLevelQuickInfo => 'Знаходить очевидні помилки';

  @override
  String get appLevelStandardInfo => 'Добрий баланс';

  @override
  String get appLevelStrong => 'Сильний';

  @override
  String get appLevelStrongInfo => 'Подібний до аналізу Lichess';

  @override
  String get appLevelDeep => 'Глибокий';

  @override
  String get appLevelDeepInfo => 'Для складних позицій';

  @override
  String get appLevelMaximum => 'Максимальний';

  @override
  String get appLevelMaximumInfo => 'Повільно й дуже витрачає батарею';

  @override
  String get appLevelCustomInfo => 'Задайте власне обмеження';

  @override
  String get appCustomLimit => 'Власне обмеження';

  @override
  String get appNodes => 'Вузли';

  @override
  String appNodesX(String param) {
    return 'Вузлів: $param';
  }

  @override
  String get appNodesPerPosition => 'Вузлів на позицію';

  @override
  String appNodesPerPositionX(String param) {
    return 'Вузлів на позицію: $param';
  }

  @override
  String get appDepth => 'Глибина';

  @override
  String get appTimePerPosition => 'Час на позицію';

  @override
  String appPerPositionX(String param) {
    return '$param на позицію';
  }

  @override
  String get appComputing => 'Обчислення';

  @override
  String get appProcessorCores => 'Ядра процесора';

  @override
  String get appProcessorCoresInfo => 'Що більше ядер, то швидший аналіз і більша витрата батареї.';

  @override
  String get appProcessorCoresShared => 'Використовуються й на дошці аналізу.';

  @override
  String get appUseLichessCloud => 'Використовувати хмару Lichess';

  @override
  String get appUseLichessCloudInfo => 'Бере глибокі оцінки відомих дебютів із lichess.org, а не обчислює їх. Позиції надсилаються на Lichess без вашого імені.';

  @override
  String get appImportQuestion => 'Імпортувати цю партію на Lichess?';

  @override
  String get appImportInfo => 'Lichess може проаналізувати партію на своїх серверах, але йому потрібна її копія. Її зможе побачити кожен, хто має адресу копії, і видалити її не можна.';

  @override
  String get appImport => 'Імпортувати';

  @override
  String get appLichessAnalysisReceived => 'Тепер це аналіз із Lichess.';

  @override
  String get appNotAnalyzedYet => 'Ще не проаналізовано';

  @override
  String appNotAnalyzedYetInfo(String param) {
    return 'Відкрийте партію на Lichess, увійдіть і натисніть «$param». Коли аналіз буде готовий, поверніться й отримайте його знову.';
  }

  @override
  String get appOpenLichess => 'Відкрити Lichess';

  @override
  String get appLichessTooManyRequests => 'Забагато запитів до Lichess. Спробуйте знову за хвилину.';

  @override
  String appLichessRefused(String param) {
    return 'Lichess відхилив запит ($param).';
  }

  @override
  String get appLichessUnreachable => 'Не вдалося зв\'язатися з Lichess.';

  @override
  String get appAnalysis => 'Аналіз';

  @override
  String get appBoardEngine => 'Рушій дошки аналізу';

  @override
  String get appAppearance => 'Вигляд';

  @override
  String get appData => 'Дані';

  @override
  String get appDeleteAnalyses => 'Видалити аналізи';

  @override
  String get appDeleteAllAnalyses => 'Видалити всі аналізи';

  @override
  String appAnalyzedGames(String param) {
    return 'Проаналізовано партій: $param';
  }

  @override
  String get appAboutInfo => 'ChessDotStock — вільна програма (GPL-3.0) на основі коду Lichess Mobile та з рушієм Stockfish. Вона не пов\'язана ні з Lichess, ні з Chess.com.';

  @override
  String get appOriginalCode => 'Оригінальний код Lichess Mobile';

  @override
  String get appLicenses => 'Ліцензії';

  @override
  String get appMovingPieces => 'Переміщення фігур';

  @override
  String get appSameAsDevice => 'Як на пристрої';

  @override
  String get appMasterGames => 'Партії майстрів';

  @override
  String get appExplorerError => 'Не вдалося завантажити дані бази дебютів.';

  @override
  String get appNotInTablebase => 'Позиції немає в базі ендшпілів.';

  @override
  String get appTablebaseError => 'Не вдалося завантажити дані бази ендшпілів.';

  @override
  String get appWinOr50MoveDraw => 'Перемога або нічия за правилом 50 ходів';

  @override
  String get appLossOr50MoveDraw => 'Поразка або нічия за правилом 50 ходів';

  @override
  String get appDownloadingNnue => 'Завантаження файлу NNUE';

  @override
  String get appDownloadNnue => 'Завантажити файл NNUE';

  @override
  String get appDeleteNnue => 'Видалити непридатні файли NNUE';

  @override
  String get appDeleteNnueInfo => 'Деякі файли NNUE на цьому пристрої рушій не може використовувати. Якщо їх видалити, звільниться місце і їх можна буде завантажити знову.';

  @override
  String get appEngineEvaluation => 'Оцінка рушія';

  @override
  String get appEngineStopped => 'Шаховий рушій перестав відповідати. Перезапустіть застосунок, щоб знову ним користуватися.';

  @override
  String get appGreen => 'Зелений';

  @override
  String get appRed => 'Червоний';

  @override
  String get appBlue => 'Синій';

  @override
  String get appYellow => 'Жовтий';

  @override
  String get appDimBoard => 'Затемнювати дошку в темному режимі';

  @override
  String appDimBoardInfo(String param) {
    return 'Недоступно, поки ввімкнено «$param»';
  }

  @override
  String get appGameNotAnalyzed => 'Не вдалося проаналізувати партію.';

  @override
  String get appReasonNoMoves => 'У ній немає ходів.';

  @override
  String get appReasonVariant => 'Цей варіант шахів не підтримується.';

  @override
  String get appReasonUnreadable => 'Не вдалося прочитати цю партію.';

  @override
  String get appReasonEngine => 'Рушій зупинився.';

  @override
  String get appMateUnavoidable => 'Мат тепер неминучий';

  @override
  String get appLostMate => 'Втрачено форсований мат';

  @override
  String get appLevelStandard => 'Стандартний';

  @override
  String get appLevelCustom => 'Власний';

  @override
  String get appTime => 'Час';
}
