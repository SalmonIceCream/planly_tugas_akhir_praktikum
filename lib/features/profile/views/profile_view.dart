import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/router/route_names.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/controllers/biometric_controller.dart';
import '../../content/views/camera_capture_view.dart';
import '../controllers/profile_controller.dart';
import '../../../l10n/l10n.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.signOutQ),
        content: Text(context.l10n.signOutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.signOut)),
        ],
      ),
    );
    if (ok != true) return;
    // Setelah signOut, GoRouter otomatis redirect ke halaman Login.
    await ref.read(authControllerProvider.notifier).signOut();
  }

  Future<void> _testNotification(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await NotificationService.instance.scheduleTest();
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.testNotifScheduled),
      ));
    } catch (_) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.testNotifFailed),
      ));
    }
  }

  /// Jalankan aksi profil dan tampilkan snackbar bila gagal.
  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } catch (_) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.saveFailed),
      ));
    }
  }

  Future<void> _changePhoto(
      BuildContext context, WidgetRef ref, bool hasPhoto) async {
    // Pilihan sumber: kamera / galeri / hapus.
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.takePhoto),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger),
                title: Text(context.l10n.removePhoto,
                    style: const TextStyle(color: AppColors.danger)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    final actions = ref.read(profileActionsProvider);
    if (choice == 'remove') {
      await _run(context, actions.removeAvatar);
      return;
    }

    // Kamera / galeri bawaan OS, lalu layar preview (pakai ulang dari fitur konten).
    final file = await captureAsset(
      context,
      choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
    );
    if (file == null || !context.mounted) return;
    await _run(context, () => actions.uploadAvatar(file));
  }

  Future<void> _editName(
      BuildContext context, WidgetRef ref, String current) async {
    final controller = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.changeName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: context.l10n.fullName),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.save)),
        ],
      ),
    );
    // Tidak di-dispose: animasi tutup dialog masih memakai controller ini.
    final name = controller.text.trim();
    if (ok != true || name.isEmpty || name == current || !context.mounted) return;
    await _run(context, () => ref.read(profileActionsProvider).updateName(name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final name = (user?.userMetadata?['full_name'] as String?) ?? context.l10n.userFallback;
    final avatar = user?.userMetadata?['avatar_url'] as String?;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Text('Profile', style: text.displaySmall),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Foto profil: tap untuk ganti (kamera / galeri / hapus).
                    GestureDetector(
                      onTap: () => _changePhoto(context, ref, avatar != null),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: AppColors.primarySoft,
                            backgroundImage:
                            avatar == null ? null : NetworkImage(avatar),
                            child: avatar == null
                                ? Text(
                              name.isEmpty ? '?' : name[0].toUpperCase(),
                              style: text.headlineMedium
                                  ?.copyWith(color: AppColors.primary),
                            )
                                : null,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.photo_camera_rounded,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: text.titleLarge),
                          const SizedBox(height: 2),
                          Text(user?.email ?? '', style: text.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.changeName,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editName(context, ref, name),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                shape: shape,
                leading: const Icon(Icons.sports_esports_rounded,
                    color: AppColors.primary),
                title: const Text('Brick Breaker'),
                subtitle: Text(context.l10n.brickBreakerSubtitle),
                onTap: () => context.push(RouteNames.miniGame),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                shape: shape,
                leading: const Icon(Icons.rate_review_outlined,
                    color: AppColors.primary),
                title: Text(context.l10n.feedbackTitle),
                subtitle: Text(context.l10n.feedbackTileSubtitle),
                onTap: () => context.push(RouteNames.feedback),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                shape: shape,
                leading: const Icon(Icons.notifications_active_outlined,
                    color: AppColors.primary),
                title: Text(context.l10n.testNotif),
                subtitle: Text(context.l10n.testNotifSubtitle),
                onTap: () => _testNotification(context),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                shape: shape,
                secondary: const Icon(Icons.fingerprint_rounded,
                    color: AppColors.primary),
                title: Text(context.l10n.biometricLock),
                subtitle: Text(context.l10n.biometricLockSubtitle),
                value: ref.watch(biometricLockProvider).valueOrNull ?? false,
                onChanged: (on) async {
                  final messenger = ScaffoldMessenger.of(context);
                  final err = await ref
                      .read(biometricLockProvider.notifier)
                      .setEnabled(on);
                  if (err != null) {
                    messenger.showSnackBar(SnackBar(content: Text(err)));
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                shape: shape,
                secondary: const Icon(Icons.dark_mode_outlined,
                    color: AppColors.primary),
                title: Text(context.l10n.darkMode),
                subtitle: Text(context.l10n.darkModeSubtitle),
                value: ref.watch(darkModeProvider),
                onChanged: (on) =>
                    ref.read(darkModeProvider.notifier).setDark(on),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                shape: shape,
                leading:
                const Icon(Icons.logout_rounded, color: AppColors.danger),
                title: const Text('Logout',
                    style: TextStyle(color: AppColors.danger)),
                onTap: () => _logout(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}