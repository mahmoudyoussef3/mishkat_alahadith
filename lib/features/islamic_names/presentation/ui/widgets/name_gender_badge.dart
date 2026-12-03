import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';

/// «ذكر», «أنثى» or «للجنسين», told apart by word and icon.
class NameGenderBadge extends StatelessWidget {
  const NameGenderBadge({super.key, required this.gender});

  final NameGender gender;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = NameLabels.genderColors(
      gender,
      AppPaletteOverride.of(context),
    );
    return UmmahChip(
      label: NameLabels.gender(gender),
      icon: switch (gender) {
        NameGender.male => Icons.male_rounded,
        NameGender.female => Icons.female_rounded,
        NameGender.unisex => Icons.people_alt_outlined,
      },
      background: background,
      foreground: foreground,
    );
  }
}
