// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get mobileAmoledBlack => 'Noir AMOLED';

  @override
  String mobileAreYouSureDownloadNnue(String param) {
    return 'Êtes-vous sûr de vouloir télécharger le fichier NNUE ($param) ?';
  }

  @override
  String get mobileBoardPositionLandscape => 'Position sur l\'échiquier en mode paysage';

  @override
  String get mobileBoardSettings => 'Paramètres de l\'échiquier';

  @override
  String get mobileChessEngine => 'Moteur d’analyse';

  @override
  String get mobileChooseCustomBackground => 'Choisir un fond d\'écran personnalisé';

  @override
  String get mobileClearButton => 'Effacer';

  @override
  String get mobileCustomizeButton => 'Personnaliser';

  @override
  String get mobileNextMistake => 'Erreur suivante';

  @override
  String get mobileOkButton => 'OK';

  @override
  String get mobileOpeningExplorerNotAvailableOffline => 'L\'explorateur d\'ouvertures n\'est pas accessible hors ligne.';

  @override
  String get mobilePgnCopied => 'PGN copié.';

  @override
  String get mobilePositionLeft => 'Côté gauche';

  @override
  String get mobilePositionRight => 'Côté droit';

  @override
  String get mobilePrefMagnifyDraggedPiece => 'Grossir la pièce déplacée';

  @override
  String get mobilePreviousPage => 'Précédent';

  @override
  String get mobileServerAnalysis => 'Analyse par le serveur';

  @override
  String get mobileSettingsCustomBackgroundPresets => 'Préréglages';

  @override
  String get mobileSettingsDrawnShapeColor => 'Couleur des formes dessinées';

  @override
  String get mobileSettingsDrawnShapeColorHelp => 'Cette couleur est utilisée pour les formes dessinées avec deux doigts.';

  @override
  String get mobileSettingsPickAnImageSwipeToDisplay => 'Glisser à gauche pour afficher les autres arrière-plans';

  @override
  String get mobileSettingsPieceShiftMethodEither => 'Tapotez ou faites glisser';

  @override
  String get mobileSettingsPieceShiftMethodTapTwoSquares => 'Tapotez deux cases';

  @override
  String get mobileSettingsShapeDrawing => 'Dessin de forme';

  @override
  String get mobileSettingsShapeDrawingSubtitle => 'Dessinez des formes à l\'aide de deux doigts : maintenez un doigt sur une case vide et faites glisser un autre doigt pour dessiner une forme.';

  @override
  String get mobileSettingsShowBorder => 'Afficher la bordure';

  @override
  String get mobileSettingsTouchFeedback => 'Retour tactile';

  @override
  String get mobileSettingsTouchFeedbackSubtitle => 'Lorsque cette option est activée, l\'appareil vibrera lorsque vous bougez ou capturez une pièce.';

  @override
  String get mobileShare => 'Partager';

  @override
  String get mobileShareGamePGN => 'Partager le PGN';

  @override
  String get mobileShareGameURL => 'Partager l\'URL de la partie';

  @override
  String get mobileShareLocalAnalysisPgn => 'Partager l\'analyse locale (PGN)';

  @override
  String get mobileSharePositionAsFEN => 'Partager la position FEN';

  @override
  String get mobileShowComments => 'Afficher les commentaires';

  @override
  String get mobileShowEngineLines => 'Afficher les variantes du moteur d\'analyse';

  @override
  String get mobileShowEvaluationGauge => 'Afficher la barre d\'évaluation';

  @override
  String get mobileSmallBoard => 'Petit échiquier';

  @override
  String get mobileSomethingWentWrong => 'Une erreur s\'est produite.';

  @override
  String get mobileStopShowingThreat => 'Ne pas afficher la menace';

  @override
  String get mobileTablebaseOffline => 'La base de finales n\'est pas disponible hors ligne.';

  @override
  String get mobileTheme => 'Thème';

  @override
  String get preferencesDisplay => 'Affichage';

  @override
  String get preferencesPieceAnimation => 'Animation des pièces';

  @override
  String get preferencesBoardHighlights => 'Mettre en évidence les cases (dernier coup et échec)';

  @override
  String get preferencesPieceDestinations => 'Cases de destination (coups et pré-coups légaux)';

  @override
  String get preferencesBoardCoordinates => 'Coordonnées (a-h, 1-8)';

  @override
  String get preferencesPgnPieceNotation => 'Notation des coups';

  @override
  String get preferencesChessPieceSymbol => 'Figurine de la pièce';

  @override
  String get preferencesPgnLetter => 'Lettre de la pièce (K, Q, R, B, N)';

  @override
  String get preferencesGameBehavior => 'Comportement du jeu';

  @override
  String get preferencesHowDoYouMovePieces => 'Comment voulez-vous déplacer les pièces ?';

  @override
  String get preferencesDragPiece => 'Faire glisser la pièce';

  @override
  String get puzzleGoodMove => 'Bon coup';

  @override
  String get puzzleBestMove => 'Meilleur coup  !';

  @override
  String get puzzleNotTheMove => 'Ce n\'est pas le coup !';

  @override
  String get settingsSettings => 'Paramètres';

  @override
  String get waiting => 'En attente';

  @override
  String get strength => 'Niveau';

  @override
  String get checkmate => 'Échec et mat';

  @override
  String get stalemate => 'Pat';

  @override
  String get white => 'Blancs';

  @override
  String get black => 'Noirs';

  @override
  String get whiteIsVictorious => 'Victoire des Blancs';

  @override
  String get blackIsVictorious => 'Victoire des Noirs';

  @override
  String get cheatDetected => 'Tricherie détectée';

  @override
  String get kingInTheCenter => 'Roi au centre';

  @override
  String get threeChecks => 'Trois échecs';

  @override
  String get raceFinished => 'Course terminée';

  @override
  String get variantEnding => 'Fin par variante';

  @override
  String get whiteResigned => 'Les Blancs abandonnent';

  @override
  String get blackResigned => 'Les Noirs abandonnent';

  @override
  String get whiteLeftTheGame => 'Les Blancs ont quitté la partie';

  @override
  String get blackLeftTheGame => 'Les Noirs ont quitté la partie';

  @override
  String get whiteDidntMove => 'Les Blancs n\'ont pas bougé';

  @override
  String get blackDidntMove => 'Les Noirs n\'ont pas bougé';

  @override
  String get requestAComputerAnalysis => 'Demander une analyse automatique';

  @override
  String get computerAnalysis => 'Analyse de l\'ordinateur';

  @override
  String get computerAnalysisDisabled => 'Analyse de l\'ordinateur désactivée';

  @override
  String get analysis => 'Échiquier d\'analyse';

  @override
  String depthX(String param) {
    return 'Profondeur $param';
  }

  @override
  String get loadingEngine => 'Chargement en cours...';

  @override
  String get calculatingMoves => 'Calcul des coups...';

  @override
  String get cloudAnalysis => 'Analyse dans le cloud';

  @override
  String get goDeeper => 'Analyser plus profondément';

  @override
  String get showThreat => 'Voir la menace';

  @override
  String get toggleLocalEvaluation => 'Activer/désactiver l\'évaluation locale';

  @override
  String get promoteVariation => 'Promouvoir la variante';

  @override
  String get makeMainLine => 'En faire la variante principale';

  @override
  String get deleteFromHere => 'Supprimer à partir d\'ici';

  @override
  String get collapseVariations => 'Masquer les variantes';

  @override
  String get copyVariationPgn => 'Copier le PGN de la variante';

  @override
  String get copyMainLinePgn => 'Copier la ligne principale en tant que PGN';

  @override
  String get move => 'Coup';

  @override
  String get insufficientMaterial => 'Matériel insuffisant';

  @override
  String get pawnMove => 'Coup de pion';

  @override
  String get capture => 'Prise';

  @override
  String get winning => 'Gagnant';

  @override
  String get losing => 'Perdant';

  @override
  String get unknown => 'Inconnu';

  @override
  String get whiteDrawBlack => 'Blancs / Nulle / Noirs';

  @override
  String get recentGames => 'Parties récentes';

  @override
  String get topGames => 'Meilleures parties';

  @override
  String get noGameFound => 'Aucune partie trouvée';

  @override
  String get maxDepthReached => 'Profondeur maximale atteinte !';

  @override
  String get openingExplorer => 'Explorateur d\'ouvertures';

  @override
  String get winPreventedBy50MoveRule => 'Gain empêché par la règle des 50 coups';

  @override
  String get lossSavedBy50MoveRule => 'Défaite évitée par la règle des 50 coups';

  @override
  String get unknownDueToRounding => 'Victoire/défaite garantie uniquement si la variante recommandée de la table de finale a été suivie depuis la dernière capture ou le dernier coup de pion, en raison de l’arrondi possible de valeurs DTZ faisant partie de tables de finale Syzygy.';

  @override
  String get enable => 'Activée';

  @override
  String get bestMoveArrow => 'Flèche du meilleur coup';

  @override
  String get multipleLines => 'Lignes d\'analyse';

  @override
  String get searchTime => 'Temps d\'analyse';

  @override
  String get searchTimeDescription => 'Établir le temps d\'analyse des nouvelles positions';

  @override
  String get moveTimes => 'Temps par coup';

  @override
  String get flipBoard => 'Tourner l\'échiquier';

  @override
  String get engineSettings => 'Paramètres du moteur d\'analyse';

  @override
  String get threefoldRepetition => 'Triple répétition';

  @override
  String get drawClaimed => 'Nulle revendiquée';

  @override
  String get draw => 'Partie nulle';

  @override
  String get games => 'Parties';

  @override
  String get yesterday => 'Hier';

  @override
  String get correspondence => 'Correspondance';

  @override
  String get cancel => 'Annuler';

  @override
  String get whiteRanOutOfTime => 'Les blancs sont tombés au temps';

  @override
  String get blackRanOutOfTime => 'Les noirs sont tombés au temps';

  @override
  String get accept => 'Accepter';

  @override
  String get playingRightNow => 'En cours';

  @override
  String get finished => 'Terminé';

  @override
  String get gameAborted => 'Partie annulée';

  @override
  String get standard => 'Standard';

  @override
  String get casual => 'Amical';

  @override
  String get rated => 'Classé';

  @override
  String get openingExplorerAndTablebase => 'Arbre d\'ouvertures & tables de finales';

  @override
  String get retry => 'Réessayer';

  @override
  String get more => 'Plus';

  @override
  String get duration => 'Durée';

  @override
  String get advancedSettings => 'Paramètres avancés';

  @override
  String get stop => 'Arrêter';

  @override
  String get movesPlayed => 'Coups joués';

  @override
  String get startPosition => 'Position de départ';

  @override
  String get inlineNotation => 'Notation en ligne';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get sound => 'Son';

  @override
  String get menu => 'Menu';

  @override
  String get about => 'À propos';

  @override
  String get sourceCode => 'Code source';

  @override
  String get averageCentipawnLoss => 'Perte moyenne en centipions';

  @override
  String get accuracy => 'Précision';

  @override
  String get toggleGlyphAnnotations => 'Activer/désactiver les annotations en symboles';

  @override
  String get viewTheSolution => 'Regarder la solution';

  @override
  String get anonymous => 'Anonyme';

  @override
  String get language => 'Langue';

  @override
  String get background => 'Arrière-plan';

  @override
  String get light => 'Lumineux';

  @override
  String get dark => 'Sombre';

  @override
  String get deviceTheme => 'Thème de l\'appareil';

  @override
  String get board => 'Échiquier';

  @override
  String get boardReset => 'Rétablir les couleurs par défaut';

  @override
  String get pieceSet => 'Jeu de pièces';

  @override
  String bestWasX(String param) {
    return 'Le meilleur coup était $param';
  }

  @override
  String get evaluatingYourMove => 'Evaluation de votre coup ...';

  @override
  String get learnFromYourMistakes => 'Apprendre de vos erreurs';

  @override
  String get skipThisMove => 'Passer ce coup';

  @override
  String get next => 'Suivant';

  @override
  String xWasPlayed(String param) {
    return '$param a été joué';
  }

  @override
  String get findBetterMoveForWhite => 'Trouvez un meilleur coup pour les Blancs';

  @override
  String get findBetterMoveForBlack => 'Trouvez un meilleur coup pour les Noirs';

  @override
  String get youCanDoBetter => 'Vous pouvez faire mieux';

  @override
  String get tryAnotherMoveForWhite => 'Essayez un autre coup pour les Blancs';

  @override
  String get tryAnotherMoveForBlack => 'Essayez un autre coup pour les Noirs';

  @override
  String get solution => 'Solution';

  @override
  String get noMistakesFoundForWhite => 'Pas d\'erreur trouvée pour les Blancs';

  @override
  String get noMistakesFoundForBlack => 'Pas d\'erreur trouvée pour les Noirs';

  @override
  String get doneReviewingWhiteMistakes => 'Fin d\'examen des erreurs des Blancs';

  @override
  String get doneReviewingBlackMistakes => 'Fin d\'examen des erreurs des Noirs';

  @override
  String get doItAgain => 'Recommencer';

  @override
  String get reviewWhiteMistakes => 'Revoir les erreurs des Blancs';

  @override
  String get reviewBlackMistakes => 'Revoir les erreurs des Noirs';

  @override
  String get advantage => 'Avantage';

  @override
  String get opening => 'Ouverture';

  @override
  String get middlegame => 'Milieu de partie';

  @override
  String get endgame => 'Fin de partie';

  @override
  String get ultraBullet => 'Ultrabullet';

  @override
  String get bullet => 'Bullet';

  @override
  String get blitz => 'Blitz';

  @override
  String get rapid => 'Rapide';

  @override
  String get classical => 'Classique';

  @override
  String get since => 'De';

  @override
  String get until => 'À';

  @override
  String numberBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gaffes',
      one: '$count Gaffe',
    );
    return '$_temp0';
  }

  @override
  String numberMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erreurs',
      one: '$count Erreur',
    );
    return '$_temp0';
  }

  @override
  String numberInaccuracies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Imprécisions',
      one: '$count Imprécision',
    );
    return '$_temp0';
  }

  @override
  String nbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String nbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '$count seconde',
    );
    return '$_temp0';
  }

  @override
  String get studyRemove => 'Supprimer';

  @override
  String get studyPgnTags => 'Étiquettes PGN';

  @override
  String get studyNext => 'Suivant';

  @override
  String get studyBack => 'Retour';

  @override
  String get timeagoRightNow => 'à l\'instant';

  @override
  String timeagoInNbSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count secondes',
      one: 'dans $count seconde',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count minutes',
      one: 'dans $count minute',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count heures',
      one: 'dans $count heure',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count semaines',
      one: 'dans $count semaine',
    );
    return '$_temp0';
  }

  @override
  String timeagoInNbMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count mois',
      one: 'dans $count mois',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a $count minute',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a $count heure',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count semaines',
      one: 'il y a $count semaine',
    );
    return '$_temp0';
  }

  @override
  String timeagoNbMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a $count mois',
    );
    return '$_temp0';
  }

  @override
  String get variantStandard => 'Standard';

  @override
  String get variantStandardTitle => 'Règles standard des échecs (FIDE)';

  @override
  String get variantChess960 => 'Échecs 960';

  @override
  String get variantChess960Title => 'La position de départ des pièces de la première rangée est randomisée.';

  @override
  String get variantKingOfTheHill => 'Roi de la colline';

  @override
  String get variantKingOfTheHillTitle => 'Amenez votre roi au centre pour gagner la partie.';

  @override
  String get variantThreeCheck => 'Trois-échecs';

  @override
  String get variantThreeCheckTitle => 'Mettez votre adversaire en échec trois fois pour gagner la partie.';

  @override
  String get variantAntichess => 'Antiéchecs';

  @override
  String get variantAntichessTitle => 'Si vous perdez toutes vos pièces (ou êtes en pat), vous gagnez la partie.';

  @override
  String get variantAtomic => 'Atomique';

  @override
  String get variantAtomicTitle => 'Faites exploser le roi adverse pour gagner la partie.';

  @override
  String get variantHorde => 'Horde';

  @override
  String get variantHordeTitle => 'Un camp a un grand nombre de pions, l\'autre a un nombre de pièces normales.';

  @override
  String get variantRacingKings => 'Sprint des rois';

  @override
  String get variantRacingKingsTitle => 'Amenez votre roi de l\'autre côté de l\'échiquier pour gagner la partie.';

  @override
  String get variantCrazyhouse => 'Crazyhouse';

  @override
  String get variantCrazyhouseTitle => 'Au lieu de bouger une pièce, vous pouvez replacer sur l\'échiquier une pièce capturée.';

  @override
  String get variantFromPosition => 'À partir d\'une position';

  @override
  String get variantFromPositionTitle => 'Échecs standard à partir d\'une position personnalisée';
}
