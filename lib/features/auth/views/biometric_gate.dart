import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/biometric_controller.dart';
import '../../../core/widgets/wordmark.dart';
import '../../../l10n/l10n.dart';

/// Membungkus seluruh app. Jika kunci biometrik aktif dan ada sesi login,
/// layar kunci menutup app saat dibuka dan saat kembali dari background
/// lebih dari 30 detik.
/// ponytail: tidak ada pengaturan durasi; ubah _grace jika perlu.
class BiometricGate extends ConsumerStatefulWidget {
  const BiometricGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends ConsumerState<BiometricGate>
    with WidgetsBindingObserver {
  static const _grace = Duration(seconds: 30);

  bool _locked = false;
  bool _busy = false;
  String? _error;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lockIfNeeded();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final since = _pausedAt;
      _pausedAt = null;
      if (since != null && !_locked && DateTime.now().difference(since) > _grace) {
        _lockIfNeeded();
      }
    }
  }

  Future<void> _lockIfNeeded() async {
    final enabled = await ref.read(biometricLockProvider.future);
    if (!mounted || !enabled) return;
    if (Supabase.instance.client.auth.currentSession == null) return;
    setState(() => _locked = true);
    _unlock();
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await biometricAuthenticate(context.l10n.unlockPlanlyReason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
      if (err == null) _locked = false;
    });
  }

  /// Jalan keluar jika biometrik gagal terus: logout lalu masuk dengan password.
  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        widget.child,
        if (_locked)
          Positioned.fill(
            child: Material(
              color: AppColors.background,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const PlanlyMark(size: 72),
                      const SizedBox(height: 20),
                      Text(context.l10n.planlyLocked,
                          style: text.headlineMedium,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(context.l10n.useBiometricToUnlock,
                          style: text.bodyMedium, textAlign: TextAlign.center),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: text.bodyMedium
                                ?.copyWith(color: AppColors.danger),
                            textAlign: TextAlign.center),
                      ],
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: _busy ? null : _unlock,
                        child: Text(context.l10n.unlock),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                          onPressed: _signOut, child: Text(context.l10n.signOutAccount)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
