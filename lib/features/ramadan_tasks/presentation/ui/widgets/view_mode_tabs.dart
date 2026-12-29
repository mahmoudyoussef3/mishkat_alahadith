import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/segmented_tabs.dart';
import '../../logic/ramadan_tasks_cubit.dart';

class ViewModeTabs extends StatelessWidget {
  final ViewMode viewMode;
  final ValueChanged<ViewMode> onChange;

  const ViewModeTabs({
    super.key,
    required this.viewMode,
    required this.onChange,
  });

  static const _modes = [ViewMode.today, ViewMode.history, ViewMode.all];
  static const _labels = ['اليوم', 'السجل', 'الكل'];

  @override
  Widget build(BuildContext context) {
    return SegmentedTabs(
      labels: _labels,
      selectedIndex: _modes.indexOf(viewMode),
      onChanged: (i) => onChange(_modes[i]),
    );
  }
}
