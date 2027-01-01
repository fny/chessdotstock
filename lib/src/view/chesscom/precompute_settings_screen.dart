import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/chesscom/precompute_preferences.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/styles/night_shift.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

/// How much computing goes into the analysis of a game.
class const PrecomputeSettingsScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() => buildScreenRoute(screen: const PrecomputeSettingsScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(precomputePreferencesProvider);
    final notifier = ref.read(precomputePreferencesProvider.notifier);
    final cores = ref.watch(
      engineEvaluationPreferencesProvider.select((prefs) => prefs.numEngineCores),
    );

    return Theme(
      data: NightShift.themeOf(context),
      child: Builder(
        builder: (context) => PlatformScaffold(
          appBar: PlatformAppBar(title: Text(context.l10n.appGameAnalysis)),
          body: ListView(
            children: [
              ListSection(
                header: SettingsSectionTitle(context.l10n.strength),
                children: [
                  // Not a [ChoicePicker], which is a card of its own, with its own margin.
                  for (final strength in PrecomputeStrength.values)
                    ListTile(
                      selected: strength == prefs.strength,
                      title: Text(strength.label(context.l10n)),
                      subtitle: Text(
                        [
                          strength.description(context.l10n),
                          if (strength != PrecomputeStrength.custom)
                            context.l10n.appNodesX(nodeCountLabel(strength.nodes)),
                        ].join(' • '),
                      ),
                      trailing: strength == prefs.strength ? const Icon(Icons.check) : null,
                      onTap: () => notifier.setStrength(strength),
                    ),
                ],
              ),
              if (prefs.strength == PrecomputeStrength.custom)
                ListSection(
                  header: SettingsSectionTitle(context.l10n.appCustomLimit),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                      child: SegmentedButton<PrecomputeLimitKind>(
                        showSelectedIcon: false,
                        expandedInsets: EdgeInsets.zero,
                        segments: [
                          for (final kind in PrecomputeLimitKind.values)
                            ButtonSegment(value: kind, label: Text(kind.label(context.l10n))),
                        ],
                        selected: {prefs.limitKind},
                        onSelectionChanged: (kinds) => notifier.setLimitKind(kinds.first),
                      ),
                    ),
                    KeyedSubtree(
                      // The slider keeps its own value: one for each kind of limit.
                      key: ValueKey(prefs.limitKind),
                      child: switch (prefs.limitKind) {
                        PrecomputeLimitKind.nodes => SliderSettingsTile(
                          title: Text(context.l10n.appNodesPerPosition),
                          value: prefs.nodes.toDouble(),
                          values: kPrecomputeNodesChoices.map((nodes) => nodes.toDouble()).toList(),
                          labelBuilder: (nodes) => nodeCountLabel(nodes.toInt()),
                          onChangeEnd: (nodes) => notifier.setNodes(nodes.toInt()),
                        ),
                        PrecomputeLimitKind.depth => SliderSettingsTile(
                          title: Text(context.l10n.appDepth),
                          labelBuilder: (depth) => '${depth.toInt()}',
                          value: prefs.depth.toDouble(),
                          values: kPrecomputeDepthChoices.map((depth) => depth.toDouble()).toList(),
                          onChangeEnd: (depth) => notifier.setDepth(depth.toInt()),
                        ),
                        PrecomputeLimitKind.time => SliderSettingsTile(
                          title: Text(context.l10n.appTimePerPosition),
                          value: prefs.milliseconds.toDouble(),
                          values: kPrecomputeTimeChoices.map((time) => time.toDouble()).toList(),
                          labelBuilder: secondsLabel,
                          onChangeEnd: (time) => notifier.setMilliseconds(time.toInt()),
                        ),
                      },
                    ),
                  ],
                ),
              ListSection(
                header: SettingsSectionTitle(context.l10n.appComputing),
                children: [
                  if (maxEngineCores > 1)
                    SliderSettingsTile(
                      title: Text(context.l10n.appProcessorCores),
                      labelBuilder: (cores) => '${cores.toInt()}',
                      explanation:
                          '${context.l10n.appProcessorCoresShared} ${context.l10n.appProcessorCoresInfo}',
                      value: cores.toDouble(),
                      values: List.generate(maxEngineCores, (index) => index + 1.0),
                      onChangeEnd: (cores) => ref
                          .read(engineEvaluationPreferencesProvider.notifier)
                          .setEngineCores(cores.toInt()),
                    ),
                  if (lichessCloudEnabled)
                    SwitchSettingTile(
                      title: Text(context.l10n.appUseLichessCloud),
                      subtitle: Text(context.l10n.appUseLichessCloudInfo, maxLines: 8),
                      value: prefs.useCloud,
                      onChanged: (_) => notifier.toggleCloud(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
