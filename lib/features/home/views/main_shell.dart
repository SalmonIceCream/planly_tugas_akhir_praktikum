import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/notification_service.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/models/content_item.dart';
import '../../notifications/controllers/reminder_planner.dart';

/// Kerangka halaman utama dengan Bottom Navigation.
/// Shell hanya ada saat pengguna sudah login, jadi di sinilah pengingat
/// konten dijaga tetap sinkron dengan data terbaru.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();

    // NATIVE: Local Notification. Minta izin sekali, lalu jadwalkan ulang semua
    // pengingat setiap kali data konten berubah (tambah / edit / pindah tanggal /
    // hapus / status), sehingga jadwal notifikasi selalu mengikuti timeline.
    NotificationService.instance.requestPermission();
    void resync() {
      final content = ref.read(allContentProvider);
      if (content.isLoading) return; // tunggu data baru selesai dimuat
      final items = content.valueOrNull;
      if (items == null) return;
      final campaigns = ref.read(campaignControllerProvider).valueOrNull ?? const [];
      NotificationService.instance
          .sync(planReminders(items, DateTime.now(), campaigns: campaigns));
    }

    ref.listenManual<AsyncValue<List<ContentItem>>>(
        allContentProvider, (_, __) => resync(),
        fireImmediately: true);
    ref.listenManual(campaignControllerProvider, (_, __) => resync());
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Tap tab yang sedang aktif = kembali ke halaman awal tab itu.
        onDestinationSelected: (i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign_rounded),
              label: 'Campaigns'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Calendar'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile'),
        ],
      ),
    );
  }
}