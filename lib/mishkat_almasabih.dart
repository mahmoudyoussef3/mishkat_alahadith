import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/deep_links/deep_link_router.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/deep_linker_helper.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/logic/session_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_audio/azkar_audio_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/downloads/surah_downloads_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reciter_photos/reciter_photos_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/wird_progress_cubit.dart';
import 'package:mishkat_almasabih/features/mini_player/presentation/logic/mini_player_placement_cubit.dart';
import 'package:mishkat_almasabih/features/mini_player/presentation/ui/mini_player_host.dart';
import 'package:mishkat_almasabih/features/mini_player/presentation/ui/mini_player_navigator_observer.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/recitation/quran_recitation_cubit.dart';
import 'package:mishkat_almasabih/features/theme/domain/entities/app_theme_mode.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/logic/hadith_font_scale_cubit.dart';
import 'package:mishkat_almasabih/features/read_aloud/presentation/logic/read_aloud_cubit.dart';
import 'package:mishkat_almasabih/features/read_aloud/presentation/logic/read_aloud_settings_cubit.dart';
import 'package:mishkat_almasabih/features/theme/presentation/logic/theme_cubit.dart';
import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';

class MishkatAlmasabih extends StatefulWidget {
  final AppRouter appRouter;
  final bool isFirstTime;
  final NavigatorObserver analytics;

  const MishkatAlmasabih({
    super.key,
    required this.appRouter,
    required this.isFirstTime,
    required this.analytics,
  });

  @override
  State<MishkatAlmasabih> createState() => _MishkatAlmasabihState();
}

class _MishkatAlmasabihState extends State<MishkatAlmasabih> {
  final DeepLinkHandler _deepLinkHandler = DeepLinkHandler();

  late final String _startScreen;

  @override
  void initState() {
    super.initState();

    _startScreen =
        widget.isFirstTime ? Routes.onBoardingScreen : Routes.splashScreen;

    log("Start screen: $_startScreen");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deepLinkHandler.init((uri) async {
        if (kDebugMode) debugPrint('Received deep link: $uri');
        await DeepLinkRouter.handle(uri);
      });
    });
  }

  @override
  void dispose() {
    _deepLinkHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SessionCubit>()..checkSession()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<HadithFontScaleCubit>()),
        // App-wide: the device has one speech engine, and the settings
        // sheet opens above any screen.
        BlocProvider.value(value: getIt<ReadAloudCubit>()),
        BlocProvider.value(value: getIt<ReadAloudSettingsCubit>()),
        // App-wide: the app has one player, which plays on from screen to
        // screen, shown on the mini player over them.
        BlocProvider.value(value: getIt<QuranRecitationCubit>()),
        BlocProvider.value(value: getIt<AzkarAudioCubit>()),
        // The Quran hub's listening, shown on the same mini player.
        BlocProvider.value(value: getIt<QuranListenCubit>()..init()),
        // Surahs saved to listen to offline, downloading from any screen.
        BlocProvider.value(value: getIt<SurahDownloadsCubit>()),
        // The reciters' portraits, drawn by every reciter avatar.
        BlocProvider.value(value: getIt<ReciterPhotosCubit>()),
        // Counts listening to the Quran from launch, wherever the reader is.
        BlocProvider.value(value: getIt<WirdProgressCubit>()..start()),
        BlocProvider.value(value: getIt<MiniPlayerPlacementCubit>()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<ThemeCubit, AppThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp(
                title: mishkatAppName,
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                navigatorObservers: [
                  widget.analytics,
                  getIt<MiniPlayerNavigatorObserver>(),
                ],
                navigatorKey: navigatorKey,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode.isDark ? ThemeMode.dark : ThemeMode.light,
                // Paints the theme background behind every route, so system
                // bar areas outside a screen's SafeArea are never black, and
                // gives the system bars icons that contrast with it. App bars
                // drawn under the status bar override this with their own.
                // The mini player is stacked over every route, so what plays
                // goes with the listener from screen to screen.
                builder:
                    (context, child) => AppPaletteScope(
                      child: AnnotatedRegion<SystemUiOverlayStyle>(
                        value: AppTheme.systemBarsStyle(
                          Theme.of(context).brightness,
                        ),
                        child: ColoredBox(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          child: MiniPlayerHost(
                            navigatorKey: navigatorKey,
                            child: child!,
                          ),
                        ),
                      ),
                    ),

                initialRoute: _startScreen,

                onGenerateRoute: widget.appRouter.generateRoute,

                onUnknownRoute: (settings) {
                  log("❌ Unknown route: ${settings.name}");
                  return MaterialPageRoute(
                    builder:
                        (_) => const Scaffold(
                          body: Center(child: Text('Route not found')),
                        ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
