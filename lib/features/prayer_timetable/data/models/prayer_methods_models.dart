import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `GET /api/prayer-times/methods`.
class PrayerTimesMethodsModel {
  final String defaultMethod;
  final String defaultMadhab;
  final List<CalculationMethodModel> methods;
  final List<String> madhabs;
  final HighLatitudeRulesModel highLatitudeRules;

  const PrayerTimesMethodsModel({
    required this.defaultMethod,
    required this.defaultMadhab,
    required this.methods,
    required this.madhabs,
    required this.highLatitudeRules,
  });

  factory PrayerTimesMethodsModel.fromJson(Map<String, dynamic> json) =>
      PrayerTimesMethodsModel(
        defaultMethod: json.stringOr('default_method', 'MuslimWorldLeague'),
        defaultMadhab: json.stringOr('default_madhab', 'Shafi'),
        methods: [
          for (final method in json.objects('methods'))
            if (CalculationMethodModel.tryFromJson(method) case final model?)
              model,
        ],
        madhabs: json.strings('madhabs'),
        highLatitudeRules: HighLatitudeRulesModel.fromJson(
          json.objectOrNull('high_latitude_rules') ?? const {},
        ),
      );
}

/// `GET /api/prayer-methods`: the same methods keyed by name, with their
/// descriptions.
class PrayerMethodDescriptionsModel {
  final Map<String, CalculationMethodModel> methods;

  const PrayerMethodDescriptionsModel(this.methods);

  factory PrayerMethodDescriptionsModel.fromJson(Map<String, dynamic> json) {
    final methods = json.objectOrNull('methods') ?? const {};
    return PrayerMethodDescriptionsModel({
      for (final MapEntry(:key, :value) in methods.entries)
        if (value is Map<String, dynamic>)
          if (CalculationMethodModel.tryFromJson(value, key: key)
              case final model?)
            key: model,
    });
  }
}

class CalculationMethodModel {
  final String key;
  final String name;
  final String? description;
  final String? fajrAngle;
  final String? ishaAngle;
  final String? ishaDescription;
  final String? maghribAngle;
  final String? adjustments;
  final String? notes;
  final String? asrCalculation;
  final List<String> aliases;

  const CalculationMethodModel({
    required this.key,
    required this.name,
    this.description,
    this.fajrAngle,
    this.ishaAngle,
    this.ishaDescription,
    this.maghribAngle,
    this.adjustments,
    this.notes,
    this.asrCalculation,
    this.aliases = const [],
  });

  /// [key] names the method when the entry itself does not (the
  /// `/prayer-methods` map); null when neither does.
  static CalculationMethodModel? tryFromJson(
    Map<String, dynamic> json, {
    String? key,
  }) {
    final methodKey = json.stringOrNull('key') ?? key;
    if (methodKey == null || methodKey.isEmpty) return null;
    return CalculationMethodModel(
      key: methodKey,
      name: json.stringOr('name', methodKey),
      description: json.stringOrNull('description'),
      fajrAngle: json.stringOrNull('fajr_angle'),
      ishaAngle: json.stringOrNull('isha_angle'),
      ishaDescription: json.stringOrNull('isha_description'),
      maghribAngle: json.stringOrNull('maghrib_angle'),
      adjustments: json.stringOrNull('adjustments'),
      notes: json.stringOrNull('notes'),
      asrCalculation: json.stringOrNull('asr_calculation'),
      aliases: json.strings('aliases'),
    );
  }
}

class HighLatitudeRulesModel {
  final String defaultRule;
  final List<String> options;
  final String note;

  const HighLatitudeRulesModel({
    required this.defaultRule,
    required this.options,
    required this.note,
  });

  factory HighLatitudeRulesModel.fromJson(Map<String, dynamic> json) =>
      HighLatitudeRulesModel(
        defaultRule: json.stringOr('default'),
        options: json.strings('options'),
        note: json.stringOr('note'),
      );
}
