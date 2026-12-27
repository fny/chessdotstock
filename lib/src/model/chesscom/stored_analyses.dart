import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/chesscom/chesscom_storage.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository_providers.dart';

/// A provider for the outlines of all the analyses on this device.
final storedAnalysesProvider = AsyncNotifierProvider<StoredAnalyses, IMap<GameId, AnalysisSummary>>(
  StoredAnalyses.new,
  name: 'StoredAnalysesProvider',
);

class StoredAnalyses() extends AsyncNotifier<IMap<GameId, AnalysisSummary>> {
  @override
  Future<IMap<GameId, AnalysisSummary>> build() async {
    final storage = await ref.watch(chessComStorageProvider.future);
    return IMap(await storage.getAnalysisSummaries());
  }

  /// Stores the [analysis] of the game [id].
  ///
  /// A screen that shows the game already is told about it by its caller, or reads the game again
  /// if [refresh] is set.
  Future<void> add(GameId id, StoredAnalysis analysis, {bool refresh = false}) async {
    final storage = await ref.read(chessComStorageProvider.future);
    final summaries = await future;
    await storage.saveAnalysis(id, analysis);
    if (!ref.mounted) return;
    state = AsyncData((state.value ?? summaries).add(id, analysis.summary));
    if (refresh) ref.invalidate(archivedGameProvider(id));
  }

  /// Deletes the analysis of the game [id].
  Future<void> remove(GameId id) async {
    final storage = await ref.read(chessComStorageProvider.future);
    final summaries = await future;
    await storage.deleteAnalysis(id);
    if (!ref.mounted) return;
    state = AsyncData((state.value ?? summaries).remove(id));
    ref.invalidate(archivedGameProvider(id));
  }

  Future<void> deleteAll() async {
    final storage = await ref.read(chessComStorageProvider.future);
    await storage.deleteAllAnalyses();
    if (!ref.mounted) return;
    state = const AsyncData(IMapConst({}));
    ref.invalidate(archivedGameProvider);
  }
}
