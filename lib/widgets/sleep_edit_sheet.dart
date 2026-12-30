import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/sleep_night.dart';
import '../theme.dart';
import 'edit_sheet_scaffold.dart';

class SleepNightEdit {
  const SleepNightEdit.saved(this.night)
      : deleted = false,
        dateKey = null;

  const SleepNightEdit.deleted(this.dateKey)
      : night = null,
        deleted = true;

  final SleepNight? night;
  final String? dateKey;
  final bool deleted;
}

class SleepEditSheet extends StatefulWidget {
  const SleepEditSheet({
    super.key,
    required this.use24Hour,
    required this.takenDateKeys,
    this.existing,
  });

  final SleepNight? existing;
  final bool use24Hour;
  final Set<String> takenDateKeys;

  @override
  State<SleepEditSheet> createState() => _SleepEditSheetState();
}

class _StretchDraft {
  _StretchDraft({required this.start, required this.end});

  DateTime start;
  DateTime end;
}

class _SleepEditSheetState extends State<SleepEditSheet> {
  late DateTime _wakeDay;
  late bool _skipped;
  late final List<_StretchDraft> _stretches;
  String? _alarmId;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _skipped = existing?.skipped ?? false;
    _alarmId = existing?.alarmId;
    final today = DateTime.now();
    _wakeDay = existing == null
        ? DateTime(today.year, today.month, today.day)
        : (SleepNight.dateOf(existing.dateKey) ??
            DateTime(today.year, today.month, today.day));
    final spans = existing?.resolvedSpans ?? const <SleepSpan>[];
    if (spans.isEmpty) {
      final evening = _wakeDay.subtract(const Duration(days: 1));
      _stretches = [
        _StretchDraft(
          start: DateTime(evening.year, evening.month, evening.day, 23),
          end: DateTime(_wakeDay.year, _wakeDay.month, _wakeDay.day, 7),
        ),
      ];
    } else {
      _stretches = [
        for (final span in spans)
          _StretchDraft(
            start: DateTime.fromMillisecondsSinceEpoch(span.startMs),
            end: DateTime.fromMillisecondsSinceEpoch(span.endMs),
          ),
      ];
      _wakeDay = DateTime(
        _stretches.last.end.year,
        _stretches.last.end.month,
        _stretches.last.end.day,
      );
    }
  }

  List<SleepSpan?> get _aligned {
    return [
      for (final stretch in _stretches)
        stretch.end.isAfter(stretch.start)
            ? SleepSpan(
                startMs: stretch.start.millisecondsSinceEpoch,
                endMs: stretch.end.millisecondsSinceEpoch,
              )
            : null,
    ];
  }

  SleepNight? get _preview {
    final placed = [for (final span in _aligned) if (span != null) span];
    if (placed.isEmpty || placed.length != _stretches.length) return null;
    final merged = SleepSpan.merge(placed);
    var minutes = 0;
    for (final span in merged) {
      minutes += span.minutes;
    }
    if (minutes < 1 || minutes > SleepMath.maxMinutes) return null;
    final wake = DateTime.fromMillisecondsSinceEpoch(merged.last.endMs);
    return SleepNight.fromSpans(
      dateKey: ClockMath.dateKey(wake),
      spans: placed,
      alarmId: _alarmId,
      skipped: _skipped,
    );
  }

  Future<DateTime?> _pickDateTime(DateTime current) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now)
          ? today
          : DateTime(current.year, current.month, current.day),
      firstDate: DateTime(today.year - 2),
      lastDate: today,
    );
    if (pickedDate == null || !mounted) return null;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: widget.use24Hour,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (pickedTime == null) return null;
    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  Future<void> _pickStretch(_StretchDraft stretch, {required bool start}) async {
    final picked = await _pickDateTime(start ? stretch.start : stretch.end);
    if (picked == null) return;
    setState(() {
      if (start) {
        stretch.start = picked;
      } else {
        stretch.end = picked;
        _wakeDay = DateTime(picked.year, picked.month, picked.day);
      }
    });
  }

  Future<void> _pickWakeDay() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _wakeDay.isAfter(today) ? today : _wakeDay,
      firstDate: DateTime(today.year - 2),
      lastDate: today,
    );
    if (picked == null) return;
    final next = DateTime(picked.year, picked.month, picked.day);
    final delta = next.difference(_wakeDay);
    setState(() {
      _wakeDay = next;
      for (final stretch in _stretches) {
        stretch.start = stretch.start.add(delta);
        stretch.end = stretch.end.add(delta);
      }
    });
  }

  void _addStretch() {
    final last = _stretches.last.end;
    setState(() {
      _stretches.add(
        _StretchDraft(
          start: last.add(const Duration(hours: 2)),
          end: last.add(const Duration(hours: 4)),
        ),
      );
    });
  }

  void _save() {
    final preview = _preview;
    if (preview == null) {
      final placed = [for (final span in _aligned) if (span != null) span];
      if (placed.length != _stretches.length) {
        _toast('Each stretch needs an end after the start.');
        return;
      }
      _toast('Sleep has to be between 1 minute and 24 hours.');
      return;
    }
    Navigator.pop(context, SleepNightEdit.saved(preview));
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: OrluxColors.card,
        title: const Text('Remove this night?'),
        content: const Text('This removes the logged hours for this morning.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    Navigator.pop(context, SleepNightEdit.deleted(existing.dateKey));
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _stamp(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${ClockMath.formatHm(dt, use24Hour: widget.use24Hour)}';
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final preview = _preview;
    final mergedCount = preview?.resolvedSpans.length ?? 0;
    final replacing = existing == null &&
        preview != null &&
        widget.takenDateKeys.contains(preview.dateKey);
    return EditSheetScaffold(
      onSave: _save,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            existing == null ? 'Log a night' : 'Edit ${existing.shortLabel}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Set the date and time you fell asleep and woke. Hours never exceed 24. If you were up in the middle of the night, add another stretch.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Morning you woke'),
            subtitle: Text(_prettyDay(_wakeDay)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickWakeDay,
          ),
          for (var i = 0; i < _stretches.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    _stretches.length == 1 ? 'Asleep' : 'Stretch ${i + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (_stretches.length > 1)
                  IconButton(
                    tooltip: 'Remove stretch',
                    onPressed: () => setState(() => _stretches.removeAt(i)),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _StampButton(
                    label: 'Fell asleep',
                    value: _stamp(_stretches[i].start),
                    onTap: () => _pickStretch(_stretches[i], start: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StampButton(
                    label: 'Woke',
                    value: _stamp(_stretches[i].end),
                    onTap: () => _pickStretch(_stretches[i], start: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addStretch,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Awake, then back to bed'),
            ),
          ),
          Text(
            preview == null
                ? 'Set a start and end for each stretch.'
                : '${preview.hours.toStringAsFixed(1)} h asleep'
                    '${mergedCount < _stretches.length ? ' · overlapping stretches are combined' : ''}'
                    '${replacing ? ' · this morning is already logged and will be updated' : ''}',
            style: const TextStyle(
              color: OrluxColors.ice,
              fontWeight: FontWeight.w700,
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _skipped,
            activeThumbColor: OrluxColors.aurora,
            title: const Text('Skipped alarm'),
            subtitle: const Text(
              'On when you woke before the alarm and turned it off.',
            ),
            onChanged: (value) => setState(() => _skipped = value),
          ),
          if (existing != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _confirmDelete,
                child: const Text('Remove this night'),
              ),
            ),
        ],
      ),
    );
  }

  String _prettyDay(DateTime day) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[day.month - 1]} ${day.day}, ${day.year}';
  }
}

class _StampButton extends StatelessWidget {
  const _StampButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: OrluxColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
