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
  String get strength => '강도';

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

  @override
  String get inaccuracy => '부정확한 수';

  @override
  String get mistake => '실수';

  @override
  String get blunder => '블런더';

  @override
  String get victory => '승리';

  @override
  String get defeat => '패배';

  @override
  String get appTitle => 'Stockfish로 Chess.com 대국 분석';

  @override
  String get appRunsOnDevice => '내 기기에서 실행됩니다';

  @override
  String get appUsername => 'Chess.com 사용자 이름';

  @override
  String get appLoadGames => '대국 불러오기';

  @override
  String get appUsernameRules => '사용자 이름에는 문자, 숫자, -, _만 사용할 수 있습니다.';

  @override
  String appPlayerNotFound(String param) {
    return 'Chess.com에 “$param”(이)라는 플레이어가 없습니다.';
  }

  @override
  String get appSwitchPlayer => '플레이어 변경';

  @override
  String get appAnotherUsername => '다른 Chess.com 사용자 이름';

  @override
  String get appAddPlayer => '플레이어 추가';

  @override
  String get appGamesNotLoaded => 'Chess.com에서 대국을 불러오지 못했습니다. 연결을 확인하세요.';

  @override
  String get appAll => '전체';

  @override
  String get appDaily => '데일리';

  @override
  String get appOffline => 'Chess.com에 연결할 수 없습니다. 이 기기에 이미 있는 대국을 표시합니다.';

  @override
  String appLastUpdate(String param) {
    return 'Chess.com 마지막 업데이트: $param';
  }

  @override
  String get appAllGamesShown => '모든 대국을 표시했습니다.';

  @override
  String get appNoRecentGames => '최근 대국이 없습니다.';

  @override
  String get appNoOtherRecentGames => '다른 최근 대국이 없습니다.';

  @override
  String get appOlderGamesNotLoaded => '이전 대국을 불러오지 못했습니다.';

  @override
  String get appLookFurtherBack => '더 이전 대국 찾기';

  @override
  String get appNotSupported => '지원되지 않음';

  @override
  String get appAnalyzeGame => '이 대국 분석';

  @override
  String get appCancelAnalysis => '분석 취소';

  @override
  String get appOpenOnChessCom => 'Chess.com에서 열기';

  @override
  String get appPausedForBoard => '보드가 엔진을 사용하는 동안 일시 중지됨';

  @override
  String appAnalyzingPosition(String current, String total) {
    return '포지션 분석 중: $current/$total';
  }

  @override
  String appAnalyzingGame(String current, String total) {
    return '대국 분석 중: $current/$total';
  }

  @override
  String get appLichessCloud => 'Lichess 클라우드';

  @override
  String get appWaitingForTurn => '이 대국은 차례를 기다리고 있습니다.';

  @override
  String get appAnalyzeNow => '지금 분석';

  @override
  String appAnalysisBy(String param) {
    return '분석 엔진: $param';
  }

  @override
  String appAnalyzeAgain(String param) {
    return '다시 분석: $param';
  }

  @override
  String get appChangeLevel => '수준 변경';

  @override
  String get appGetLichessAnalysis => 'Lichess에서 분석 가져오기';

  @override
  String get appAnalysisLevel => '분석 수준';

  @override
  String get appLevelQuick => '빠름';

  @override
  String get appLevelQuickInfo => '뚜렷한 실수를 찾습니다';

  @override
  String get appLevelStandardInfo => '적절한 균형';

  @override
  String get appLevelStrong => '강함';

  @override
  String get appLevelStrongInfo => 'Lichess 분석과 비슷함';

  @override
  String get appLevelDeep => '깊음';

  @override
  String get appLevelDeepInfo => '복잡한 포지션용';

  @override
  String get appLevelMaximum => '최대';

  @override
  String get appLevelMaximumInfo => '느리고 배터리 소모가 큼';

  @override
  String get appLevelCustomInfo => '직접 한도를 설정하세요';

  @override
  String get appCustomLimit => '사용자 지정 한도';

  @override
  String get appNodes => '노드';

  @override
  String appNodesX(String param) {
    return '$param 노드';
  }

  @override
  String get appNodesPerPosition => '포지션당 노드 수';

  @override
  String appNodesPerPositionX(String param) {
    return '포지션당 $param 노드';
  }

  @override
  String get appDepth => '깊이';

  @override
  String get appTimePerPosition => '포지션당 시간';

  @override
  String appPerPositionX(String param) {
    return '포지션당 $param';
  }

  @override
  String get appComputing => '연산';

  @override
  String get appProcessorCores => '프로세서 코어';

  @override
  String get appProcessorCoresInfo => '코어가 많을수록 빠르지만 배터리를 더 많이 사용합니다.';

  @override
  String get appProcessorCoresShared => '분석 보드에서도 사용됩니다.';

  @override
  String get appUseLichessCloud => 'Lichess 클라우드 사용';

  @override
  String get appUseLichessCloudInfo => '잘 알려진 오프닝의 깊은 평가를 직접 계산하지 않고 lichess.org에서 가져옵니다. 포지션은 사용자 이름 없이 Lichess로 전송됩니다.';

  @override
  String get appImportQuestion => '이 대국을 Lichess로 가져올까요?';

  @override
  String get appImportInfo => 'Lichess는 자체 서버에서 대국을 분석할 수 있지만 대국의 사본이 필요합니다. 사본의 주소를 아는 사람은 누구나 볼 수 있으며, 사본은 삭제할 수 없습니다.';

  @override
  String get appImport => '가져오기';

  @override
  String get appLichessAnalysisReceived => '이제 Lichess의 분석이 표시됩니다.';

  @override
  String get appNotAnalyzedYet => '아직 분석되지 않음';

  @override
  String appNotAnalyzedYetInfo(String param) {
    return 'Lichess에서 대국을 열고 로그인한 다음 “$param”을(를) 누르세요. 완료되면 돌아와서 분석을 다시 가져오세요.';
  }

  @override
  String get appOpenLichess => 'Lichess 열기';

  @override
  String get appLichessTooManyRequests => 'Lichess에 요청을 너무 많이 보냈습니다. 1분 후에 다시 시도하세요.';

  @override
  String appLichessRefused(String param) {
    return 'Lichess가 요청을 거부했습니다($param).';
  }

  @override
  String get appLichessUnreachable => 'Lichess에 연결하지 못했습니다.';

  @override
  String get appAnalysis => '분석';

  @override
  String get appBoardEngine => '분석 보드 엔진';

  @override
  String get appAppearance => '화면 표시';

  @override
  String get appData => '데이터';

  @override
  String get appDeleteAnalyses => '분석 삭제';

  @override
  String get appDeleteAllAnalyses => '모든 분석 삭제';

  @override
  String appAnalyzedGames(String param) {
    return '분석한 대국: $param';
  }

  @override
  String get appAboutInfo => 'ChessDotStock은 Lichess Mobile의 코드와 Stockfish로 만든 자유 소프트웨어(GPL-3.0)입니다. Lichess 또는 Chess.com과 제휴 관계가 없습니다.';

  @override
  String get appOriginalCode => 'Lichess Mobile 원본 코드';

  @override
  String get appLicenses => '라이선스';

  @override
  String get appMovingPieces => '기물 이동';

  @override
  String get appSameAsDevice => '기기와 동일';

  @override
  String get appMasterGames => '마스터 대국';

  @override
  String get appExplorerError => '오프닝 탐색기 데이터를 불러오지 못했습니다.';

  @override
  String get appNotInTablebase => '테이블베이스에 없는 포지션입니다.';

  @override
  String get appTablebaseError => '테이블베이스 데이터를 불러오지 못했습니다.';

  @override
  String get appWinOr50MoveDraw => '승리 또는 50수 규칙 무승부';

  @override
  String get appLossOr50MoveDraw => '패배 또는 50수 규칙 무승부';

  @override
  String get appDownloadingNnue => 'NNUE 파일 다운로드 중';

  @override
  String get appDownloadNnue => 'NNUE 파일 다운로드';

  @override
  String get appDeleteNnue => '사용할 수 없는 NNUE 파일 삭제';

  @override
  String get appDeleteNnueInfo => '이 기기의 일부 NNUE 파일은 엔진에서 사용할 수 없습니다. 삭제하면 공간이 확보되고 다시 다운로드할 수 있습니다.';

  @override
  String get appEngineEvaluation => '엔진 평가';

  @override
  String get appEngineStopped => '체스 엔진이 응답하지 않습니다. 다시 사용하려면 앱을 다시 시작하세요.';

  @override
  String get appGreen => '초록색';

  @override
  String get appRed => '빨간색';

  @override
  String get appBlue => '파란색';

  @override
  String get appYellow => '노란색';

  @override
  String get appDimBoard => '다크 모드에서 보드 어둡게';

  @override
  String appDimBoardInfo(String param) {
    return '“$param”이(가) 켜져 있으면 사용할 수 없음';
  }

  @override
  String get appGameNotAnalyzed => '대국을 분석하지 못했습니다.';

  @override
  String get appReasonNoMoves => '기보에 수가 없습니다.';

  @override
  String get appReasonVariant => '이 체스 변형은 지원되지 않습니다.';

  @override
  String get appReasonUnreadable => '이 대국을 읽지 못했습니다.';

  @override
  String get appReasonEngine => '엔진이 중지되었습니다.';

  @override
  String get appMateUnavoidable => '이제 체크메이트를 피할 수 없습니다';

  @override
  String get appLostMate => '강제 체크메이트 수순을 놓쳤습니다';

  @override
  String get appLevelStandard => '표준';

  @override
  String get appLevelCustom => '사용자 지정';

  @override
  String get appTime => '시간';
}
