import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Satu baris timeline vertikal: titik + garis penghubung di kiri, konten di kanan.
/// Susun beberapa TimelineTile dalam Column; tandai yang pertama dan terakhir.
class TimelineTile extends StatelessWidget {
  const TimelineTile({
    super.key,
    required this.child,
    this.isFirst = false,
    this.isLast = false,
    this.color = AppColors.primary,
  });

  final Widget child;
  final bool isFirst;
  final bool isLast;
  final Color color;


  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 6,
                  color: isFirst ? Colors.transparent : AppColors.line,
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : AppColors.line,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}// Timeline Indicator Widget Placeholder
