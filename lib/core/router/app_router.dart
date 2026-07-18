import 'dart:async';

import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/auth/presentation/pages/create_profile_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/login_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/onboarding_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/otp_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/splash_page.dart';
import 'package:familysafecircle/features/auth/presentation/pages/welcome_page.dart';
import 'package:familysafecircle/features/chat/presentation/pages/chat_list_page.dart';
import 'package:familysafecircle/features/chat/presentation/pages/conversation_page.dart';
import 'package:familysafecircle/features/family/presentation/pages/members_page.dart';
import 'package:familysafecircle/features/home/presentation/pages/dashboard_page.dart';
import 'package:familysafecircle/features/home/presentation/pages/home_shell.dart';
import 'package:familysafecircle/features/circles/presentation/pages/circles_page.dart';
import 'package:familysafecircle/features/circles/presentation/pages/create_circle_page.dart';
import 'package:familysafecircle/features/friends/presentation/pages/friends_page.dart';
import 'package:familysafecircle/features/invite/presentation/pages/invite_page.dart';
import 'package:familysafecircle/features/location_history/presentation/pages/location_history_page.dart';
import 'package:familysafecircle/features/map/presentation/pages/map_page.dart';
import 'package:familysafecircle/features/member/presentation/pages/member_detail_page.dart';
import 'package:familysafecircle/features/notifications/presentation/pages/notifications_page.dart';
import 'package:familysafecircle/features/places/presentation/pages/geofences_page.dart';
import 'package:familysafecircle/features/places/presentation/pages/places_page.dart';
import 'package:familysafecircle/features/settings/presentation/pages/privacy_page.dart';
import 'package:familysafecircle/features/settings/presentation/pages/profile_page.dart';
import 'package:familysafecircle/features/settings/presentation/pages/settings_page.dart';
import 'package:familysafecircle/features/settings/presentation/pages/subscription_page.dart';
import 'package:familysafecircle/features/sos/presentation/pages/sos_page.dart';
import 'package:familysafecircle/features/trips/presentation/pages/insights_page.dart';
import 'package:familysafecircle/features/trips/presentation/pages/reports_page.dart';
import 'package:familysafecircle/features/trips/presentation/pages/trip_detail_page.dart';
import 'package:familysafecircle/features/trips/presentation/pages/trips_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter(this.authBloc);

  final AuthBloc authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginPage(register: false),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const LoginPage(register: true),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, _) => const OtpPage(),
      ),
      GoRoute(
        path: AppRoutes.createProfile,
        builder: (_, _) => const CreateProfilePage(),
      ),
      // Non-overlapping branch paths — nested /home/* siblings break go_router.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeMap,
                builder: (_, _) => const MapPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeChat,
                builder: (_, _) => const ChatListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeSettings,
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.mapStandalone,
        builder: (_, state) => MapPage(
          standalone: true,
          focusMemberId: state.uri.queryParameters['memberId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.members,
        builder: (_, _) => const MembersPage(),
      ),
      GoRoute(
        path: AppRoutes.memberDetail,
        builder: (_, state) => MemberDetailPage(
          memberId: state.pathParameters['memberId']!,
        ),
        routes: [
          GoRoute(
            path: 'history',
            builder: (context, state) {
              final auth = sl<AuthBloc>().state;
              final circleId = auth is AuthAuthenticated
                  ? auth.user.activeCircleId ?? ''
                  : '';
              return LocationHistoryPage(
                circleId: circleId,
                memberId: state.pathParameters['memberId']!,
                memberName: state.uri.queryParameters['name'],
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.invite,
        builder: (_, _) => const InvitePage(),
      ),
      GoRoute(
        path: AppRoutes.circles,
        builder: (_, _) => const CirclesPage(),
      ),
      GoRoute(
        path: AppRoutes.createCircle,
        builder: (_, _) => const CreateCirclePage(),
      ),
      GoRoute(
        path: AppRoutes.joinCircle,
        builder: (_, _) => const InvitePage(joinMode: true),
      ),
      GoRoute(
        path: AppRoutes.friends,
        builder: (_, _) => const FriendsPage(),
      ),
      GoRoute(
        path: AppRoutes.places,
        builder: (_, _) => const PlacesPage(),
      ),
      GoRoute(
        path: AppRoutes.geofences,
        builder: (_, _) => const GeofencesPage(),
      ),
      GoRoute(
        path: AppRoutes.sos,
        pageBuilder: (_, state) => CustomTransitionPage(
          opaque: false,
          child: const SosPage(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: AppRoutes.trips,
        builder: (_, _) => const TripsPage(),
      ),
      // Static trip sub-routes before the :tripId param route.
      GoRoute(
        path: AppRoutes.tripInsights,
        builder: (_, _) => const InsightsPage(),
      ),
      GoRoute(
        path: AppRoutes.tripReports,
        builder: (_, _) => const ReportsPage(),
      ),
      GoRoute(
        path: AppRoutes.tripDetail,
        builder: (_, state) => TripDetailPage(
          tripId: state.pathParameters['tripId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.chatConversation,
        builder: (_, state) => ConversationPage(
          chatId: state.pathParameters['chatId']!,
          memberId: state.uri.queryParameters['memberId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, _) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (_, _) => const PrivacyPage(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (_, _) => const SubscriptionPage(),
      ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final authState = authBloc.state;
    final loc = state.matchedLocation;

    final isAuthFlow = loc == AppRoutes.splash ||
        loc == AppRoutes.onboarding ||
        loc == AppRoutes.welcome ||
        loc == AppRoutes.login ||
        loc == AppRoutes.register ||
        loc == AppRoutes.forgotPassword ||
        loc == AppRoutes.otp ||
        loc == AppRoutes.createProfile;

    final isShell = loc == AppRoutes.home ||
        loc == AppRoutes.homeMap ||
        loc == AppRoutes.homeChat ||
        loc == AppRoutes.homeSettings;

    // Boot only — do not yank users to splash while sign-in/register is loading.
    if (authState is AuthInitial) {
      return loc == AppRoutes.splash ? null : AppRoutes.splash;
    }

    if (authState is AuthLoading) {
      return null;
    }

    if (authState is AuthFailureState) {
      // Stay on the current auth screen so the snackbar can show.
      return null;
    }

    if (authState is AuthPasswordResetSent) {
      return null;
    }

    if (authState is AuthAuthenticated) {
      if (authState.needsProfileSetup) {
        return loc == AppRoutes.createProfile ? null : AppRoutes.createProfile;
      }
      // Profile complete — leave auth screens for home.
      if (isAuthFlow) return AppRoutes.home;
      return null;
    }

    if (authState is AuthUnauthenticated) {
      if (!authState.onboardingComplete) {
        if (loc == AppRoutes.onboarding) return null;
        if (loc == AppRoutes.splash) return AppRoutes.onboarding;
      }
      if (isShell || (!isAuthFlow && loc != AppRoutes.welcome)) {
        return AppRoutes.welcome;
      }
      return null;
    }

    return null;
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Single app-wide router instance (must not be recreated in [build]).
GoRouter? _appRouter;

GoRouter createAppRouter() {
  if (_appRouter != null) return _appRouter!;
  final authBloc = sl<AuthBloc>()..add(const AuthStarted());
  _appRouter = AppRouter(authBloc).router;
  return _appRouter!;
}

@visibleForTesting
void resetAppRouterForTest() {
  _appRouter = null;
}
