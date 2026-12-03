import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/timezone_utils.dart';
import '../../../l10n/l10n.dart';

/// Jadwal konten dalam WIB, WITA, WIT, dan London.
/// Jam konten disimpan tanpa zona waktu; dianggap WIB.
class TimezoneCard extends StatelessWidget {
  const TimezoneCard({super.key, required this.date, required this.time});

  final DateTime date;
  final TimeOfDay time;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final results =
    convertSchedule(date: date, time: time, from: appZones.first);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.timezones, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(context.l10n.scheduleReadAsWib, style: text.bodyMedium),
            const SizedBox(height: 12),
            for (final r in results)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.zone.label == 'London'
                            ? 'London (${r.abbreviation})'
                            : r.zone.label,
                        style: text.bodyMedium,
                      ),
                    ),
                    if (r.dayOffset != 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          '${r.dayOffset > 0 ? '+' : '-'}${context.l10n.nDays(r.dayOffset.abs())}',
                          style: text.bodyMedium?.copyWith(fontSize: 12),
                        ),
                      ),
                    Text(
                      r.clock,
                      style: text.titleMedium?.copyWith(
                        color: r.zone == appZones.first ? AppColors.primary : null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}