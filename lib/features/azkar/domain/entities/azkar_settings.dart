/// How large the Arabic text is drawn, as a multiple of its designed size.
enum AzkarFontScale {
  small(0.88),
  medium(1.0),
  large(1.14),
  extraLarge(1.3);

  const AzkarFontScale(this.factor);

  final double factor;
}

/// How the reader likes to read and count.
class AzkarSettings {
  final AzkarFontScale fontScale;

  /// A light vibration with every count, and a stronger one on finishing.
  final bool hapticFeedback;

  /// Moves on to the next zikr once one is finished.
  final bool autoAdvance;

  const AzkarSettings({
    required this.fontScale,
    required this.hapticFeedback,
    required this.autoAdvance,
  });

  static const defaults = AzkarSettings(
    fontScale: AzkarFontScale.medium,
    hapticFeedback: true,
    autoAdvance: true,
  );

  AzkarSettings copyWith({
    AzkarFontScale? fontScale,
    bool? hapticFeedback,
    bool? autoAdvance,
  }) => AzkarSettings(
    fontScale: fontScale ?? this.fontScale,
    hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    autoAdvance: autoAdvance ?? this.autoAdvance,
  );

  @override
  bool operator ==(Object other) =>
      other is AzkarSettings &&
      other.fontScale == fontScale &&
      other.hapticFeedback == hapticFeedback &&
      other.autoAdvance == autoAdvance;

  @override
  int get hashCode => Object.hash(fontScale, hapticFeedback, autoAdvance);
}
