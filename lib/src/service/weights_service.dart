import 'dart:io';
import 'dart:isolate';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart' show Navigator, Text, showAdaptiveDialog;
import 'package:multistockfish/multistockfish.dart';

final _logger = Logger('EngineWeightsService');

/// A provider for [StockfishNnueService].
final stockfishNnueServiceProvider = Provider<StockfishNnueService>((Ref ref) {
  return StockfishNnueService(ref);
}, name: 'StockfishNnueServiceProvider');

/// A service to manage the NNUE file for the Stockfish engine.
///
/// This service handles downloading, checking, and deleting the NNUE file.
/// It can be overridden in tests to avoid file system access.
class StockfishNnueService(final Ref _ref) {
  final ValueNotifier<double> _nnueDownloadProgress = ValueNotifier(0.0);
  bool _nnueOperationInProgress = false;

  /// Cache the result of the NNUE checksum verification.
  bool? _nnueSumCheckResult;

  ValueListenable<double> get nnueDownloadProgress => _nnueDownloadProgress;

  /// The NNUE file that ships with the app, null if it does not.
  ///
  /// Only an iOS app has its assets on disk, where the engine can read them. The file is covered by
  /// the signature of the app, so its checksum need not be verified.
  late final File? bundledNnueFile = _findBundledNnueFile();

  static File? _findBundledNnueFile() {
    if (!Platform.isIOS) return null;
    final file = File(
      '${File(Platform.resolvedExecutable).parent.path}/Frameworks/App.framework/flutter_assets/'
      'assets/nnue/${Stockfish.latestNNUE}',
    );
    return file.existsSync() ? file : null;
  }

  /// Get the NNUE file path.
  ///
  /// Throws an exception if the app support directory is not available.
  File get nnueFile {
    if (bundledNnueFile case final file?) return file;

    final appSupportDirectory = _ref.read(preloadedDataProvider).requireValue.appSupportDirectory;
    if (appSupportDirectory == null) {
      throw Exception('App support directory is null.');
    }

    return File('${appSupportDirectory.path}/${Stockfish.latestNNUE}');
  }

  /// Whether there is any NNUE file on disk, current or not, intact or not.
  ///
  /// Useful to offer to reclaim the space taken by files the engine cannot use: the network of a
  /// previous Stockfish version, or one that did not survive its download.
  Future<bool> hasNNUEFilesOnDisk() async {
    final appSupportDirectory = _ref.read(preloadedDataProvider).requireValue.appSupportDirectory;
    if (appSupportDirectory == null) {
      return false;
    }

    try {
      await for (final entity in appSupportDirectory.list(followLinks: false)) {
        if (entity is File && entity.path.endsWith('.nnue')) return true;
      }
    } catch (e, st) {
      _logger.warning('Error listing NNUE files:', e, st);
    }
    return false;
  }

  /// Check the presence and integrity of the NNUE file.
  ///
  /// A file that fails the checksum is deleted: it is useless to the engine, it takes up more
  /// than 60MB, and leaving it on disk makes the next download look like it has nothing to do.
  Future<bool> checkNNUEFile() async {
    if (bundledNnueFile != null) return true;

    final File file;
    try {
      file = nnueFile;
    } catch (e, st) {
      _logger.warning('Error getting the NNUE file:', e, st);
      return false;
    }

    try {
      if (await file.exists()) {
        final path = file.path;
        _nnueSumCheckResult ??= await Isolate.run(() => _checksumMatches(path, nnueHash));

        if (_nnueSumCheckResult == true) {
          return true;
        } else {
          _logger.warning('The NNUE file is corrupted, deleting it.');
          await deleteNNUEFiles();
        }
      }

      return false;
    } catch (e, st) {
      _logger.warning('Error checking the NNUE file:', e, st);
      return false;
    }
  }

  Future<bool> downloadNNUEFile({bool inBackground = true}) async {
    if (bundledNnueFile != null) return true;

    if (_nnueOperationInProgress) {
      _logger.warning('NNUE download already in progress, ignoring request');
      return false;
    }

    _nnueOperationInProgress = true;

    try {
      final File file;
      try {
        file = nnueFile;
      } catch (e, st) {
        _logger.warning('Error getting the NNUE file:', e, st);
        return false;
      }

      // The download only counts as a success if what landed on disk is what the engine needs:
      // a file that arrives truncated or garbled is deleted rather than kept and reported as
      // downloaded, which would leave the engine falling back to the light one with no way out.
      Future<bool> doDownload() async {
        // delete any existing nnue files before downloading
        await deleteNNUEFiles();

        final client = _ref.read(sessionlessClientProvider);
        final downloaded = await downloadFile(
          client,
          nnueUrl,
          file,
          expectedLength: nnueExpectedSize,
          onProgress: (received, length) {
            _nnueDownloadProgress.value = received / length;
          },
        );
        if (!downloaded) {
          await deleteNNUEFiles();
          return false;
        }
        // Deletes the file itself if it does not check out.
        return await checkNNUEFile();
      }

      final connectivityResult = await _ref.read(connectivityPluginProvider).checkConnectivity();
      final onWifi = connectivityResult.contains(ConnectivityResult.wifi);
      if (onWifi == false) {
        if (inBackground) {
          throw Exception('Cannot download in background on mobile data.');
        } else {
          final context = appNavigatorKey.currentContext;
          if (context == null || !context.mounted) return false;
          final isOk = await showAdaptiveDialog<bool>(
            context: context,
            barrierDismissible: true,
            builder: (context) {
              return PlatformAlertDialog(
                content: Text(context.l10n.mobileAreYouSureDownloadNnue(nnueDownloadSizeMB)),
                actions: [
                  PlatformDialogAction(
                    child: Text(context.l10n.mobileOkButton),
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                  ),
                  PlatformDialogAction(
                    child: Text(context.l10n.cancel),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                  ),
                ],
              );
            },
          );
          if (isOk == true) {
            return await doDownload();
          } else {
            return false;
          }
        }
      } else {
        return await doDownload();
      }
    } finally {
      _nnueOperationInProgress = false;
      _nnueDownloadProgress.value = 0.0;
    }
  }

  Future<void> deleteNNUEFiles() async {
    final appSupportDirectory = _ref.read(preloadedDataProvider).requireValue.appSupportDirectory;
    if (appSupportDirectory == null) {
      throw Exception('App support directory is null.');
    }

    _nnueSumCheckResult = null;

    await for (final entity in appSupportDirectory.list(followLinks: false)) {
      if (entity is File && entity.path.endsWith('.nnue')) {
        _logger.info('Deleting existing nnue ${entity.path}');
        try {
          await entity.delete();
        } catch (e, st) {
          _logger.warning('Could not delete ${entity.path}:', e, st);
        }
      }
    }
  }
}

bool _checksumMatches(String filePath, String expectedHash) {
  final bytes = File(filePath).readAsBytesSync();
  final hash = sha256.convert(bytes).toString().substring(0, 12);
  return hash == expectedHash;
}
