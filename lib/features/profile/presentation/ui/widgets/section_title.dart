import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A section title inside a page ("رؤيتنا").
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(title, style: TextStyles.sectionTitle),
    );
  }
}
