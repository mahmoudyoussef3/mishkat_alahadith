import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

/// "No results" view for a sliver list, drawn by [StateMessage].
class EmptySliverState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final IconData icon;

  const EmptySliverState({
    super.key,
    this.title = 'لا توجد نتائج',
    this.subtitle = 'حاول تغيير كلمات البحث أو إزالة الفلاتر لعرض المزيد.',
    this.buttonText,
    this.onButtonPressed,
    this.icon = Icons.search_off,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: EmptyState(
        title: title,
        subtitle: subtitle,
        buttonText: buttonText,
        onButtonPressed: onButtonPressed,
        icon: icon,
      ),
    );
  }
}

/// "No results" view, drawn by [StateMessage] in its neutral tone. The
/// button shows only when [onButtonPressed] is set.
class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final IconData icon;

  const EmptyState({
    super.key,
    this.title = 'لا توجد نتائج',
    this.subtitle = 'حاول تغيير كلمات البحث أو إزالة الفلاتر لعرض المزيد.',
    this.buttonText,
    this.onButtonPressed,
    this.icon = Icons.search_off,
  });

  @override
  Widget build(BuildContext context) {
    final onButtonPressed = this.onButtonPressed;
    return StateMessage(
      icon: icon,
      title: title,
      subtitle: subtitle,
      actionLabel:
          onButtonPressed == null ? null : buttonText ?? 'إعادة المحاولة',
      onAction: onButtonPressed,
    );
  }
}
