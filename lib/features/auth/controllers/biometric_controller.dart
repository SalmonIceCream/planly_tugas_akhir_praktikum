import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../l10n/l10n.dart';

final _auth = LocalAuthentication();

/// HARDWARE: memunculkan prompt sidik jari / wajah bawaan OS.
/// Aplikasi tidak pernah menerima atau menyimpan data biometrik; OS hanya
/// mengembalikan berhasil / gagal.
/// Mengembalikan null jika berhasil, atau pesan error siap tampil.
Future<String?> biometricAuthenticate(String reason) async {
  try {
    if (!await _auth.isDeviceSupported()) {
      return l10n.bioUnsupported;
    }
    final ok = await _auth.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(stickyAuth: true),
    );
    return ok ? null : l10n.bioCancelled;
  } on PlatformException catch (e) {
    return switch (e.code) {
      'NotEnrolled' => l10n.bioNotEnrolled,
      'PasscodeNotSet' => l10n.bioPasscodeNotSet,
      'LockedOut' ||
      'PermanentlyLockedOut' =>
        l10n.bioLockedOut,
      _ => l10n.bioFailed,
    };
  }
}

/// Status "kunci biometrik aktif" (disimpan di perangkat, bukan di server).
class BiometricLock extends AsyncNotifier<bool> {
  static const _key = 'biometric_enabled';

  @override
  Future<bool> build() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  /// Mengaktifkan wajib lolos autentikasi dulu. Mengembalikan pesan error
  /// atau null jika berhasil.
  Future<String?> setEnabled(bool on) async {
    if (on) {
      if ((await _auth.getAvailableBiometrics()).isEmpty) {
        return l10n.bioNotEnrolled;
      }
      final err = await biometricAuthenticate(l10n.bioEnableReason);
      if (err != null) return err;
    }
    await (await SharedPreferences.getInstance()).setBool(_key, on);
    state = AsyncData(on);
    return null;
  }
}

final biometricLockProvider =
    AsyncNotifierProvider<BiometricLock, bool>(BiometricLock.new);
