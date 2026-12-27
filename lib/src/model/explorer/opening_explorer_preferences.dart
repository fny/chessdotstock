import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'opening_explorer_preferences.freezed.dart';
part 'opening_explorer_preferences.g.dart';

final openingExplorerPreferencesProvider =
    NotifierProvider<OpeningExplorerPreferences, OpeningExplorerPrefs>(
      OpeningExplorerPreferences.new,
      name: 'OpeningExplorerPreferencesProvider',
    );

class OpeningExplorerPreferences()
    extends Notifier<OpeningExplorerPrefs>
    with PreferencesStorage<OpeningExplorerPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.openingExplorer;

  @override
  @protected
  OpeningExplorerPrefs get defaults => OpeningExplorerPrefs.defaults;

  @override
  OpeningExplorerPrefs fromJson(Map<String, dynamic> json) => OpeningExplorerPrefs.fromJson(json);

  @override
  OpeningExplorerPrefs build() {
    return fetch();
  }

  Future<void> setMasterDbDates({DateTime? since, DateTime? until}) => save(
    state.copyWith(
      masterDb: state.masterDb.copyWith(since: since, until: until),
    ),
  );
}

@Freezed(fromJson: true, toJson: true)
sealed class const OpeningExplorerPrefs._() with _$OpeningExplorerPrefs implements Serializable {
  const factory({required MasterDb masterDb}) = _OpeningExplorerPrefs;

  static const defaults = OpeningExplorerPrefs(masterDb: MasterDb.defaults);

  factory fromJson(Map<String, dynamic> json) {
    return _$OpeningExplorerPrefsFromJson(json);
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const MasterDb._() with _$MasterDb {
  /// Year range of the games, both ends inclusive. Only the year of each date is used. A null bound
  /// means unbounded.
  const factory({DateTime? since, DateTime? until}) = _MasterDb;

  static final earliestDate = DateTime.utc(1952);
  static const defaults = MasterDb();

  factory fromJson(Map<String, dynamic> json) {
    return _$MasterDbFromJson(json);
  }
}
