import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import '../../../logic/ramadan_tasks_cubit.dart';
import 'ramadan_table_view.dart';

class FullscreenTableOverlay extends StatefulWidget {
  const FullscreenTableOverlay({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<RamadanTasksCubit>();
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: AppMotion.base,
        reverseTransitionDuration: AppMotion.base,
        pageBuilder:
            (ctx, animation, secondaryAnimation) => BlocProvider.value(
              value: cubit,
              child: const FullscreenTableOverlay(),
            ),
        transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.curve,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  State<FullscreenTableOverlay> createState() => _FullscreenTableOverlayState();
}

class _FullscreenTableOverlayState extends State<FullscreenTableOverlay> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
        body: SafeArea(
          child: Column(
            children: [
              _FullscreenControlBar(onClose: _close),
              Expanded(
                child: BlocBuilder<RamadanTasksCubit, RamadanTasksState>(
                  builder: (context, state) {
                    if (state is RamadanTasksLoaded) {
                      return RamadanTableView(
                        allTasks: state.allTasks,
                        todayDay: state.todayDay,
                        overallPercent: state.overallPercent,
                        isFullscreen: true,
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullscreenControlBar extends StatelessWidget {
  final VoidCallback onClose;

  const _FullscreenControlBar({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s1.w,
        vertical: AppSpacing.s1.h,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          AppIconButton(
            icon: Icons.close_fullscreen_rounded,
            tooltip: 'إغلاق العرض الكامل',
            onPressed: onClose,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'عرض الجدول الكامل',
                textAlign: TextAlign.center,
                style: TextStyles.titleLarge.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
          ),
          SizedBox(width: 44.r),
        ],
      ),
    );
  }
}
