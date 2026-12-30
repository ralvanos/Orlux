import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/sleep_night.dart';
import '../theme.dart';

class SleepStatsCard extends StatelessWidget {
  const SleepStatsCard({
    super.key,
    required this.stats,
    required this.onBedtime,
    required this.onWake,
    this.onResetBedtime,
    this.onEditBedtime,
    this.onEditNight,
    this.onAddNight,
    this.bedtimeSet = false,
    this.bedtimeMs,
    this.goalHours = 7.5,
    this.use24Hour = true,
  });

  final SleepStats stats;
  final VoidCallback onBedtime;
  final VoidCallback onWake;
  final VoidCallback? onResetBedtime;
  final VoidCallback? onEditBedtime;
  final void Function(SleepNight night)? onEditNight;
  final VoidCallback? onAddNight;
  final bool bedtimeSet;
  final int? bedtimeMs;
  final double goalHours;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final average = stats.averageHours;
    final latest = stats.latest;
    final bars = stats.chronological;
    final rows = stats.last7.reversed.toList();
    final averaged = stats.last14.length;
    final gap = bars.length > 21 ? 1.0 : 3.0;
    final bedtime = (bedtimeMs ?? 0) > 0
        ? DateTime.fromMillisecondsSinceEpoch(bedtimeMs!)
        : null;
    final stale = bedtime != null && SleepMath.olderThanDay(bedtime);
    final elapsed = bedtime == null
        ? null
        : SleepMath.cappedMinutes(bedtime, DateTime.now());
    return Material(
      color: OrluxColors.card,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sleep trends',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              average == null
                  ? bedtimeSet
                      ? 'Bedtime is marked. I’m up logs this night from that time, never more than 24 hours, and turns off alarms still set for today.'
                      : 'Tap Going to bed when you lie down. If you forget, set the date and time then. Hours appear after I’m up or a logged night.'
                  : 'Average ${average.toStringAsFixed(1)} h  ·  goal ${goalHours.toStringAsFixed(1)} h  ·  last $averaged night${averaged == 1 ? '' : 's'}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
            if (latest != null) ...[
              const SizedBox(height: 4),
              Text(
                'Last night ${latest.hours.toStringAsFixed(1)} h'
                '${latest.rangesLabel(use24Hour: use24Hour).isEmpty ? '' : ' · ${latest.rangesLabel(use24Hour: use24Hour)}'}'
                '${latest.skipped ? ' · skipped alarm' : ''}',
                style: const TextStyle(color: OrluxColors.ice, fontSize: 13),
              ),
            ],
            if (bedtime != null) ...[
              const SizedBox(height: 4),
              Text(
                stale
                    ? 'Bedtime ${_stamp(bedtime, use24Hour)} is more than 24 hours ago. Change the date and time, or log the night. Tracking stays capped at 24 hours.'
                    : 'In bed since ${_stamp(bedtime, use24Hour)} · ${(elapsed! / 60).toStringAsFixed(1)} h so far',
                style: TextStyle(
                  color: stale ? OrluxColors.danger : OrluxColors.ice,
                  fontSize: 13,
                ),
              ),
            ],
            if (bars.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 72,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final night in bars) ...[
                      Expanded(
                        child: Container(
                          height: (night.hours / 10).clamp(0.08, 1.0) * 72,
                          decoration: BoxDecoration(
                            color: night.skipped
                                ? OrluxColors.aurora.withValues(alpha: 0.45)
                                : night.meetsGoal(goalHours)
                                    ? OrluxColors.mint
                                    : OrluxColors.ice.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      SizedBox(width: gap),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap a night from this week to edit the times.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              for (final night in rows)
                _SleepNightRow(
                  night: night,
                  use24Hour: use24Hour,
                  onTap: onEditNight == null
                      ? null
                      : () => onEditNight!(night),
                ),
            ],
            if (onAddNight != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onAddNight,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Log a night'),
                ),
              ),
            const SizedBox(height: 12),
            if (bedtimeSet) ...[
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: onWake,
                      child: const Text('I’m up'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onEditBedtime ?? onBedtime,
                      child: const Text('Change bedtime'),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onResetBedtime ?? onBedtime,
                  child: const Text('Reset bedtime'),
                ),
              ),
            ] else
              FilledButton.tonal(
                onPressed: onBedtime,
                child: const Text('Going to bed'),
              ),
          ],
        ),
      ),
    );
  }
}

class _SleepNightRow extends StatelessWidget {
  const _SleepNightRow({
    required this.night,
    required this.use24Hour,
    this.onTap,
  });

  final SleepNight night;
  final bool use24Hour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final range = night.rangesLabel(use24Hour: use24Hour);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      night.shortLabel,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (range.isNotEmpty)
                      Text(
                        range,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '${night.hours.toStringAsFixed(1)} h'
                '${night.skipped ? ' · skipped' : ''}',
                style: const TextStyle(
                  color: OrluxColors.onInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _stamp(DateTime dt, bool use24Hour) {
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
  return '${months[dt.month - 1]} ${dt.day} ${ClockMath.formatHm(dt, use24Hour: use24Hour)}';
}
