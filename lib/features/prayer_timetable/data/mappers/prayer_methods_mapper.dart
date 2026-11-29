import '../../domain/entities/prayer_methods_catalogue.dart';
import '../models/prayer_methods_models.dart';

extension PrayerTimesMethodsModelMapper on PrayerTimesMethodsModel {
  /// The catalogue, with what `/prayer-times/methods` leaves out filled in
  /// from [descriptions] (`/prayer-methods`), and any method only the
  /// latter lists added after the rest.
  ///
  /// The madhabs appear in the methods list as entries of their own (they
  /// describe the asr shadow rule); they are offered as madhabs, not as
  /// methods.
  PrayerMethodsCatalogue toEntity({
    PrayerMethodDescriptionsModel? descriptions,
  }) {
    final extra = descriptions?.methods ?? const {};
    final madhabKeys = madhabs.toSet();
    final listed = {for (final method in methods) method.key: method};

    final merged = <CalculationMethod>[
      for (final method in methods)
        if (!madhabKeys.contains(method.key))
          method.mergedWith(extra[method.key]).toEntity(),
      for (final method in extra.values)
        if (!listed.containsKey(method.key) && !madhabKeys.contains(method.key))
          method.toEntity(),
    ];

    return PrayerMethodsCatalogue(
      defaultMethod: defaultMethod,
      defaultMadhab: defaultMadhab,
      methods: merged,
      madhabs: [
        for (final madhab in madhabs)
          MadhabOption(
            key: madhab,
            asrRule:
                listed[madhab]?.asrCalculation ?? extra[madhab]?.asrCalculation,
          ),
      ],
      highLatitudeRules: HighLatitudeRules(
        defaultRule: highLatitudeRules.defaultRule,
        options: highLatitudeRules.options,
        note: highLatitudeRules.note,
      ),
    );
  }
}

extension CalculationMethodModelMapper on CalculationMethodModel {
  /// This entry with its missing fields taken from [other].
  CalculationMethodModel mergedWith(CalculationMethodModel? other) {
    if (other == null) return this;
    String? pick(String? mine, String? theirs) =>
        (mine == null || mine.isEmpty) ? theirs : mine;
    return CalculationMethodModel(
      key: key,
      name: name,
      description: pick(description, other.description),
      fajrAngle: pick(fajrAngle, other.fajrAngle),
      ishaAngle: pick(ishaAngle, other.ishaAngle),
      ishaDescription: pick(ishaDescription, other.ishaDescription),
      maghribAngle: pick(maghribAngle, other.maghribAngle),
      adjustments: pick(adjustments, other.adjustments),
      notes: pick(notes, other.notes),
      asrCalculation: pick(asrCalculation, other.asrCalculation),
      aliases: aliases.isEmpty ? other.aliases : aliases,
    );
  }

  CalculationMethod toEntity() => CalculationMethod(
    key: key,
    name: name,
    description: description ?? '',
    fajrAngle: fajrAngle,
    ishaAngle: ishaAngle,
    ishaDescription: ishaDescription,
    maghribAngle: maghribAngle,
    adjustments: adjustments,
    notes: notes,
    aliases: aliases,
  );
}
