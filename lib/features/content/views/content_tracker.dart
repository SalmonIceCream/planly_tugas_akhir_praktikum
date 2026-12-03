import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/models/enums.dart';
import '../controllers/content_controller.dart';
import '../models/content_item.dart';

/// Tracker status: Idea -> Briefed -> In Production -> Review -> Ready -> Published.
/// Tap sebuah tahap untuk melompat, atau pakai tombol "Lanjut" / "Mundur".
class ContentTracker extends ConsumerStatefulWidget {
  const ContentTracker({super.key, required this.item});

  final ContentItem item;

  @override
  ConsumerState<ContentTracker> createState() => _ContentTrackerState();
}

class _ContentTrackerState extends ConsumerState<ContentTracker> {
  static const _pending = Color(0xFFD9D3C7);
  static const _steps = ContentStatus.values;
  bool _busy = false;

  Future<void> _select(ContentStatus status) async {
    if (_busy || status == widget.item.status) return;
    setState(() => _busy = true);
    try {
      await ref.read(contentActionsProvider).setStatus(widget.item, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Status: ${status.label}')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.statusChangeFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final current = _steps.indexOf(widget.item.status);
    final done = current == _steps.length - 1;
    final percent = (current + 1) / _steps.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.l10n.contentProgress, style: text.titleLarge)),
                Text('${(percent * 100).round()}%',
                    style: text.titleLarge?.copyWith(
                        color: done ? AppColors.success : AppColors.primary)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: percent),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  backgroundColor: _pending.withValues(alpha: 0.5),
                  color: done ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _steps.length; i++)
                  Expanded(child: _node(i, current, text)),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              done
                  ? context.l10n.contentPublished
                  : context.l10n.nextStatus(_steps[current + 1].label),
              style: text.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (current > 0)
                  IconButton.outlined(
                    tooltip: context.l10n.backToStatus(_steps[current - 1].label),
                    onPressed: _busy ? null : () => _select(_steps[current - 1]),
                    icon: const Icon(Icons.undo_rounded),
                  ),
                if (current > 0 && !done) const SizedBox(width: 10),
                if (!done)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                      _busy ? null : () => _select(_steps[current + 1]),
                      icon: _busy
                          ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(context.l10n.advanceToStatus(_steps[current + 1].label)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _node(int i, int current, TextTheme text) {
    final isDone = i < current;
    final isNow = i == current;
    final color = isDone
        ? AppColors.success
        : isNow
        ? AppColors.primary
        : _pending;
    return InkWell(
      onTap: () => _select(_steps[i]),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isNow ? 34 : 28,
              height: isNow ? 34 : 28,
              decoration: BoxDecoration(
                color: isDone || isNow ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                boxShadow: isNow
                    ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12)]
                    : null,
              ),
              child: Icon(
                isDone ? Icons.check_rounded : Icons.circle,
                size: isDone ? 16 : 8,
                color: isDone || isNow ? Colors.white : Colors.transparent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _steps[i].label.replaceFirst('In ', 'In\n'),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.2,
                fontWeight: isNow ? FontWeight.w800 : FontWeight.w500,
                color: isNow ? AppColors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}