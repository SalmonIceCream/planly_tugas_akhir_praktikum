import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../l10n/l10n.dart';

/// Akses ke Supabase Auth.
/// Password di-hash (bcrypt) oleh Supabase di server, tidak pernah disimpan
/// sebagai plaintext. Sesi berupa JWT yang disimpan & di-refresh otomatis.
class AuthRepository {
  AuthRepository(this._auth);
  final GoTrueClient _auth;

  bool get hasSession => _auth.currentSession != null;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithPassword(email: email.trim(), password: password);
  }

  /// `name` disimpan di user metadata; trigger SQL `handle_new_user`
  /// menyalinnya ke tabel `profiles`.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
    );
  }

  Future<void> signOut() => _auth.signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
      (ref) => AuthRepository(Supabase.instance.client.auth),
);

/// Ubah exception menjadi pesan yang ramah untuk pengguna.
String authErrorMessage(Object error) {
  if (error is AuthException) return error.message;
  return l10n.genericError;
}// Auth Repository Placeholder
