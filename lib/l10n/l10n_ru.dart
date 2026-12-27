// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get mobileAmoledBlack => 'Глубокий чёрный (AMOLED)';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Вы уверены, что хотите скачать файл NNUE ($param)?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Положение доски в альбомном режиме';

  @override
  String get mobileBoardSettings => 'Настройки доски';

  @override
  String get mobileChessEngine => 'Шахматный движок';

  @override
  String get mobileChooseCustomBackground => 'Выбрать свой фон';

  @override
  String get mobileClearButton => 'Очистить';

  @override
  String get mobileCustomizeButton => 'Настроить';

  @override
  String get mobileNextMistake => 'Следующая ошибка';

  @override
  String get mobileOkButton => 'ОК';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'Книга дебютов недоступна офлайн.';

  @override
  String get mobilePgnCopied => 'PGN скопирован.';

  @override
  String get mobilePositionLeft => 'Слева';

  @override
  String get mobilePositionRight => 'Справа';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Увеличивать перетаскиваемую фигуру';

  @override
  String get mobilePreviousPage => 'Предыдущие';

  @override
  String get mobileServerAnalysis => 'Анализ сервера';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Предустановки';

  @override
  String get mobileSettingsDrawnShapeColor => 'Цвет нижней части';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'Этот цвет используется для части, нарисованных рукой двумя пальцами.';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Проведите для отображения других фонов';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Нажатие или перетаскивание';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Нажатием на две клетки';

  @override
  String get mobileSettingsShapeDrawing => 'Рисование фигуры';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Нарисуйте фигуру пальцами: держите один палец на пустой клетке и двигайте другой палец, чтобы рисовать.';

  @override
  String get mobileSettingsShowBorder => 'Показывать рамку';

  @override
  String get mobileSettingsTouchFeedback => 'Реакция на касание';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Когда включено, устройство будет вибрировать некоторое время при перемещении или захвате фигуры.';

  @override
  String get mobileShare => 'Поделиться';

  @override
  String get mobileShareGamePGN => 'Поделиться PGN';

  @override
  String get mobileShareGameURL => 'Поделиться ссылкой на игру';

  @override
  String get mobileShareLocalAnalysisPgn => 'Поделиться PGN-файлом локального анализа';

  @override
  String get mobileSharePositionAsFEN => 'Поделиться позициями в формате FEN';

  @override
  String get mobileShowComments => 'Показать комментарии';

  @override
  String get mobileShowEngineLines => 'Показать линии движка';

  @override
  String get mobileShowEvaluationGauge => 'Показывать шкалу оценки';

  @override
  String get mobileSmallBoard => 'Маленькая доска';

  @override
  String get mobileSomethingWentWrong => 'Что-то пошло не так.';

  @override
  String get mobileStopShowingThreat => 'Не показывать угрозу';

  @override
  String get mobileTablebaseOffline => 'Эндшпильные базы не доступны без интернета.';

  @override
  String get mobileTheme => 'Оформление';

  @override
  String get preferencesDisplay => 'Отображение';

  @override
  String get preferencesPieceAnimation => 'Анимация фигур';

  @override
  String get preferencesBoardHighlights => 'Подсвечивать последний ход и шах';

  @override
  String get preferencesPieceDestinations => 'Показывать допустимые ходы';

  @override
  String get preferencesBoardCoordinates => 'Координаты доски (A–H, 1–8)';

  @override
  String get preferencesPgnPieceNotation => 'Шахматная нотация';

  @override
  String get preferencesChessPieceSymbol => 'Символ шахматной фигуры';

  @override
  String get preferencesPgnLetter => 'Буква фигуры (K, Q, R, B, N)';

  @override
  String get preferencesGameBehavior => 'Настройки игры';

  @override
  String get preferencesHowDoYouMovePieces => 'Как вы передвигаете фигуры?';

  @override
  String get preferencesDragPiece => 'Перетаскиванием фигуры';

  @override
  String get puzzleGoodMove => 'Хороший ход';

  @override
  String get puzzleBestMove => 'Лучший ход!';

  @override
  String get puzzleNotTheMove => 'Плохой ход!';

  @override
  String get settingsSettings => 'Настройки';

  @override
  String get waiting => 'Ожидание';

  @override
  String get strength => 'Сложность';

  @override
  String get checkmate => 'Мат';

  @override
  String get stalemate => 'Пат';

  @override
  String get white => 'Белые';

  @override
  String get black => 'Чёрные';

  @override
  String get whiteIsVictorious => 'Победа белых';

  @override
  String get blackIsVictorious => 'Победа чёрных';

  @override
  String get cheatDetected => 'Обнаружено жульничество';

  @override
  String get kingInTheCenter => 'Король в центре';

  @override
  String get threeChecks => 'Три шаха';

  @override
  String get raceFinished => 'Гонка окончена';

  @override
  String get variantEnding => 'Партия окончена';

  @override
  String get whiteResigned => 'Белые сдались';

  @override
  String get blackResigned => 'Чёрные сдались';

  @override
  String get whiteLeftTheGame => 'Белые вышли из игры';

  @override
  String get blackLeftTheGame => 'Чёрные вышли из игры';

  @override
  String get whiteDidntMove => 'Белые не сделали ход';

  @override
  String get blackDidntMove => 'Чёрные не сделали ход';

  @override
  String get requestAComputerAnalysis => 'Выполнить компьютерный анализ';

  @override
  String get computerAnalysis => 'Компьютерный анализ';

  @override
  String get computerAnalysisDisabled => 'Компьютерный анализ отключён';

  @override
  String get analysis => 'Анализировать партию';

  @override
  String depthX(String param) {
    return 'Глубина $param';
  }

  @override
  String get loadingEngine => 'Загрузка движка...';

  @override
  String get calculatingMoves => 'Расчёт ходов...';

  @override
  String get cloudAnalysis => 'Облачный анализ';

  @override
  String get goDeeper => 'Анализировать глубже';

  @override
  String get showThreat => 'Показать ответную угрозу';

  @override
  String get toggleLocalEvaluation => 'Включить локальный анализ';

  @override
  String get promoteVariation => 'Повысить приоритет варианта';

  @override
  String get makeMainLine => 'Сделать этот вариант главным';

  @override
  String get deleteFromHere => 'Удалить с этого места';

  @override
  String get collapseVariations => 'Свернуть варианты';

  @override
  String get copyVariationPgn => 'Скопировать вариант в формате PGN';

  @override
  String get copyMainLinePgn => 'Копировать PGN основной линии';

  @override
  String get move => 'Ход';

  @override
  String get insufficientMaterial => 'Недостаточно материала для мата';

  @override
  String get pawnMove => 'Ход пешки';

  @override
  String get capture => 'Взятие';

  @override
  String get winning => 'Выигрывают';

  @override
  String get losing => 'Проигрывают';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get whiteDrawBlack => 'Белые / Ничья / Чёрные';

  @override
  String get recentGames => 'Недавние игры';

  @override
  String get topGames => 'Лучшие игры';

  @override
  String get noGameFound => 'Партий не найдено';

  @override
  String get maxDepthReached => 'Достигнута максимальная глубина!';

  @override
  String get openingExplorer => 'База дебютов';

  @override
  String get winPreventedBy50MoveRule => 'Не удаётся победить из-за правила 50 ходов';

  @override
  String get lossSavedBy50MoveRule => 'Удаётся избежать поражения из-за правила 50 ходов';

  @override
  String get unknownDueToRounding => 'Победа/поражение гарантируется, только если рекомендуемая последовательность ходов была выполнена с момента последнего взятия фигуры или хода пешки из-за возможного округления значений DTZ в базах Syzygy.';

  @override
  String get enable => 'Включить';

  @override
  String get bestMoveArrow => 'Показывать лучшие ходы стрелками';

  @override
  String get multipleLines => 'Множество вариантов';

  @override
  String get searchTime => 'Время поиска';

  @override
  String get searchTimeDescription => 'Задаёт время для оценки новой позиции';

  @override
  String get moveTimes => 'Время на ход';

  @override
  String get flipBoard => 'Перевернуть доску';

  @override
  String get engineSettings => 'Настройки движка';

  @override
  String get threefoldRepetition => 'Троекратное повторение позиции';

  @override
  String get drawClaimed => 'Объявлена ничья';

  @override
  String get draw => 'Ничья';

  @override
  String get games => 'Игры';

  @override
  String get yesterday => 'Вчера';

  @override
  String get correspondence => 'Игра по переписке';

  @override
  String get cancel => 'Отменить';

  @override
  String get whiteRanOutOfTime => 'У белых закончилось время';

  @override
  String get blackRanOutOfTime => 'У черных закончилось время';

  @override
  String get accept => 'Принять';

  @override
  String get playingRightNow => 'Идёт игра';

  @override
  String get finished => 'Завершён';

  @override
  String get gameAborted => 'Игра отменена';

  @override
  String get standard => 'Классические шахматы';

  @override
  String get casual => 'Товарищеская';

  @override
  String get rated => 'Рейтинговая';

  @override
  String get openingExplorerAndTablebase => 'База дебютов и эндшпилей';

  @override
  String get retry => 'Повторить';

  @override
  String get more => 'Ещё';

  @override
  String get duration => 'Длительность';

  @override
  String get advancedSettings => 'Дополнительные настройки';

  @override
  String get stop => 'Стоп';

  @override
  String get movesPlayed => 'Сделано ходов';

  @override
  String get startPosition => 'Начальная позиция';

  @override
  String get inlineNotation => 'Строчная нотация';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get sound => 'Звук';

  @override
  String get menu => 'Меню';

  @override
  String get about => 'О сайте';

  @override
  String get sourceCode => 'Исходный код';

  @override
  String get averageCentipawnLoss => 'Потери сантипешек в среднем';

  @override
  String get accuracy => 'Точность';

  @override
  String get toggleGlyphAnnotations => 'Переключить значки аннотации';

  @override
  String get viewTheSolution => 'Посмотреть решение';

  @override
  String get anonymous => 'Аноним';

  @override
  String get language => 'Язык (Language)';

  @override
  String get background => 'Тема';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get deviceTheme => 'Системная';

  @override
  String get board => 'Доска';

  @override
  String get boardReset => 'Сбросить на цвета по умолчанию';

  @override
  String get pieceSet => 'Оформление фигур';

  @override
  String bestWasX(String param) {
    return 'Лучше было $param';
  }

  @override
  String get evaluatingYourMove => 'Оценка вашего хода...';

  @override
  String get learnFromYourMistakes => 'Разобрать свои ошибки';

  @override
  String get skipThisMove => 'Пропустить этот ход';

  @override
  String get next => 'Далее';

  @override
  String xWasPlayed(String param) {
    return 'Было сыграно $param';
  }

  @override
  String get findBetterMoveForWhite => 'Найдите более сильный ход за белых';

  @override
  String get findBetterMoveForBlack => 'Найдите более сильный ход за чёрных';

  @override
  String get youCanDoBetter => 'Есть более сильный ход';

  @override
  String get tryAnotherMoveForWhite => 'Попробуйте другой ход за белых';

  @override
  String get tryAnotherMoveForBlack => 'Попробуйте другой ход за чёрных';

  @override
  String get solution => 'Ответ';

  @override
  String get noMistakesFoundForWhite => 'Ошибок белых не найдено';

  @override
  String get noMistakesFoundForBlack => 'Ошибок чёрных не найдено';

  @override
  String get doneReviewingWhiteMistakes => 'Ошибки белых разобраны';

  @override
  String get doneReviewingBlackMistakes => 'Ошибки чёрных разобраны';

  @override
  String get doItAgain => 'Выполнить ещё раз';

  @override
  String get reviewWhiteMistakes => 'Разобрать ошибки белых';

  @override
  String get reviewBlackMistakes => 'Разобрать ошибки чёрных';

  @override
  String get advantage => 'Преимущество';

  @override
  String get opening => 'Дебют';

  @override
  String get middlegame => 'Миттельшпиль';

  @override
  String get endgame => 'Эндшпиль';

  @override
  String get ultraBullet => 'Ультра-пуля';

  @override
  String get bullet => 'Пуля';

  @override
  String get blitz => 'Блиц';

  @override
  String get rapid => 'Рапид';

  @override
  String get classical => 'Классика';

  @override
  String get since => 'С';

  @override
  String get until => 'До';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Зевков',
      many: '$count Зевков',
      few: '$count Зевка',
      one: '$count Зевок',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ошибок',
      many: '$count Ошибок',
      few: '$count Ошибки',
      one: '$count Ошибка',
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
      few: '$count Неточности',
      one: '$count Неточность',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней',
      many: '$count дней',
      few: '$count дня',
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
      few: '$count секунды',
      one: '$count секунда',
    );
    return '$_temp0';
  }

  @override
  String get studyRemove => 'Удалить';

  @override
  String get studyPgnTags => 'Теги PGN';

  @override
  String get studyNext => 'Дальше';

  @override
  String get studyBack => 'Назад';

  @override
  String get timeagoRightNow => 'прямо сейчас';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count секунд',
      many: 'через $count секунд',
      few: 'через $count секунды',
      one: 'через $count секунду',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count минут',
      many: 'через $count минут',
      few: 'через $count минуты',
      one: 'через $count минуту',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count часов',
      many: 'через $count часов',
      few: 'через $count часа',
      one: 'через $count час',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count дней',
      many: 'через $count дней',
      few: 'через $count дня',
      one: 'через $count день',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count недель',
      many: 'через $count недель',
      few: 'через $count недели',
      one: 'через $count неделю',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count месяцев',
      many: 'через $count месяцев',
      few: 'через $count месяца',
      one: 'через $count месяц',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часов назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недель назад',
      many: '$count недель назад',
      few: '$count недели назад',
      one: '$count неделю назад',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяцев назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => 'Шахматы';

  @override
  String get variantStandardTitle => 'Стандартные правила шахмат (FIDE)';

  @override
  String get variantChess960 => 'Шахматы Фишера';

  @override
  String get variantChess960Title => 'Стартовая позиция фигур на последней линии определяется случайно.';

  @override
  String get variantKingOfTheHill => 'Царь горы';

  @override
  String get variantKingOfTheHillTitle => 'Проведите короля в центр доски, чтобы выиграть партию.';

  @override
  String get variantThreeCheck => 'Три шаха';

  @override
  String get variantThreeCheckTitle => 'Объявите 3 шаха, чтобы победить.';

  @override
  String get variantAntichess => 'Анти-Шахматы';

  @override
  String get variantAntichessTitle => 'Проиграйте все ваши фигуры (или получите пат), чтобы выиграть игру.';

  @override
  String get variantAtomic => 'Атомные шахматы';

  @override
  String get variantAtomicTitle => 'Взорвите короля противника, чтобы победить.';

  @override
  String get variantHorde => 'Орда';

  @override
  String get variantHordeTitle => 'Одна сторона имеет большое количество пешек, когда другая имеет стандартный набор фигур.';

  @override
  String get variantRacingKings => 'Гонка королей';

  @override
  String get variantRacingKingsTitle => 'Проведите своего короля на другою сторону доски, чтобы победить.';

  @override
  String get variantCrazyhouse => 'Крейзихаус';

  @override
  String get variantCrazyhouseTitle => 'Съеденные фигуры могут быть возвращены на доску вместо хода фигурой.';

  @override
  String get variantFromPosition => 'С позиции';

  @override
  String get variantFromPositionTitle => 'Стандартные шахматы с заданной позиции';
}
