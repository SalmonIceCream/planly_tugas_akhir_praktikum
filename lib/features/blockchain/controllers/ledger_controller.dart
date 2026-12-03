import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ledger_repository.dart';
import '../models/ledger_block.dart';

/// Rantai blok satu campaign (key = campaignId).
final ledgerProvider =
FutureProvider.autoDispose.family<List<LedgerBlock>, String>((ref, campaignId) {
  return ref.read(ledgerRepositoryProvider).fetch(campaignId);
});

/// Mencatat aksi ke ledger. Sengaja "best effort": kegagalan mencatat tidak
/// boleh menggagalkan edit konten yang sudah berhasil disimpan.
/// ponytail: tidak ada antrean offline; aksi yang gagal tercatat hilang dari
/// ledger. Tambahkan antrean lokal jika ledger harus lengkap saat offline.
Future<void> logLedger(
    Ref ref,
    String campaignId, {
      required String action,
      required String? contentId,
      required String contentTitle,
    }) async {
  try {
    await ref.read(ledgerRepositoryProvider).append(
      campaignId,
      action: action,
      contentId: contentId,
      contentTitle: contentTitle,
    );
    ref.invalidate(ledgerProvider(campaignId));
  } catch (_) {}
}