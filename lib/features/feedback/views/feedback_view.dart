import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/feedback_controller.dart';
import '../../../l10n/l10n.dart';

/// Form saran & kesan untuk mata kuliah / aplikasi.
class FeedbackView extends ConsumerStatefulWidget {
  const FeedbackView({super.key});

  @override
  ConsumerState<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends ConsumerState<FeedbackView> {
  final _impression = TextEditingController();
  final _suggestion = TextEditingController();
  int _rating = 0;
  bool _ratingError = false;

  @override
  void dispose() {
    _impression.dispose();
    _suggestion.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final empty =
        _impression.text.trim().isEmpty && _suggestion.text.trim().isEmpty;
    setState(() => _ratingError = _rating == 0);
    if (_rating == 0) return;
    if (empty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.feedbackEmpty)));
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    await ref.read(feedbackControllerProvider.notifier).submit(
      rating: _rating,
      impression: _impression.text.trim(),
      suggestion: _suggestion.text.trim(),
    );
    if (!mounted) return;

    if (ref.read(feedbackControllerProvider).hasError) {
      messenger.showSnackBar(SnackBar(
          content: Text(context.l10n.sendFailed)));
    } else {
      messenger
          .showSnackBar(SnackBar(content: Text(context.l10n.feedbackThanks)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sending = ref.watch(feedbackControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(context.l10n.feedbackTitle, style: text.displaySmall),
            const SizedBox(height: 4),
            Text(context.l10n.feedbackSubtitle,
                style: text.bodyMedium),
            const SizedBox(height: 24),
            Text(context.l10n.rating, style: text.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: context.l10n.nStars(i),
                    onPressed: () => setState(() {
                      _rating = i;
                      _ratingError = false;
                    }),
                    icon: Icon(
                      i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 36,
                      color: i <= _rating ? AppColors.warning : AppColors.inkSoft,
                    ),
                  ),
              ],
            ),
            if (_ratingError)
              Text(context.l10n.pickRatingFirst,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12)),
            const SizedBox(height: 20),
            TextField(
              controller: _impression,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: context.l10n.impressions),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _suggestion,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: context.l10n.suggestions),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: sending ? null : _send,
              child: sending
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
                  : Text(context.l10n.send),
            ),
          ],
        ),
      ),
    );
  }
}