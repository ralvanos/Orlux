import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import 'edit_sheet_scaffold.dart';

class BedtimeEditSheet extends StatefulWidget {
  const BedtimeEditSheet({
    super.key,
    required this.use24Hour,
    this.initial,
  });

  final bool use24Hour;
  final DateTime? initial;

  @override
  State<BedtimeEditSheet> createState() => _BedtimeEditSheetState();
}

class _BedtimeEditSheetState extends State<BedtimeEditSheet> {
  late DateTime _when;

  @override
  void initState() {
    super.initState();
    _when = widget.initial ?? DateTime.now();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final earliest = today.subtract(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _when.isAfter(now)
          ? today
          : DateTime(_when.year, _when.month, _when.day),
      firstDate: earliest,
      lastDate: today,
    );
    if (picked == null) return;
    setState(() {
      _when = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _when.hour,
        _when.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _when.hour, minute: _when.minute),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: widget.use24Hour,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return;
    setState(() {
      _when = DateTime(
        _when.year,
        _when.month,
        _when.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _save() {
    final now = DateTime.now();
    if (_when.isAfter(now.add(const Duration(minutes: 1)))) {
      _toast('Bedtime cannot be in the future.');
      return;
    }
    if (now.difference(_when) > const Duration(hours: 24)) {
      _toast('Bedtime can be at most 24 hours ago. Log a night for older sleep.');
      return;
    }
    Navigator.pop(context, _when);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _pretty(DateTime dt) {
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
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return EditSheetScaffold(
      onSave: _save,
      saveLabel: 'Save bedtime',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.initial == null ? 'Going to bed' : 'Change bedtime',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Sleep is counted from this date and time, and never more than 24 hours.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date'),
            subtitle: Text(_pretty(_when)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Time'),
            subtitle: Text(
              ClockMath.formatHm(_when, use24Hour: widget.use24Hour),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickTime,
          ),
        ],
      ),
    );
  }
}
