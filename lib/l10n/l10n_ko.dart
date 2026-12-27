// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get mobileAmoledBlack => 'AMOLED 블랙';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return '정말로 NNUE 파일($param)을 다운로드하시겠습니까?';
  }

  @override
  String get mobileBoardPositionLandscape => '가로 화면에서의 보드 위치';

  @override
  String get mobileBoardSettings => '체스판 설정';

  @override
  String get mobileChessEngine => '체스 엔진';

  @override
  String get mobileChooseCustomBackground => '사용자 지정 배경 고르기';

  @override
  String get mobileClearButton => '지우기';

  @override
  String get mobileCustomizeButton => '맞춤설정';

  @override
  String get mobileNextMistake => '다음 실수';

  @override
  String get mobileOkButton => '확인';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => '오프닝 탐색기는 오프라인 상태에서 이용할 수 없습니다.';

  @override
  String get mobilePgnCopied => 'PGN 복사 완료.';

  @override
  String get mobilePositionLeft => '왼쪽';

  @override
  String get mobilePositionRight => '오른쪽';

  @override
  String get mobilePrefMagnifyDraggedPiece => '드래그 중 기물 확대';

  @override
  String get mobilePreviousPage => '이전';

  @override
  String get mobileServerAnalysis => '서버 분석';

  @override
  String get mobileSettingsCustomBackgroundPresets => '프리셋';

  @override
  String get mobileSettingsDrawnShapeColor => '그려진 도형의 색상';

  @override
  String get mobileSettingsDrawnShapeColorHelp => '해당 색상은 두 손가락을 사용하여 그리는 도형들에 적용됩니다.';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => '스와이프로 배경 바꾸기';

  @override
  String get mobileSettingsPieceShiftMethodEither => '탭 또는 드래그';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => '현재 위치와 원하는 위치에 탭하기';

  @override
  String get mobileSettingsShapeDrawing => '모양 그리기';

  @override
  String get mobileSettingsShapeDrawingSubtitle => '두 손가락을 사용해 모양을 그릴 수 있습니다. 한 손가락을 빈 칸에 누른채로, 다른 손가락으로 원하는 칸을 탭하거나 드래그해서 모양을 그리세요.';

  @override
  String get mobileSettingsShowBorder => '보드 테두리 보이기';

  @override
  String get mobileSettingsTouchFeedback => '터치 피드백';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => '기물을 움직이거나 잡았을 때 기기가 짧게 진동합니다.';

  @override
  String get mobileShare => '공유';

  @override
  String get mobileShareGamePGN => 'PGN 공유';

  @override
  String get mobileShareGameURL => '게임 URL 공유';

  @override
  String get mobileShareLocalAnalysisPgn => '로컬 분석 PGN 공유';

  @override
  String get mobileSharePositionAsFEN => 'FEN으로 공유';

  @override
  String get mobileShowComments => '댓글 보기';

  @override
  String get mobileShowEngineLines => '엔진 라인 보이기';

  @override
  String get mobileShowEvaluationGauge => '엔진 평가치 표시';

  @override
  String get mobileSmallBoard => '작은 보드';

  @override
  String get mobileSomethingWentWrong => '문제가 발생했습니다.';

  @override
  String get mobileStopShowingThreat => '위험요소 표시하지 않기';

  @override
  String get mobileTablebaseOffline => '테이블베이스는 오프라인에서 사용할 수 없습니다.';

  @override
  String get mobileTheme => '테마';

  @override
  String get preferencesDisplay => '화면';

  @override
  String get preferencesPieceAnimation => '기물 움직임 애니메이션';

  @override
  String get preferencesBoardHighlights => '보드 하이라이트 (마지막 수 및 체크)';

  @override
  String get preferencesPieceDestinations => '기물 착지점 표시 (유효한 움직임 및 미리두기)';

  @override
  String get preferencesBoardCoordinates => '보드 좌표 (A-H, 1-8)';

  @override
  String get preferencesPgnPieceNotation => 'PGN 기물 표기 방식';

  @override
  String get preferencesChessPieceSymbol => '체스 기물 기호';

  @override
  String get preferencesPgnLetter => '알파벳 (K, Q, R, B, N)';

  @override
  String get preferencesGameBehavior => '게임 동작';

  @override
  String get preferencesHowDoYouMovePieces => '기물을 어떻게 움직이나요?';

  @override
  String get preferencesDragPiece => '드래그';

  @override
  String get puzzleGoodMove => '좋은 수 입니다.';

  @override
  String get puzzleBestMove => '가장 좋은 수입니다!';

  @override
  String get puzzleNotTheMove => '그 수가 아닙니다!';

  @override
  String get settingsSettings => '설정';

  @override
  String get waiting => '기다리는 중';

  @override
  String get strength => '난이도';

  @override
  String get checkmate => '체크메이트';

  @override
  String get stalemate => '스테일메이트';

  @override
  String get white => '백';

  @override
  String get black => '흑';

  @override
  String get whiteIsVictorious => '백 승리';

  @override
  String get blackIsVictorious => '흑 승리';

  @override
  String get cheatDetected => '부정행위 감지됨';

  @override
  String get kingInTheCenter => '킹이 중앙에 도달';

  @override
  String get threeChecks => '체크 세 번';

  @override
  String get raceFinished => '킹이 보드 끝에 도달함';

  @override
  String get variantEnding => '변형 종료';

  @override
  String get whiteResigned => '백 기권';

  @override
  String get blackResigned => '흑 기권';

  @override
  String get whiteLeftTheGame => '백 게임 퇴장';

  @override
  String get blackLeftTheGame => '흑 게임 퇴장';

  @override
  String get whiteDidntMove => '백이 수를 두지 않음';

  @override
  String get blackDidntMove => '흑이 수를 두지 않음';

  @override
  String get requestAComputerAnalysis => '컴퓨터 분석 요청하기';

  @override
  String get computerAnalysis => '컴퓨터 분석';

  @override
  String get computerAnalysisDisabled => '컴퓨터 분석 비활성화됨';

  @override
  String get analysis => '분석';

  @override
  String depthX(String param) {
    return '$param 수까지 탐색';
  }

  @override
  String get loadingEngine => '엔진 로드 중...';

  @override
  String get calculatingMoves => '수 계산 중...';

  @override
  String get cloudAnalysis => '클라우드 분석';

  @override
  String get goDeeper => '더 깊게 분석하기';

  @override
  String get showThreat => '위험요소 표시';

  @override
  String get toggleLocalEvaluation => '로컬 분석 전환';

  @override
  String get promoteVariation => '라인 승격하기';

  @override
  String get makeMainLine => '주 라인으로 하기';

  @override
  String get deleteFromHere => '여기서부터 삭제';

  @override
  String get collapseVariations => '라인 접기';

  @override
  String get copyVariationPgn => '이 라인의 PGN을 복사';

  @override
  String get copyMainLinePgn => '주 라인 PGN 복사';

  @override
  String get move => '수';

  @override
  String get insufficientMaterial => '기물 부족';

  @override
  String get pawnMove => '폰 이동';

  @override
  String get capture => '기물 잡기';

  @override
  String get winning => '이기는 수';

  @override
  String get losing => '지는 수';

  @override
  String get unknown => '알 수 없음';

  @override
  String get whiteDrawBlack => '백 / 무승부 / 흑';

  @override
  String get recentGames => '최근 대국';

  @override
  String get topGames => '최고 레이팅 대국';

  @override
  String get noGameFound => '대국을 찾을 수 없습니다';

  @override
  String get maxDepthReached => '최대 깊이 도달!';

  @override
  String get openingExplorer => '오프닝 탐색기';

  @override
  String get winPreventedBy50MoveRule => '50수 규칙에 의하여 승리가 불가능합니다';

  @override
  String get lossSavedBy50MoveRule => '50수 규칙에 의하여 패배가 불가능합니다';

  @override
  String get unknownDueToRounding => 'DTZ 수치의 반올림 때문에 추천된 테이블베이스 라인을 따라야만 승리 및 패배가 보장됩니다.';

  @override
  String get enable => '활성화';

  @override
  String get bestMoveArrow => '최선의 수 화살표';

  @override
  String get multipleLines => '다중 라인 수';

  @override
  String get searchTime => '검색 시간';

  @override
  String get searchTimeDescription => '새로운 포지션을 평가할 시간 설정';

  @override
  String get moveTimes => '이동 시간';

  @override
  String get flipBoard => '보드 돌리기';

  @override
  String get engineSettings => '엔진 설정';

  @override
  String get threefoldRepetition => '3회 동형반복';

  @override
  String get drawClaimed => '무승부 처리됨';

  @override
  String get draw => '무승부';

  @override
  String get games => '대국';

  @override
  String get yesterday => '어제';

  @override
  String get correspondence => '통신 대국';

  @override
  String get cancel => '취소';

  @override
  String get whiteRanOutOfTime => '백 시간 초과';

  @override
  String get blackRanOutOfTime => '흑 시간 초과';

  @override
  String get accept => '수락';

  @override
  String get playingRightNow => '지금 대국 중';

  @override
  String get finished => '종료됨';

  @override
  String get gameAborted => '대국 중단됨';

  @override
  String get standard => '스탠다드';

  @override
  String get casual => '레이팅 미반영';

  @override
  String get rated => '레이팅 반영';

  @override
  String get openingExplorerAndTablebase => '오프닝 탐색기 & 테이블베이스';

  @override
  String get retry => '재시도';

  @override
  String get more => '더보기';

  @override
  String get duration => '경기 시간';

  @override
  String get advancedSettings => '고급 설정';

  @override
  String get stop => '중지';

  @override
  String get movesPlayed => '말 이동 횟수';

  @override
  String get startPosition => '시작 포지션';

  @override
  String get inlineNotation => '기보법 가로쓰기';

  @override
  String get privacyPolicy => '개인정보취급방침';

  @override
  String get sound => '소리';

  @override
  String get menu => '메뉴';

  @override
  String get about => 'Lichess 개요';

  @override
  String get sourceCode => '소스 코드';

  @override
  String get averageCentipawnLoss => '평균 CP(centipawn) 손실';

  @override
  String get accuracy => '정확도';

  @override
  String get toggleGlyphAnnotations => '수 주석 켜기/끄기';

  @override
  String get viewTheSolution => '정답 보기';

  @override
  String get anonymous => '익명 플레이어';

  @override
  String get language => '언어';

  @override
  String get background => '배경';

  @override
  String get light => '밝게';

  @override
  String get dark => '어둡게';

  @override
  String get deviceTheme => '기기 테마';

  @override
  String get board => '보드';

  @override
  String get boardReset => '기본 색상으로 되돌리기';

  @override
  String get pieceSet => '기물 세트';

  @override
  String bestWasX(String param) {
    return '최선의 수는 $param';
  }

  @override
  String get evaluatingYourMove => '수를 평가 중입니다 ...';

  @override
  String get learnFromYourMistakes => '실수에서 배우기';

  @override
  String get skipThisMove => '이 수 넘기기';

  @override
  String get next => '다음으로';

  @override
  String xWasPlayed(String param) {
    return '$param을 뒀었습니다';
  }

  @override
  String get findBetterMoveForWhite => '백에게 좀 더 나은 수를 찾아보세요';

  @override
  String get findBetterMoveForBlack => '흑에게 좀 더 나은 수를 찾아보세요';

  @override
  String get youCanDoBetter => '더 잘할 수 있어요';

  @override
  String get tryAnotherMoveForWhite => '백의 또 다른 수를 찾아보세요';

  @override
  String get tryAnotherMoveForBlack => '흑의 또 다른 수를 찾아보세요';

  @override
  String get solution => '해답';

  @override
  String get noMistakesFoundForWhite => '백에게 실수는 없었습니다';

  @override
  String get noMistakesFoundForBlack => '흑에게 실수는 없었습니다';

  @override
  String get doneReviewingWhiteMistakes => '백의 실수 탐색이 종료됨';

  @override
  String get doneReviewingBlackMistakes => '흑의 실수 탐색이 종료됨';

  @override
  String get doItAgain => '다시 하기';

  @override
  String get reviewWhiteMistakes => '백의 실수 탐색하기';

  @override
  String get reviewBlackMistakes => '흑의 실수 탐색하기';

  @override
  String get advantage => '이점';

  @override
  String get opening => '오프닝';

  @override
  String get middlegame => '미들게임';

  @override
  String get endgame => '엔드게임';

  @override
  String get ultraBullet => '울트라불릿';

  @override
  String get bullet => '불릿';

  @override
  String get blitz => '블리츠';

  @override
  String get rapid => '래피드';

  @override
  String get classical => '클래시컬';

  @override
  String get since => '부터';

  @override
  String get until => '까지';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 블런더',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 실수',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 부정확한 수',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초',
    );
    return '$_temp0';
  }

  @override
  String get studyRemove => '삭제';

  @override
  String get studyPgnTags => 'PGN 태그';

  @override
  String get studyNext => '다음';

  @override
  String get studyBack => '뒤로';

  @override
  String get timeagoRightNow => '지금';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 후',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 전',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 전',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => '스탠다드';

  @override
  String get variantStandardTitle => '체스(FIDE)의 표준 규칙';

  @override
  String get variantChess960 => '체스960';

  @override
  String get variantChess960Title => '백의 1랭크, 흑의 8랭크에 있는 기물의 시작 위치가 무작위로 변경됩니다.';

  @override
  String get variantKingOfTheHill => '언덕의 왕';

  @override
  String get variantKingOfTheHillTitle => '킹을 중앙 칸에 놓으면 승리합니다.';

  @override
  String get variantThreeCheck => '3체크';

  @override
  String get variantThreeCheckTitle => '상대방을 세 번 체크하면 승리합니다.';

  @override
  String get variantAntichess => '안티체스';

  @override
  String get variantAntichessTitle => '모든 기물을 잃거나 스테일메이트되면 승리합니다.';

  @override
  String get variantAtomic => '아토믹';

  @override
  String get variantAtomicTitle => '상대의 킹을 터뜨려버리면 승리합니다.';

  @override
  String get variantHorde => '호드';

  @override
  String get variantHordeTitle => '한 쪽은 다수의 폰으로, 다른 쪽은 일반적인 기물로 경기합니다.';

  @override
  String get variantRacingKings => '킹 경주';

  @override
  String get variantRacingKingsTitle => '킹이 보드 반대편 끝까지 도달하면 승리합니다.';

  @override
  String get variantCrazyhouse => '크레이지하우스';

  @override
  String get variantCrazyhouseTitle => '자신의 차례일 때, 기물을 움직이는 대신 잡았던 기물을 자신의 색으로 보드에 소환할 수 있습니다.';

  @override
  String get variantFromPosition => '정해진 보드판에서 시작';

  @override
  String get variantFromPositionTitle => '사용자가 지정한 포지션으로 시작하는 일반 체스';
}
