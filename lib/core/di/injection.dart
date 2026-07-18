import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/cloud_function_client.dart';
import '../permissions/permission_service.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/user_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/profile_setup_bloc.dart';
import '../../features/auth/presentation/cubit/onboarding_cubit.dart';
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/circles/data/datasources/circle_remote_datasource.dart';
import '../../features/circles/data/repositories/circle_repository_impl.dart';
import '../../features/circles/domain/repositories/circle_repository.dart';
import '../../features/circles/presentation/bloc/circle_bloc.dart';
import '../../features/family/data/datasources/family_remote_datasource.dart';
import '../../features/family/data/repositories/family_repository_impl.dart';
import '../../features/family/domain/repositories/family_repository.dart';
import '../../features/family/presentation/bloc/family_bloc.dart';
import '../../features/friends/data/datasources/friend_remote_datasource.dart';
import '../../features/friends/data/repositories/friend_repository_impl.dart';
import '../../features/friends/domain/repositories/friend_repository.dart';
import '../../features/friends/presentation/bloc/friend_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/map/data/datasources/location_remote_datasource.dart';
import '../../features/map/data/repositories/location_repository_impl.dart';
import '../../features/map/domain/repositories/location_repository.dart';
import '../../features/map/presentation/bloc/map_bloc.dart';
import '../../features/notifications/data/datasources/notifications_remote_datasource.dart';
import '../../features/notifications/data/fcm_token_helper.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/permissions/data/datasources/circle_permission_remote_datasource.dart';
import '../../features/permissions/data/repositories/permission_repository_impl.dart';
import '../../features/permissions/domain/repositories/permission_repository.dart';
import '../../features/permissions/presentation/bloc/permission_bloc.dart';
import '../../features/places/data/datasources/places_remote_datasource.dart';
import '../../features/places/data/repositories/places_repository_impl.dart';
import '../../features/places/domain/repositories/places_repository.dart';
import '../../features/places/presentation/bloc/geofence_bloc.dart';
import '../../features/settings/presentation/bloc/profile_bloc.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/settings/presentation/cubit/subscription_cubit.dart';
import '../../features/sos/data/datasources/sos_remote_datasource.dart';
import '../../features/sos/data/repositories/sos_repository_impl.dart';
import '../../features/sos/domain/repositories/sos_repository.dart';
import '../../features/sos/presentation/bloc/sos_bloc.dart';
import '../../features/trips/data/datasources/trips_remote_datasource.dart';
import '../../features/trips/data/repositories/trips_repository_impl.dart';
import '../../features/trips/domain/repositories/trips_repository.dart';
import '../../features/trips/presentation/bloc/trips_bloc.dart';
import '../../features/location_history/data/repositories/location_history_repository_impl.dart';
import '../../features/location_history/domain/repositories/location_history_repository.dart';
import '../../features/location_history/presentation/bloc/location_history_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (!sl.isRegistered<SharedPreferences>()) {
    sl.registerSingleton<SharedPreferences>(await SharedPreferences.getInstance());
  }

  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseMessaging>(() => FirebaseMessaging.instance);

  if (!sl.isRegistered<CloudFunctionClient>()) {
    sl.registerLazySingleton<CloudFunctionClient>(StubCloudFunctionClient.new);
  }
  if (!sl.isRegistered<PermissionService>()) {
    sl.registerLazySingleton<PermissionService>(PermissionService.new);
  }

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<FamilyRemoteDataSource>(
    () => FamilyRemoteDataSourceImpl(firestore: sl(), cloudFunctions: sl()),
  );
  sl.registerLazySingleton<LocationRemoteDataSource>(
    () => LocationRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<PlacesRemoteDataSource>(
    () => PlacesRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<SosRemoteDataSource>(
    () => SosRemoteDataSourceImpl(
      firestore: sl(),
      cloudFunctions: sl(),
      notifications: sl(),
    ),
  );
  sl.registerLazySingleton<TripsRemoteDataSource>(
    () => TripsRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<CircleRemoteDataSource>(
    () => CircleRemoteDataSourceImpl(familyRemote: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<FriendRemoteDataSource>(
    () => FriendRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<CirclePermissionRemoteDataSource>(
    () => CirclePermissionRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<FcmTokenHelper>(
    () => FcmTokenHelper(messaging: sl(), firestore: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authRemote: sl(),
      userRemote: sl(),
      preferences: sl(),
    ),
  );
  sl.registerLazySingleton<FamilyRepository>(() => FamilyRepositoryImpl(sl()));
  sl.registerLazySingleton<CircleRepository>(() => CircleRepositoryImpl(sl()));
  sl.registerLazySingleton<FriendRepository>(() => FriendRepositoryImpl(sl()));
  sl.registerLazySingleton<PermissionRepository>(
    () => PermissionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<LocationRepository>(() => LocationRepositoryImpl(sl()));
  sl.registerLazySingleton<PlacesRepository>(() => PlacesRepositoryImpl(sl()));
  sl.registerLazySingleton<SosRepository>(() => SosRepositoryImpl(sl()));
  sl.registerLazySingleton<TripsRepository>(() => TripsRepositoryImpl(sl()));
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()));
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<LocationHistoryRepository>(
    () => LocationHistoryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(
      messaging: sl(),
      tokenHelper: sl(),
      notificationsRepository: sl(),
      permissionService: sl(),
    ),
  );

  // Blocs / cubits — AuthBloc + NotificationsBloc are singletons shared app-wide.
  sl.registerLazySingleton<AuthBloc>(() => AuthBloc(sl()));
  sl.registerLazySingleton<NotificationsBloc>(() => NotificationsBloc(sl()));
  sl.registerFactory<ProfileSetupBloc>(() => ProfileSetupBloc(sl(), sl()));
  sl.registerFactory<OnboardingCubit>(() => OnboardingCubit(sl()));
  sl.registerFactory<FamilyBloc>(() => FamilyBloc(sl()));
  sl.registerFactory<CircleBloc>(() => CircleBloc(sl()));
  sl.registerFactory<FriendBloc>(() => FriendBloc(sl()));
  sl.registerFactory<PermissionBloc>(() => PermissionBloc(sl()));
  sl.registerFactory<HomeBloc>(() => HomeBloc(sl(), sl()));
  sl.registerFactory<MapBloc>(() => MapBloc(sl(), sl()));
  sl.registerFactory<GeofenceBloc>(() => GeofenceBloc(sl()));
  sl.registerFactory<SosBloc>(() => SosBloc(sl()));
  sl.registerFactory<TripsBloc>(() => TripsBloc(sl()));
  sl.registerFactory<ChatBloc>(() => ChatBloc(sl()));
  sl.registerFactory<SettingsCubit>(SettingsCubit.new);
  sl.registerFactory<ProfileBloc>(() => ProfileBloc(sl()));
  sl.registerFactory<SubscriptionCubit>(SubscriptionCubit.new);
  sl.registerFactory(
    () => LocationHistoryBloc(sl()),
  );
}
