import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/theming/splash_decorations.dart';
import 'package:mishkat_almasabih/core/widgets/welcome_artwork.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(
      SplashDecorations.navigationDelay,
      _replaceWithHome,
    );
  }

  void _replaceWithHome() {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      navigator.pushReplacementNamed(Routes.homeScreen);
      return;
    }
    // Already on its way out (e.g. a hadith link reset the stack).
    if (!route.isActive) return;

    // Something opened over the splash (a hadith link, a widget tap). Put
    // Home in the splash's place beneath it; pushReplacementNamed would
    // replace that screen instead.
    final home = navigator.widget.onGenerateRoute?.call(
      const RouteSettings(name: Routes.homeScreen),
    );
    if (home != null) navigator.replace(oldRoute: route, newRoute: home);
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = AppPalette.light.goldBright;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBarsStyle(Brightness.dark),
      child: Scaffold(
        body: WelcomeArtwork(
          child: SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF5E5),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: gold, width: 2),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            WelcomeArtwork.logoAsset,
                            width: 76,
                            height: 76,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        header: true,
                        child: const Text(
                          'مشكاة الأحاديث',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFF8EF),
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'القرآن والسنة وأدوات العبادة اليومية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Almarai',
                          fontSize: 15,
                          color: Color(0xFFE2D7EB),
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: 44,
                        child: LinearProgressIndicator(
                          semanticsLabel: 'جارٍ فتح التطبيق',
                          value:
                              MediaQuery.disableAnimationsOf(context)
                                  ? 1
                                  : null,
                          minHeight: 3,
                          color: gold,
                          backgroundColor: const Color(0xFF514063),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
