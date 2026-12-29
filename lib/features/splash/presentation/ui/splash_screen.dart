import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/theming/splash_decorations.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/core/widgets/welcome_artwork.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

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
    // The splash always shows the night header surface, whatever the theme.
    final palette = AppPalette.light;
    final gold = palette.goldBright;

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
                    horizontal: AppSpacing.s6,
                    vertical: AppSpacing.s5,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Keep the original niche height above the title.
                      Image.asset(
                        WelcomeArtwork.logoAsset,
                        width: 72,
                        height: 72 * 36 / 28,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: AppSpacing.s6),
                      Semantics(
                        header: true,
                        child: Text(
                          mishkatAppName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.ui,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: palette.onHeader,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'القرآن والسنة وأدوات العبادة اليومية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.ui,
                          fontSize: 15,
                          color: palette.onHeaderMuted,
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
                          backgroundColor: palette.onHeaderMuted.withValues(
                            alpha: 0.24,
                          ),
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
