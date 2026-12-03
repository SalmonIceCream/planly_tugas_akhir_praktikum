import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../campaigns/controllers/campaign_controller.dart';
import '../../content/controllers/content_controller.dart';
import '../../../core/services/notification_service.dart';
import '../data/auth_repository.dart';

/// State = status loading/error dari aksi auth terakhir.
/// Setiap aksi mengembalikan pesan error (null jika sukses).
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<String?> signIn(String email, String password) =>
      _run(() => _repo.signIn(email, password));

  Future<String?> signUp(String name, String email, String password) =>
      _run(() => _repo.signUp(name: name, email: email, password: password));

  Future<String?> signOut() async {
    final error = await _run(_repo.signOut);
    // Buang data user lama supaya tidak bocor ke akun berikutnya di perangkat ini.
    ref.invalidate(campaignControllerProvider);
    ref.invalidate(contentListProvider);
    ref.invalidate(allContentProvider);
    // Hapus pengingat milik akun yang baru logout.
    await NotificationService.instance.cancelAll();
    return error;
  }

  Future<String?> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
      return null;
    } catch (e, st) {
      state = AsyncError(e, st);
      return authErrorMessage(e);
    }
  }
}

final authControllerProvider =
NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);