import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

/// A hairline rule between sections.
Widget buildIslamicSeparator() {
  return Divider(height: 1, thickness: 1, color: ColorsManager.border);
}
