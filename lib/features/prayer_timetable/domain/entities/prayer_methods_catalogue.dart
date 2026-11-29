/// A calculation method the server accepts as `method`.
class CalculationMethod {
  final String key;
  final String name;
  final String description;
  final String? fajrAngle;
  final String? ishaAngle;

  /// For methods that time isha by minutes after maghrib instead of an angle.
  final String? ishaDescription;
  final String? maghribAngle;
  final String? adjustments;
  final String? notes;
  final List<String> aliases;

  const CalculationMethod({
    required this.key,
    required this.name,
    required this.description,
    this.fajrAngle,
    this.ishaAngle,
    this.ishaDescription,
    this.maghribAngle,
    this.adjustments,
    this.notes,
    this.aliases = const [],
  });
}

/// A madhab the server accepts as `madhab`, with how it times asr.
class MadhabOption {
  final String key;

  /// The shadow rule ("Shadow length = 2x object length"), when known.
  final String? asrRule;

  const MadhabOption({required this.key, this.asrRule});
}

/// The twilight rules for locations far from the equator.
class HighLatitudeRules {
  /// What the server uses when none is given.
  final String defaultRule;
  final List<String> options;
  final String note;

  const HighLatitudeRules({
    required this.defaultRule,
    required this.options,
    required this.note,
  });
}

/// Everything the settings sheet offers.
class PrayerMethodsCatalogue {
  final String defaultMethod;
  final String defaultMadhab;
  final List<CalculationMethod> methods;
  final List<MadhabOption> madhabs;
  final HighLatitudeRules highLatitudeRules;

  const PrayerMethodsCatalogue({
    required this.defaultMethod,
    required this.defaultMadhab,
    required this.methods,
    required this.madhabs,
    required this.highLatitudeRules,
  });

  CalculationMethod? methodOf(String key) {
    for (final method in methods) {
      if (method.key == key) return method;
    }
    return null;
  }
}
