import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/halo_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/cubit/onboarding_cubit.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/circles/presentation/bloc/circle_bloc.dart';
import 'features/family/presentation/bloc/family_bloc.dart';
import 'features/friends/presentation/bloc/friend_bloc.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/map/presentation/bloc/map_bloc.dart';
import 'features/notifications/data/notification_service.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/permissions/presentation/bloc/permission_bloc.dart';
import 'features/places/presentation/bloc/geofence_bloc.dart';
import 'features/settings/presentation/bloc/profile_bloc.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/subscription_cubit.dart';
import 'features/sos/presentation/bloc/sos_bloc.dart';
import 'features/trips/presentation/bloc/trips_bloc.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await configureDependencies();
  runApp(const FamilySafeCircleApp());
}

class FamilySafeCircleApp extends StatelessWidget {
  const FamilySafeCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AuthBloc>()),
        BlocProvider.value(value: sl<NotificationsBloc>()),
        BlocProvider(create: (_) => sl<OnboardingCubit>()),
        BlocProvider(create: (_) => sl<HomeBloc>()),
        BlocProvider(create: (_) => sl<FamilyBloc>()),
        BlocProvider(create: (_) => sl<CircleBloc>()),
        BlocProvider(create: (_) => sl<FriendBloc>()),
        BlocProvider(create: (_) => sl<PermissionBloc>()),
        BlocProvider(create: (_) => sl<MapBloc>()),
        BlocProvider(create: (_) => sl<GeofenceBloc>()),
        BlocProvider(create: (_) => sl<SosBloc>()),
        BlocProvider(create: (_) => sl<TripsBloc>()),
        BlocProvider(create: (_) => sl<ChatBloc>()),
        BlocProvider(create: (_) => sl<SettingsCubit>()),
        BlocProvider(create: (_) => sl<ProfileBloc>()),
        BlocProvider(create: (_) => sl<SubscriptionCubit>()),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (context, mode, _) => MaterialApp.router(
          title: 'FamilySafeCircle',
          debugShowCheckedModeBanner: false,
          theme: HaloTheme.light(),
          darkTheme: HaloTheme.dark(),
          themeMode: mode,
          routerConfig: router,
        ),
      ),
    );
  }
}
