import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_palette.dart';
import 'mishkat_tokens.dart';

class AppTheme {
  AppTheme._();

  static const String _fontFamily = AppFonts.ui;

  static const double radiusSm = AppRadius.sm;
  static const double radiusMd = AppRadius.md;
  static const double radiusLg = AppRadius.lg;

  /// Extra rounding for sheets and dialogs.
  static const double radiusXl = 20;

  static ThemeData get lightTheme => _build(AppPalette.light);

  static ThemeData get darkTheme => _build(AppPalette.dark);

  /// Transparent system bars whose icons contrast with the page background.
  static SystemUiOverlayStyle systemBarsStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(AppPalette palette) {
    final isDark = palette.isDark;
    final onError = isDark ? palette.primaryBackground : Colors.white;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primaryPurple,
      brightness: palette.brightness,
    ).copyWith(
      primary: palette.primaryPurple,
      onPrimary: Colors.white,
      primaryContainer: palette.primarySoft,
      onPrimaryContainer: palette.darkPurpleText,
      secondary: palette.primaryGold,
      onSecondary: isDark ? const Color(0xFF261A00) : Colors.white,
      secondaryContainer: palette.goldSoft,
      onSecondaryContainer: isDark ? palette.primaryGold : palette.goldInk,
      surface: palette.cardBackground,
      onSurface: palette.primaryText,
      onSurfaceVariant: palette.secondaryText,
      // Ordered lightest → darkest in light mode and darkest → lightest in
      // dark mode, as Material 3 expects.
      surfaceContainerLowest:
          isDark ? palette.primaryBackground : palette.elevatedSurface,
      surfaceContainerLow:
          isDark ? palette.secondaryBackground : palette.cardBackground,
      surfaceContainer: isDark ? palette.cardBackground : palette.offWhite,
      surfaceContainerHigh:
          isDark ? palette.elevatedSurface : palette.lightGray,
      surfaceContainerHighest: isDark ? palette.lightGray : palette.mediumGray,
      surfaceTint: Colors.transparent,
      outline: palette.gray,
      outlineVariant: palette.mediumGray,
      error: palette.error,
      onError: onError,
      inverseSurface: isDark ? palette.darkGray : palette.primaryText,
      onInverseSurface:
          isDark ? palette.secondaryBackground : palette.cardBackground,
      inversePrimary:
          isDark ? AppPalette.light.purpleText : AppPalette.dark.purpleText,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );
    const buttonText = TextStyle(
      fontFamily: _fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );

