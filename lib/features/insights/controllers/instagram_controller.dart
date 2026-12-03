import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/instagram_repository.dart';
import '../models/ig_models.dart';

/// true = token Instagram tersimpan di perangkat.
class IgConnection extends AsyncNotifier<bool> {
  InstagramRepository get _repo => ref.read(instagramRepositoryProvider);

  @override
  Future<bool> build() => _repo.hasToken();

  /// Simpan token lalu uji dengan memanggil API. Gagal -> token dibuang.
  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> connect(String token) async {
    await _repo.saveToken(token);
    try {
      await _repo.account();
      state = const AsyncData(true);
      return null;
    } on IgException catch (e) {
      await _repo.clear();
      return e.message;
    }
  }

  Future<void> disconnect() async {
    await _repo.clear();
    state = const AsyncData(false);
  }
}

final igConnectionProvider =
AsyncNotifierProvider<IgConnection, bool>(IgConnection.new);

/// Filter rentang tanggal (hari): 7 / 14 / 30.
final igRangeProvider = StateProvider<int>((_) => 7);

final igAccountProvider = FutureProvider.autoDispose<IgAccount>((ref) {
  ref.watch(igConnectionProvider);
  return ref.read(instagramRepositoryProvider).account();
});

final igReachProvider = FutureProvider.autoDispose<List<IgDailyReach>>((ref) {
  ref.watch(igConnectionProvider);
  return ref.read(instagramRepositoryProvider).dailyReach(ref.watch(igRangeProvider));
});

final igTotalsProvider = FutureProvider.autoDispose<Map<String, int>>((ref) {
  ref.watch(igConnectionProvider);
  return ref.read(instagramRepositoryProvider).accountTotals(ref.watch(igRangeProvider));
});

final igMediaProvider = FutureProvider.autoDispose<List<IgMedia>>((ref) {
  ref.watch(igConnectionProvider);
  return ref.read(instagramRepositoryProvider).media(ref.watch(igRangeProvider));
});