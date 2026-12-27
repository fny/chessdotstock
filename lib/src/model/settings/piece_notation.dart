import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

/// A provider that gives the user's preferred piece notation.
final pieceNotationProvider = NotifierProvider<PieceNotationPreference, PieceNotationPref>(
  PieceNotationPreference.new,
  name: 'PieceNotationProvider',
);

/// How the pieces are written in the moves.
enum PieceNotation() {
  symbol,
  letter;

  String label(AppLocalizations l10n) => switch (this) {
    .symbol => l10n.preferencesChessPieceSymbol,
    .letter => l10n.preferencesPgnLetter,
  };
}

class PieceNotationPreference()
    extends Notifier<PieceNotationPref>
    with PreferencesStorage<PieceNotationPref> {
  @override
  final prefCategory = PrefCategory.pieceNotation;

  @override
  PieceNotationPref get defaults => const PieceNotationPref(.symbol);

  @override
  PieceNotationPref fromJson(Map<String, dynamic> json) => PieceNotationPref(
    // The values of Lichess.
    json['pieceNotation'] == 1 ? .letter : .symbol,
  );

  @override
  PieceNotationPref build() => fetch();

  Future<void> set(PieceNotation value) => save(PieceNotationPref(value));
}

class const PieceNotationPref(final PieceNotation value) implements Serializable {
  @override
  Map<String, dynamic> toJson() => {'pieceNotation': value.index};

  @override
  bool operator ==(Object other) => other is PieceNotationPref && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
