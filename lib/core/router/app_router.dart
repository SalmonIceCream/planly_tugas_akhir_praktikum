import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/feedback/views/feedback_view.dart';
import '../../features/mini_game/views/mini_game_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/design_gallery/design_gallery_view.dart';
import '../../features/onboarding/onboarding_flag.dart';
import '../../features/onboarding/views/onboarding_view.dart';
import '../../features/auth/views/register_view.dart';
import '../../features/calendar/views/calendar_view.dart';
import '../../features/blockchain/views/ledger_view.dart';
import '../../features/chat/views/chat_view.dart';
import '../../features/campaigns/views/archived_campaigns_view.dart';
import '../../features/campaigns/views/campaign_detail_view.dart';
import '../../features/campaigns/views/campaign_form_view.dart';
import '../../features/campaigns/views/campaign_list_view.dart';
import '../../features/content/views/content_detail_view.dart';
import '../../features/content/views/content_form_view.dart';
import '../../features/home/views/home_view.dart';
import '../../features/home/views/main_shell.dart';
import '../../features/insights/views/ig_connect_view.dart';
import '../../features/insights/views/insights_view.dart';
import '../../features/profile/views/profile_view.dart';
import 'route_names.dart';

/// Memberi tahu GoRouter setiap kali status login berubah (login/logout/refresh).
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<AuthState> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = Supabase.instance.client.auth;
  final refresh = _AuthRefresh(auth.onAuthStateChange);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RouteNames.home,
    refreshListenable: refresh,

    // Auth guard + session restoration:
    // Supabase memulihkan sesi dari penyimpanan lokal saat app dibuka,
    // jadi currentSession sudah terisi sebelum router pertama kali redirect.
    redirect: (context, state) {
      final loggedIn = auth.currentSession != null;
      final loc = state.matchedLocation;
      final onWelcome = loc == RouteNames.welcome;
      final onAuthPage =
          loc == RouteNames.login || loc == RouteNames.register || onWelcome;

      // Pengguna baru (belum pernah melihat onboarding) diarahkan ke opening bumper.
      if (!loggedIn && !OnboardingFlag.seen) {
        return onWelcome ? null : RouteNames.welcome;
      }
      if (!loggedIn) return onAuthPage && !onWelcome ? null : RouteNames.login;
      if (onAuthPage) return RouteNames.home;
      return null;
    },

    routes: [
      GoRoute(
        path: RouteNames.welcome,
        builder: (_, __) => const OnboardingView(),
      ),
      GoRoute(
        path: RouteNames.designGallery,
        builder: (_, __) => const DesignGalleryView(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginView(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterView(),
      ),

      GoRoute(
        path: RouteNames.instagramConnect,
        builder: (_, __) => const IgConnectView(),
      ),
      GoRoute(
        path: RouteNames.miniGame,
        builder: (_, __) => const MiniGameView(),
      ),
      GoRoute(
        path: RouteNames.feedback,
        builder: (_, __) => const FeedbackView(),
      ),

      // Halaman campaign layar penuh. '/campaigns/new' harus dideklarasikan
      // sebelum '/campaigns/:id' supaya "new" tidak dianggap sebagai id.
      GoRoute(
        path: RouteNames.campaignNew,
        builder: (_, __) => const CampaignFormView(),
      ),
      // Arsip juga harus sebelum '/campaigns/:id' (sama alasannya dengan 'new').
      GoRoute(
        path: RouteNames.campaignsArchived,
        builder: (_, __) => const ArchivedCampaignsView(),
      ),
      GoRoute(
        path: '/campaigns/:id',
        builder: (_, state) =>
            CampaignDetailView(campaignId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                CampaignFormView(campaignId: state.pathParameters['id']),
          ),
          GoRoute(
            path: 'chat',
            builder: (_, state) =>
                ChatView(campaignId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'ledger',
            builder: (_, state) =>
                LedgerView(campaignId: state.pathParameters['id']!),
          ),
          // Konten di dalam campaign. 'content/new' sebelum 'content/:contentId'.
          GoRoute(
            path: 'content/new',
            builder: (_, state) =>
                ContentFormView(campaignId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'content/:contentId',
            builder: (_, state) => ContentDetailView(
              campaignId: state.pathParameters['id']!,
              contentId: state.pathParameters['contentId']!,
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) => ContentFormView(
                  campaignId: state.pathParameters['id']!,
                  contentId: state.pathParameters['contentId'],
                ),
              ),
            ],
          ),
        ],
      ),

      // Bottom navigation: tiap tab punya stack navigasi sendiri.
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: RouteNames.home, builder: (_, __) => const HomeView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: RouteNames.campaigns,
                builder: (_, __) => const CampaignListView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: RouteNames.calendar,
                builder: (_, __) => const CalendarView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: RouteNames.insights,
                builder: (_, __) => const InsightsView()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: RouteNames.profile,
                builder: (_, __) => const ProfileView()),
          ]),
        ],
      ),
    ],
  );
});