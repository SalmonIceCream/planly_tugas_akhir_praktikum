import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../blockchain/controllers/ledger_controller.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../campaigns/models/campaign.dart';
import '../../../shared/models/enums.dart';
import '../data/content_repository.dart';
import '../models/content_item.dart';

/// Daftar konten per campaign (key = campaignId).
final contentListProvider =
FutureProvider.family<List<ContentItem>, String>((ref, campaignId) {
  return ref.read(contentRepositoryProvider).fetchByCampaign(campaignId);
});

/// Semua konten milik user lintas campaign (dipakai Calendar & Home).
final allContentProvider = FutureProvider<List<ContentItem>>((ref) {
  return ref.read(contentRepositoryProvider).fetchAll();
});

/// id campaign -> judul campaign (label di Calendar & Home).
final campaignTitlesProvider = Provider<Map<String, String>>((ref) {
  final list =
      ref.watch(campaignControllerProvider).valueOrNull ?? const <Campaign>[];
  return {for (final c in list) c.id: c.title};
});

/// Aksi tulis. Setelah berhasil, daftar konten (per campaign & gabungan)
/// dimuat ulang sehingga timeline, kalender, dan Home otomatis ikut berubah.
/// Error dilempar ke view (snackbar).
class ContentActions {
  ContentActions(this._ref);
  final Ref _ref;

  ContentRepository get _repo => _ref.read(contentRepositoryProvider);

  void _refresh(String campaignId) {
    _ref.invalidate(contentListProvider(campaignId));
    _ref.invalidate(allContentProvider);
  }

  /// Catat ke ledger (best effort; tidak menggagalkan aksi utama).
  Future<void> _log(ContentItem c, String action, {String? id}) => logLedger(
    _ref,
    c.campaignId,
    action: action,
    contentId: id ?? (c.id.isEmpty ? null : c.id),
    contentTitle: c.title,
  );

  /// Status tertentu dianggap tonggak persetujuan di ledger.
  static String? _statusAction(ContentStatus s) => switch (s) {
    ContentStatus.review => 'Content Submitted',
    ContentStatus.ready => 'Content Approved',
    ContentStatus.published => 'Content Published',
    _ => null,
  };

  Future<void> create(ContentItem c) async {
    final id = await _repo.create(c);
    _refresh(c.campaignId);
    await _log(c, 'Content Created', id: id);
  }

  Future<void> update(ContentItem c) async {
    // Status lama diambil dari cache sebelum disimpan, untuk mendeteksi
    // perubahan status lewat form.
    final old = _ref
        .read(contentListProvider(c.campaignId))
        .valueOrNull
        ?.where((i) => i.id == c.id)
        .firstOrNull;
    await _repo.update(c);
    _refresh(c.campaignId);
    await _log(c, 'Content Edited');
    if (old != null && old.status != c.status) {
      final a = _statusAction(c.status);
      if (a != null) await _log(c, a);
    }
  }

  /// Pindah tanggal. Pengingat (notifikasi) ikut diperbarui di Phase 3 dan
  /// riwayat perubahan dicatat ke ledger di Phase 6.
  Future<void> reschedule(ContentItem c, DateTime newDate) async {
    await _repo.reschedule(c.id, newDate);
    _refresh(c.campaignId);
    await _log(c, 'Content Rescheduled');
  }

  /// Unggah foto aset dan kembalikan URL-nya (untuk diisi ke `assetUrl`).
  Future<String> uploadAsset(File file) => _repo.uploadAsset(file);

  Future<void> setStatus(ContentItem c, ContentStatus status) async {
    await _repo.setStatus(c.id, status.value);
    _refresh(c.campaignId);
    final a = _statusAction(status);
    if (a != null) await _log(c, a);
  }

  Future<void> delete(ContentItem c) async {
    await _repo.delete(c.id);
    _refresh(c.campaignId);
    await _log(c, 'Content Deleted');
  }
}

final contentActionsProvider =
Provider<ContentActions>((ref) => ContentActions(ref));