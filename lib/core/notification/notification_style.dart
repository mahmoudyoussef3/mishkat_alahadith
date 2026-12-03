import 'dart:ui';

/// What every notification the app posts shares in looks.
abstract final class NotificationStyle {
  /// The design system's indigo (`primary`), which the prayer notifications
  /// are tinted with natively. A constant because notifications are posted
  /// outside any widget tree; keep it in step with AppPalette.light.
  static const Color accent = Color(0xFF3B2F7A);
}
