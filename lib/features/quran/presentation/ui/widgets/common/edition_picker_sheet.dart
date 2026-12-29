import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/search_bar_widget.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_edition.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_editions/quran_editions_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_cloud_labels.dart';

import 'quran_sheet.dart';

/// The editions of [type] to choose from, [selectedId] ticked. Resolves to
/// the edition picked, or null when dismissed.
Future<QuranEdition?> showEditionPickerSheet(
  BuildContext context, {
  required QuranEditionType type,
  required String? selectedId,
}) {
  return showQuranSheet<QuranEdition>(
    context: context,
    initialChildSize: 0.7,
    builder:
        (context, controller) => BlocProvider(
          create: (_) => getIt<QuranEditionsCubit>()..load(type),
          child: _EditionPicker(
            controller: controller,
            type: type,
            selectedId: selectedId,
          ),
        ),
  );
}

/// Shows the editions of [type], hands what the reader picked to [apply],
/// and tells them if it could not be kept for next time. Does nothing when
/// the sheet is dismissed.
Future<void> pickEdition(
  BuildContext context, {
  required QuranEditionType type,
  required String? selectedId,
  required Future<bool> Function(QuranEdition edition) apply,
}) async {
  final picked = await showEditionPickerSheet(
    context,
    type: type,
    selectedId: selectedId,
  );
  if (picked == null || !context.mounted) return;
  final saved = await apply(picked);
  if (!saved && context.mounted) {
    showErrorSnackbar(context, 'تعذر حفظ اختيارك لمرة قادمة');
  }
}

class _EditionPicker extends StatelessWidget {
  /// Lists longer than this get a filter field.
  static const int _filterThreshold = 12;

  final ScrollController controller;
  final QuranEditionType type;
  final String? selectedId;

  const _EditionPicker({
    required this.controller,
    required this.type,
    required this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranEditionsCubit, QuranEditionsState>(
      builder: (context, state) {
        final header = [
          const QuranSheetHandle(),
          QuranSheetHeader(
            title: editionPickerTitle(type),
            subtitle: switch (type) {
              QuranEditionType.recitation =>
                'تُبثّ التلاوة من الإنترنت، آيةً آية',
              QuranEditionType.tafsir => 'يظهر التفسير مع كل آية تختارها',
            },
          ),
          SizedBox(height: 16.h),
        ];
        return switch (state) {
          QuranEditionsLoading() => ListView(
            controller: controller,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: [
              ...header,
              for (var i = 0; i < 5; i++)
                Container(
                  height: 48.h,
                  margin: EdgeInsets.only(bottom: 8.h),
                  decoration: BoxDecoration(
                    color: AppPaletteOverride.of(context).shimmerBase,
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                ),
            ],
          ),
          QuranEditionsFailure(:final message) => ListView(
            controller: controller,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: [
              ...header,
              StateMessage.error(
                message: message,
                onRetry: () => context.read<QuranEditionsCubit>().load(type),
              ),
            ],
          ),
          QuranEditionsLoaded(:final editions, :final visible, :final query) =>
            ListView(
              controller: controller,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              children: [
                ...header,
                if (editions.length > _filterThreshold) ...[
                  _FilterField(
                    onChanged: context.read<QuranEditionsCubit>().filter,
                  ),
                  SizedBox(height: 12.h),
                ],
                if (visible.isEmpty)
                  StateMessage(
                    icon: Icons.search_off_rounded,
                    title: 'لا توجد نتائج',
                    subtitle: 'لا يوجد ما يطابق «${query.trim()}»',
                  ),
                for (final edition in visible)
                  _EditionTile(
                    title: edition.name,
                    selected: edition.identifier == selectedId,
                    onTap: () => Navigator.of(context).pop(edition),
                  ),
              ],
            ),
        };
      },
    );
  }
}

class _FilterField extends StatefulWidget {
  final ValueChanged<String> onChanged;

  const _FilterField({required this.onChanged});

  @override
  State<_FilterField> createState() => _FilterFieldState();
}

class _FilterFieldState extends State<_FilterField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SearchBarWidget(
      controller: _controller,
      onChanged: widget.onChanged,
      hintText: 'ابحث بالاسم أو اللغة',
    );
  }
}

class _EditionTile extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _EditionTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? palette.primarySoft : palette.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            side: BorderSide(
              color: selected ? palette.primaryPurple : palette.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color:
                            selected ? palette.purpleText : palette.primaryText,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 22.r,
                      color: palette.purpleText,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
