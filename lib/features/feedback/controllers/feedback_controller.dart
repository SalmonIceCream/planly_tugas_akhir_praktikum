import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/feedback_repository.dart';

/// State = proses kirim (loading / error / selesai). Error dilempar ke view.
class FeedbackController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit({
    required int rating,
    required String impression,
    required String suggestion,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref
        .read(feedbackRepositoryProvider)
        .submit(rating: rating, impression: impression, suggestion: suggestion));
  }
}

final feedbackControllerProvider =
AsyncNotifierProvider.autoDispose<FeedbackController, void>(
    FeedbackController.new);