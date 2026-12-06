import '../../features/status/data/sources/firebase_status_source.dart';
import '../../features/profile/data/implements/firebase_profile_repository.dart';
import 'package:clone_whatsapp_round34/src/core/localization/language_cubit.dart';
import 'package:clone_whatsapp_round34/src/core/localization/language_data_source.dart';
import 'package:clone_whatsapp_round34/src/core/services/permission_service.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/core/theme/theme_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/auth/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/auth/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/calls/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/calls/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/calls/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/chat/domain/repositories/camera_repository.dart';
import 'package:clone_whatsapp_round34/src/features/chat/domain/repositories/camera_repository_impl.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/camera_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/home/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/home/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/profile/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/profile/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/data/implements/implements.dart';
import 'package:clone_whatsapp_round34/src/features/status/data/sources/sources.dart';
import 'package:clone_whatsapp_round34/src/features/status/domain/repositories/repositories.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/auth/data/implements/firebase_auth_repository.dart';
import '../../features/home/data/sources/firebase_home_source.dart';
import '../config/backend_config.dart';

final GetIt sl = GetIt.instance;

class ServiceLocator {
  static Future<void> init({bool demoMode = BackendConfig.demoMode}) async {
    if (sl.isRegistered<SessionManager>()) {
      return;
    }
    // ----------------------------------------------------
    // 1. External & Core Services
    // ----------------------------------------------------
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);

    final sessionManager = SessionManager(prefs);
    sl.registerSingleton<SessionManager>(sessionManager);
    if (!demoMode) {
      sl.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
      sl.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);
      // A local boolean is never proof of Firebase authentication.
      final user = await FirebaseAuth.instance.authStateChanges().first;
      if (user == null) {
        await sessionManager.clearSession();
      } else if (!sessionManager.isLoggedIn ||
          sessionManager.userPhone != user.phoneNumber) {
        await sessionManager.clearSession();
        await sessionManager.saveSession(
            phone: user.phoneNumber!, name: user.displayName ?? 'User');
      }
    }

    sl.registerLazySingleton<PermissionsService>(
      () => PermissionsService(),
    );

    // ----------------------------------------------------
    // 2. Localization & Theme
    // ----------------------------------------------------
    sl.registerLazySingleton<LanguageDataSource>(
      () => LanguageDataSource(sl<SharedPreferences>()),
    );

    sl.registerFactory<LanguageCubit>(
      () => LanguageCubit(
        sl<LanguageDataSource>(),
        Locale(sl<LanguageDataSource>().getLanguage()),
      ),
    );

    sl.registerFactory<ThemeCubit>(
      () => ThemeCubit(sl<SharedPreferences>()),
    );

    // ----------------------------------------------------
    // 3. Auth Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(),
    );
    sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl<SessionManager>()),
    );
    sl.registerLazySingleton<AuthRepository>(
      () => !demoMode
          ? FirebaseAuthRepository(
              sl<FirebaseAuth>(), sl<FirebaseFirestore>(), sessionManager)
          : AuthRepositoryImpl(
              remoteDataSource: sl<AuthRemoteDataSource>(),
              localDataSource: sl<AuthLocalDataSource>(),
            ),
    );
    sl.registerFactory<AuthCubit>(
      () => AuthCubit(authRepository: sl<AuthRepository>()),
    );

    // ----------------------------------------------------
    // 4. Home Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<HomeRemoteDataSource>(
      () => !demoMode
          ? FirebaseHomeDataSource(sl<FirebaseFirestore>(), sl<FirebaseAuth>())
          : HomeRemoteDataSourceImpl(
              prefs: prefs, accountId: () => sessionManager.userPhone),
    );
    sl.registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(remoteDataSource: sl<HomeRemoteDataSource>()),
    );
    sl.registerFactory<HomeCubit>(
      () => HomeCubit(homeRepository: sl<HomeRepository>()),
    );

    // ----------------------------------------------------
    // 5. Chat & Camera Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<CameraRepository>(
      () => CameraRepositoryImpl(),
    );
    sl.registerFactory<CameraBloc>(
      () => CameraBloc(
        cameraRepository: sl<CameraRepository>(),
        permissionsService: sl<PermissionsService>(),
      ),
    );
    sl.registerFactory<ChatBloc>(
      () => ChatBloc(homeRepository: sl<HomeRepository>()),
    );

    // ----------------------------------------------------
    // 6. Status Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<StatusRemoteDataSource>(
      () => demoMode
          ? StatusRemoteDataSourceImpl()
          : FirebaseStatusDataSource(
              sl<FirebaseFirestore>(), sl<FirebaseAuth>()),
    );
    sl.registerLazySingleton<StatusRepository>(
      () => StatusRepositoryImpl(
        remoteDataSource: sl<StatusRemoteDataSource>(),
      ),
    );
    sl.registerFactory<StatusCubit>(
      () => StatusCubit(statusRepository: sl<StatusRepository>()),
    );

    // ----------------------------------------------------
    // 7. Calls Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<CallsRemoteDataSource>(
      () => CallsRemoteDataSourceImpl(seedDemo: demoMode),
    );
    sl.registerLazySingleton<CallsRepository>(
      () => CallsRepositoryImpl(
        remoteDataSource: sl<CallsRemoteDataSource>(),
      ),
    );
    sl.registerFactory<CallsCubit>(
      () => CallsCubit(callsRepository: sl<CallsRepository>()),
    );

    // ----------------------------------------------------
    // 8. Profile Feature
    // ----------------------------------------------------
    sl.registerLazySingleton<ProfileRepository>(
      () => demoMode
          ? ProfileRepositoryImpl(sessionManager: sl<SessionManager>())
          : FirebaseProfileRepository(sl<AuthRepository>(), sessionManager),
    );
    sl.registerFactory<ProfileCubit>(
      () => ProfileCubit(profileRepository: sl<ProfileRepository>()),
    );
  }
}
