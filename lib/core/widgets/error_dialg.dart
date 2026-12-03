import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

/// An inline failure message with an optional retry, drawn as the shared
/// [StateMessage] error view.
class ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback? onRetry;

  const ErrorState({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    return StateMessage(
      icon: Icons.cloud_off_rounded,
      title: 'تنبيه',
      subtitle: error,
      tone: StateTone.error,
      actionLabel: onRetry == null ? null : 'إعادة المحاولة',
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
    );
  }
}
