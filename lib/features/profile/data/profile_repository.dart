import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  ProfileRepository(this._client);
  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Future<void> updateName(String name) async {
    final user = currentUser;
    if (user == null) return;

    await _client.auth.updateUser(
      UserAttributes(data: {'full_name': name.trim()}),
    );
  }

  Future<void> uploadAvatar(File file) async {
    final user = currentUser;
    if (user == null) return;

    final ext = file.path.split('.').last;
    final path = '${user.id}/avatar.$ext';

    await _client.storage.from('avatars').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    final url = _client.storage.from('avatars').getPublicUrl(path);
    final cacheBustedUrl = '$url?v=${DateTime.now().millisecondsSinceEpoch}';

    await _client.auth.updateUser(
      UserAttributes(data: {'avatar_url': cacheBustedUrl}),
    );
  }

  Future<void> removeAvatar() async {
    final user = currentUser;
    if (user == null) return;

    await _client.auth.updateUser(
      UserAttributes(data: {'avatar_url': null}),
    );
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(Supabase.instance.client),
);
