import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/enums.dart';
import '../data/campaign_repository.dart';
import '../models/campaign.dart';

/// State = daftar campaign milik user. Setiap perubahan memuat ulang dari database.
class CampaignController extends AsyncNotifier<List<Campaign>> {
  CampaignRepository get _repo => ref.read(campaignRepositoryProvider);

  @override
  Future<List<Campaign>> build() => _repo.fetchAll();

  Future<void> refresh() async {
    state = await AsyncValue.guard(_repo.fetchAll);
  }

  // Error dilempar ke pemanggil (view) supaya bisa menampilkan snackbar.
  Future<void> create(Campaign c) async {
    await _repo.create(c);
    await refresh();
  }

  Future<void> updateCampaign(Campaign c) async {
    await _repo.update(c);
    await refresh();
  }

  Future<void> archive(String id) async {
    await _repo.setStatus(id, CampaignStatus.archived);
    await refresh();
  }

  /// Keluarkan dari arsip. Status sebelum diarsipkan tidak disimpan di database,
  /// jadi campaign kembali ke `planning` (status awal campaign baru).
  Future<void> unarchive(String id) async {
    await _repo.setStatus(id, CampaignStatus.planning);
    await refresh();
  }
}

final campaignControllerProvider =
    AsyncNotifierProvider<CampaignController, List<Campaign>>(
        CampaignController.new);

/// Ambil satu campaign dari daftar yang sudah dimuat.
final campaignByIdProvider = Provider.family<Campaign?, String>((ref, id) {
  final list = ref
      .watch(campaignControllerProvider)
      .maybeWhen<List<Campaign>?>(data: (d) => d, orElse: () => null);
  if (list == null) return null;
  for (final c in list) {
    if (c.id == id) return c;
  }
  return null;
});


/// Campaign yang sudah diarsipkan (dipakai halaman Arsip & badge jumlahnya).
final archivedCampaignsProvider = Provider<List<Campaign>>((ref) {
  final list =
      ref.watch(campaignControllerProvider).valueOrNull ?? const <Campaign>[];
  return list.where((c) => c.status == CampaignStatus.archived).toList();
});
