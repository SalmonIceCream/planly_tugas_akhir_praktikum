import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/profile_repository.dart';

/// Current logged-in user stream provider.
final currentUserProvider = StreamProvider<User?>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map((data) => data.session?.user);
});

class ProfileActions {
  ProfileActions(this._ref);
  final Ref _ref;

  ProfileRepository get _repo => _ref.read(profileRepositoryProvider);

  Future<void> updateName(String name) async {
    await _repo.updateName(name);
    _ref.invalidate(currentUserProvider);
  }

  Future<void> uploadAvatar(File file) async {
    await _repo.uploadAvatar(file);
    _ref.invalidate(currentUserProvider);
  }

  Future<void> removeAvatar() async {
    await _repo.removeAvatar();
    _ref.invalidate(currentUserProvider);
  }
}

final profileActionsProvider = Provider<ProfileActions>(
  (ref) => ProfileActions(ref),
);
