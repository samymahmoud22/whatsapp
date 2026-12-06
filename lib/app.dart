import 'package:clone_whatsapp_round34/generated/l10n.dart';
import 'package:clone_whatsapp_round34/src/core/di/service_locator.dart';
import 'package:clone_whatsapp_round34/src/core/localization/language_cubit.dart';
import 'package:clone_whatsapp_round34/src/core/routes/routes.dart';
import 'package:clone_whatsapp_round34/src/core/services/session_manager.dart';
import 'package:clone_whatsapp_round34/src/core/theme/theme.dart';
import 'package:clone_whatsapp_round34/src/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/calls/presentation/bloc/calls_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/home/presentation/bloc/home_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:clone_whatsapp_round34/src/features/status/presentation/bloc/status_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'src/core/config/config.dart';
import 'src/core/config/backend_config.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = sl.isRegistered<SessionManager>()
        ? sl<SessionManager>().isLoggedIn
        : false;

    return ScreenUtilInit(
      designSize: const Size(411.4, 914.3),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, ch) => DismissKeyboard(
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<LanguageCubit>()),
            BlocProvider(create: (_) => sl<ThemeCubit>()),
            BlocProvider(create: (_) => sl<AuthCubit>()..checkAuthStatus()),
            BlocProvider(create: (_) => sl<HomeCubit>()),
            BlocProvider(create: (_) => sl<StatusCubit>()),
            BlocProvider(create: (_) => sl<CallsCubit>()),
            BlocProvider(create: (_) => sl<ProfileCubit>()..loadProfile()),
          ],
          child: BlocBuilder<LanguageCubit, Locale>(
            builder: (context, locale) {
              return BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  return MaterialApp(
                    title: 'WhatsApp Clone',
                    builder: (context, child) => BackendConfig.demoMode
                        ? Banner(
                            message: 'DEMO · 123456',
                            location: BannerLocation.topEnd,
                            child: child!)
                        : child!,
                    localizationsDelegates: const [
                      S.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    supportedLocales: S.delegate.supportedLocales,
                    locale: locale,
                    debugShowCheckedModeBanner: false,
                    initialRoute:
                        isLoggedIn ? RoutesName.home : RoutesName.initial,
                    onGenerateRoute: AppRoute.generate,
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: themeMode,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
