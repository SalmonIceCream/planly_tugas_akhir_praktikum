import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ledger_block.dart';
import '../../../l10n/l10n.dart';

/// Membaca dan menambah blok ledger (tabel `blockchain_logs`, append-only).
class LedgerRepository {
  LedgerRepository(this._db);
  final SupabaseClient _db;

  Future<List<LedgerBlock>> fetch(String campaignId) async {
    final rows = await _db
        .from('blockchain_logs')
        .select()
        .eq('campaign_id', campaignId)
        .order('block_index', ascending: true);
    return rows.map<LedgerBlock>(LedgerBlock.fromMap).toList();
  }

  /// Menyambung satu blok baru ke ujung rantai.
  /// Jika dua perangkat menulis bersamaan, constraint unik (campaign, index)
  /// menolak salah satunya; kita ambil ujung rantai terbaru lalu coba sekali lagi.
  Future<void> append(
      String campaignId, {
        required String action,
        required String? contentId,
        required String contentTitle,
      }) async {
    final user = _db.auth.currentUser;
    if (user == null) return;
    final name = (user.userMetadata?['full_name'] as String?) ??
        user.email ??
        l10n.userFallback;

    for (var attempt = 0; attempt < 2; attempt++) {
      final last = await _db
          .from('blockchain_logs')
          .select()
          .eq('campaign_id', campaignId)
          .order('block_index', ascending: false)
          .limit(1);
      final prev = last.isEmpty ? null : LedgerBlock.fromMap(last.first);

      final block = LedgerBlock.next(
        prev,
        userId: user.id,
        userName: name,
        action: action,
        contentId: contentId,
        contentTitle: contentTitle,
      );
      try {
        await _db.from('blockchain_logs').insert(block.toMap(campaignId));
        return;
      } on PostgrestException catch (e) {
        if (e.code != '23505' || attempt == 1) rethrow; // 23505 = unique_violation
      }
    }
  }
}

final ledgerRepositoryProvider = Provider<LedgerRepository>(
      (ref) => LedgerRepository(Supabase.instance.client),
);