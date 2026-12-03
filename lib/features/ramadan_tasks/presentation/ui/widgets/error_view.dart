import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import '../../logic/ramadan_tasks_cubit.dart';

class RamadanErrorView extends StatelessWidget {
  final String message;

  const RamadanErrorView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StateMessage(
        icon: Icons.error_outline_rounded,
        title: 'حدث خطأ',
        subtitle: message,
        actionLabel: 'إعادة المحاولة',
        actionIcon: Icons.refresh_rounded,
        onAction: () => context.read<RamadanTasksCubit>().init(),
        tone: StateTone.error,
      ),
    );
  }
}
