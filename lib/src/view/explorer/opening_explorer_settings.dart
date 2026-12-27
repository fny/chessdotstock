import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The padding of each group of settings, also used by [_DateRangeInputs].
const _kGroupPadding = EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0);

class const OpeningExplorerSettings() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(openingExplorerPreferencesProvider);
    final notifier = ref.read(openingExplorerPreferencesProvider.notifier);

    return BottomSheetScrollableContainer(
      // With the groups' own padding, 16 around the content and between the groups.
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      children: [
        Padding(
          padding: _kGroupPadding,
          child: Text(context.l10n.appMasterGames, style: TextTheme.of(context).titleMedium),
        ),
        _DateRangeInputs(
          earliest: MasterDb.earliestDate,
          since: prefs.masterDb.since,
          until: prefs.masterDb.until,
          onChanged: (since, until) => notifier.setMasterDbDates(since: since, until: until),
        ),
      ],
    );
  }
}

/// Since and until inputs bounding the date range of the explorer games.
class const _DateRangeInputs({
  required final DateTime? since,
  required final DateTime? until,
  required final DateTime earliest,
  required final void Function(DateTime? since, DateTime? until) onChanged,
}) extends StatelessWidget {
  Future<void> _pickSince(BuildContext context) async {
    final date = await _pickDate(
      context,
      title: context.l10n.since,
      selected: since,
      first: earliest,
      last: until,
    );
    if (date != null) onChanged(date, until);
  }

  Future<void> _pickUntil(BuildContext context) async {
    final date = await _pickDate(
      context,
      title: context.l10n.until,
      selected: until,
      first: since ?? earliest,
    );
    if (date != null) onChanged(since, date);
  }

  Future<DateTime?> _pickDate(
    BuildContext context, {
    required String title,
    required DateTime? selected,
    required DateTime first,
    DateTime? last,
  }) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(first.year);
    final lastDayOfLast = last != null ? DateTime(last.year, 13, 0) : today;
    final lastDate = lastDayOfLast.isAfter(today) ? today : lastDayOfLast;
    final initial = selected ?? lastDate;
    final initialYear = DateTime(initial.year);
    final initialDate = initialYear.isBefore(firstDate)
        ? firstDate
        : initialYear.isAfter(lastDate)
        ? lastDate
        : initialYear;

    final DateTime? picked;
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      picked = await _showCupertinoPicker(
        context,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
      );
    } else {
      picked = await showDialog<DateTime>(
        context: context,
        builder: (_) => _YearPickerDialog(
          title: title,
          selected: selected != null ? initialDate : null,
          firstDate: firstDate,
          lastDate: lastDate,
        ),
      );
    }
    if (picked == null) return null;
    return DateTime.utc(picked.year);
  }

  Future<DateTime?> _showCupertinoPicker(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    var selected = initialDate;
    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) => Container(
        height: 260,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.cancel),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(selected),
                    child: Text(MaterialLocalizations.of(context).okButtonLabel),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 32.0,
                  scrollController: FixedExtentScrollController(
                    initialItem: initialDate.year - firstDate.year,
                  ),
                  onSelectedItemChanged: (index) => selected = DateTime(firstDate.year + index),
                  children: [
                    for (var year = firstDate.year; year <= lastDate.year; year++)
                      Center(child: Text('$year')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _kGroupPadding,
      child: Row(
        children: [
          Expanded(
            child: _DateField(
              label: context.l10n.since,
              value: since != null ? '${since!.year}' : null,
              onTap: () => _pickSince(context),
              onClear: () => onChanged(null, until),
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: _DateField(
              label: context.l10n.until,
              value: until != null ? '${until!.year}' : null,
              onTap: () => _pickUntil(context),
              onClear: () => onChanged(since, null),
            ),
          ),
        ],
      ),
    );
  }
}

/// A tappable field showing a date [value], with a button to clear it.
class const _DateField({
  required final String label,
  required final String? value,
  required final VoidCallback onTap,
  required final VoidCallback onClear,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: value != null
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  onPressed: onClear,
                )
              : null,
        ),
        child: Text(value ?? ''),
      ),
    );
  }
}

const _kPickerColumns = 3;
const _kPickerRowHeight = 52.0;

/// A Material dialog picking a year.
class const _YearPickerDialog({
  required final String title,
  required final DateTime? selected,
  required final DateTime firstDate,
  required final DateTime lastDate,
}) extends StatefulWidget {
  @override
  State<_YearPickerDialog> createState() => _YearPickerDialogState();
}

class _YearPickerDialogState() extends State<_YearPickerDialog> {
  // Scrolls the years so that the selected one, or else the last one, is visible.
  late final _scrollController = ScrollController(
    initialScrollOffset:
        max(
          0,
          ((widget.selected ?? widget.lastDate).year - widget.firstDate.year) ~/ _kPickerColumns -
              2,
        ) *
        _kPickerRowHeight,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    const gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _kPickerColumns,
      mainAxisExtent: _kPickerRowHeight,
    );

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 300,
        height: 300,
        child: GridView.builder(
          controller: _scrollController,
          gridDelegate: gridDelegate,
          itemCount: widget.lastDate.year - widget.firstDate.year + 1,
          itemBuilder: (context, index) {
            final year = widget.firstDate.year + index;
            return _PickerCell(
              label: '$year',
              isSelected: year == widget.selected?.year,
              onPressed: () => Navigator.of(context).pop(DateTime(year)),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.cancelButtonLabel),
        ),
      ],
    );
  }
}

/// A year of [_YearPickerDialog], filled when [isSelected].
class const _PickerCell({
  required final String label,
  required final bool isSelected,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: isSelected
          ? FilledButton(onPressed: onPressed, child: Text(label))
          : TextButton(onPressed: onPressed, child: Text(label)),
    );
  }
}
