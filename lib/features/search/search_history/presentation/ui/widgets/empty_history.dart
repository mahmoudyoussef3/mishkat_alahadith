import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

/// No past searches yet, drawn by [StateMessage].
class EmptyHistory extends StatelessWidget {
  const EmptyHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: StateMessage(
        icon: Icons.history_rounded,
        title: "لا يوجد سجل بحث بعد",
      ),
    );
  }
}
