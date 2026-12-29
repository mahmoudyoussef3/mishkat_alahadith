import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mishkat_almasabih/core/widgets/segmented_tabs.dart';

enum PresentationMode { card, table }

class PresentationModeToggle extends StatelessWidget {
  final PresentationMode mode;
  final ValueChanged<PresentationMode> onChanged;

  const PresentationModeToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  static const _modes = [PresentationMode.table, PresentationMode.card];
  static const _labels = ['جدول', 'بطاقات'];

  @override
  Widget build(BuildContext context) {
    return SegmentedTabs(
      labels: _labels,
      selectedIndex: _modes.indexOf(mode),
      onChanged: (i) {
        final selected = _modes[i];
        if (mode != selected) {
          HapticFeedback.selectionClick();
          onChanged(selected);
        }
      },
    );
  }
}