    return ThemeData(
      fontFamily: _fontFamily,
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: colorScheme,
      textTheme: _textTheme(palette),
      scaffoldBackgroundColor: palette.secondaryBackground,
      canvasColor: palette.secondaryBackground,
      cardColor: palette.cardBackground,
      dividerColor: palette.mediumGray,
      hintColor: palette.gray,
      disabledColor: palette.disabledText,
      iconTheme: IconThemeData(color: palette.darkGray, size: AppSizes.icon),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.secondaryBackground,
        foregroundColor: palette.primaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        // No titleTextStyle here: AppBar then styles its title with
        // textTheme.titleLarge in its own foregroundColor.
      ),
      cardTheme: CardThemeData(
        color: palette.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: palette.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primaryPurple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: palette.lightGray,
          disabledForegroundColor: palette.disabledText,
          elevation: 0,
          minimumSize: const Size(64, AppSizes.button),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primaryPurple,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, AppSizes.button),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.purpleText,
          side: BorderSide(color: palette.border),
          backgroundColor: palette.cardBackground,
          minimumSize: const Size(64, AppSizes.button),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.purpleText,
          shape: buttonShape,
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: palette.darkGray),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.cardBackground,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          fontFamily: _fontFamily,
          color: palette.gray,
          fontSize: 15,
        ),
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          color: palette.secondaryText,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: _fontFamily,
          color: palette.purpleText,
        ),
        prefixIconColor: palette.gray,
        suffixIconColor: palette.gray,
        errorStyle: TextStyle(fontFamily: _fontFamily, color: palette.error),
        border: _fieldBorder(palette.border),
        enabledBorder: _fieldBorder(palette.border),
        disabledBorder: _fieldBorder(palette.lightGray),
        focusedBorder: _fieldBorder(palette.focus, width: 2),
        errorBorder: _fieldBorder(palette.error),
        focusedErrorBorder: _fieldBorder(palette.error, width: 2),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.primaryPurple,
        selectionColor: palette.primaryPurple.withValues(alpha: 0.28),
        selectionHandleColor: palette.primaryPurple,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.cardBackground,
        selectedColor: palette.primarySoft,
        disabledColor: palette.lightGray,
        side: BorderSide(color: palette.border),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: palette.primaryText,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: palette.purpleText,
        ),
        checkmarkColor: palette.purpleText,
        iconTheme: IconThemeData(color: palette.purpleText, size: 18),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXl),
        ),
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 20,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: palette.primaryText,
        ),
        contentTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 15,
          height: 1.6,
          color: palette.secondaryText,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.elevatedSurface,
        modalBackgroundColor: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: palette.border,
        dragHandleSize: const Size(36, 4),
        modalBarrierColor: palette.scrim,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusXl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        // An ink surface in light mode; one step above the sheets in dark.
        backgroundColor: isDark ? palette.lightGray : palette.primaryText,
        contentTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          height: 1.5,
          fontWeight: FontWeight.w500,
          color: isDark ? palette.primaryText : palette.secondaryBackground,
        ),
        actionTextColor:
            isDark ? palette.purpleText : AppPalette.dark.purpleText,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          0,
          AppSpacing.s4,
          AppSpacing.s4,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: palette.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: palette.border),
        ),
        textStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          color: palette.primaryText,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? palette.elevatedSurface : palette.primaryText,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        textStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          color: isDark ? palette.primaryText : palette.cardBackground,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: palette.secondaryBackground,
        surfaceTintColor: Colors.transparent,
        scrimColor: palette.scrim,
        shape: const RoundedRectangleBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.cardBackground,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: palette.primarySoft,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.icon,
            color:
                states.contains(WidgetState.selected)
                    ? palette.purpleText
                    : palette.secondaryText,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? palette.purpleText : palette.secondaryText,
          );
        }),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.darkGray,
        textColor: palette.primaryText,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: palette.primaryText,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 13,
          color: palette.secondaryText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primaryPurple,
        linearTrackColor: palette.lightGray,
        linearMinHeight: 4,
        circularTrackColor: Colors.transparent,
        refreshBackgroundColor: palette.elevatedSurface,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? Colors.white
                  : palette.gray,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.primaryPurple
                  : palette.lightGray,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? Colors.transparent
                  : palette.mediumGray,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.primaryPurple
                  : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: BorderSide(color: palette.gray, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? palette.primaryPurple
                  : palette.gray,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: palette.purpleText,
        unselectedLabelColor: palette.secondaryText,
        indicatorColor: palette.primaryPurple,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: palette.error,
        textColor: onError,
      ),
    );
  }

  /// Almarai for interface text, on the design system's scale
  /// (display 28, title 20, heading 17, body 15, label 14, caption 12).
  /// Letter spacing is zeroed because any spacing pulls apart joined Arabic
  /// letters; line heights leave room for dots and marks.
  static TextTheme _textTheme(AppPalette palette) {
    TextStyle style(
      double size,
      FontWeight weight,
      double height, [
      Color? color,
    ]) => TextStyle(
      fontFamily: _fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
      color: color ?? palette.primaryText,
    );

    return TextTheme(
      displayLarge: style(32, FontWeight.w700, 1.3),
      displayMedium: style(28, FontWeight.w700, 1.3),
      displaySmall: style(24, FontWeight.w700, 1.35),
      headlineLarge: style(22, FontWeight.w700, 1.35),
      headlineMedium: style(20, FontWeight.w700, 1.4),
      headlineSmall: style(18, FontWeight.w600, 1.4),
      titleLarge: style(17, FontWeight.w600, 1.5),
      titleMedium: style(15, FontWeight.w600, 1.5),
      titleSmall: style(14, FontWeight.w600, 1.45),
      bodyLarge: style(16, FontWeight.w400, 1.6),
      bodyMedium: style(15, FontWeight.w400, 1.6),
      bodySmall: style(12, FontWeight.w500, 1.5, palette.gray),
      labelLarge: style(14, FontWeight.w600, 1.45),
      labelMedium: style(12, FontWeight.w600, 1.5),
      labelSmall: style(12, FontWeight.w500, 1.5, palette.secondaryText),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: color, width: width),
      );
}
