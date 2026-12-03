import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import '../../logic/ramadan_tasks_cubit.dart';

class RamadanEmptyState extends StatelessWidget {
  final ViewMode viewMode;

  const RamadanEmptyState({super.key, required this.viewMode});

  @override
  Widget build(BuildContext context) {
    final (icon, message, subtitle) = switch (viewMode) {
      ViewMode.today => (
        Icons.task_alt_rounded,
        'لا توجد مهام لليوم',
        'اضغط + لإضافة مهمة جديدة',
      ),
      ViewMode.history => (
        Icons.history_rounded,
        'لا توجد مهام مسجّلة',
        'لهذا اليوم',
      ),
      ViewMode.all => (
        Icons.playlist_add_rounded,
        'لم تُضف أي مهام بعد',
        'اضغط + لتبدأ',
      ),
    };

    return Center(
      child: StateMessage(icon: icon, title: message, subtitle: subtitle),
    );
  }
}
