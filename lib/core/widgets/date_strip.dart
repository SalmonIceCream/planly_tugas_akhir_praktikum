import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';

/// Pemilih minggu (SEN–MIN). Hari terpilih = lingkaran hitam; hari yang punya
/// konten diberi titik oranye (1 titik per konten, maksimal 3).
/// [counts] berkunci tanggal tanpa jam (DateTime(y, m, d)).
class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.selected,
    required this.onSelected,
    this.counts = const {},
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;
  final Map<DateTime, int> counts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final day = DateTime(selected.year, selected.month, selected.day);
    final monday = day.subtract(Duration(days: day.weekday - 1));

    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(builder: (_) {
              final d = DateTime(monday.year, monday.month, monday.day + i);
              final isSel = d == day;
              final n = (counts[d] ?? 0).clamp(0, 3).toInt();
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(d),
                child: Column(
                  children: [
                    Text(DateFormat('E').format(d).toUpperCase(),
                        style: text.bodySmall?.copyWith(fontSize: 11, letterSpacing: 0.4)),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.ink : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text('${d.day}',
                          style: text.titleMedium?.copyWith(color: isSel ? AppColors.onInk : AppColors.ink)),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 5,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var k = 0; k < n; k++)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1.5),
                              decoration: const BoxDecoration(
                                  color: AppColors.primary, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
      ],
    );
  }
}