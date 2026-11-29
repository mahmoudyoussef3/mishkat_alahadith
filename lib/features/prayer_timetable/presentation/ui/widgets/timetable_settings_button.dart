import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_navigation.dart';

/// The header button that opens the timetable settings; [onSaved] runs
/// when new settings were kept.
class TimetableSettingsButton extends StatelessWidget {
  const TimetableSettingsButton({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: Icons.tune_rounded,
    tooltip: 'إعدادات الحساب',
    onPressed: () async {
      final saved = await openTimetableSettings(context);
      if (saved && context.mounted) onSaved();
    },
  );
}
