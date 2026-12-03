import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengirim saran & kesan ke tabel `feedback` (user_id diisi database).
class FeedbackRepository {
  FeedbackRepository(this._db);
  final SupabaseClient _db;

  Future<void> submit({
    required int rating,
    required String impression,
    required String suggestion,
  }) async {
    await _db.from('feedback').insert({
      'rating': rating,
      'impression': impression,
      'suggestion': suggestion,
    });
  }
}

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
      (ref) => FeedbackRepository(Supabase.instance.client),
);