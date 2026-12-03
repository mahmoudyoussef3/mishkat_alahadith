import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../../domain/entities/ramadan_task_entity.dart';
import '../../../logic/worship_templates.dart';
import '../../../logic/ramadan_tasks_cubit.dart';
import 'custom_task_dialog.dart';
import 'worship_tile.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

void showTaskCreationSheet(BuildContext parentContext) {
  showModalBottomSheet(
    context: parentContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useSafeArea: true,
    builder:
        (_) => BlocProvider.value(
          value: parentContext.read<RamadanTasksCubit>(),
          child: const _TaskCreationSheet(),
        ),
  );
}

class _TaskCreationSheet extends StatelessWidget {
  const _TaskCreationSheet();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return SafeArea(
      top: false,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: isTablet ? 0.75 : 0.85,
          minChildSize: 0.5,
          maxChildSize: isTablet ? 0.85 : 0.92,
          snap: true,
          snapSizes: isTablet ? [0.5, 0.75, 0.85] : [0.5, 0.85, 0.92],
          builder:
              (context, scrollCtrl) => Container(
                decoration: BoxDecoration(
                  color: AppPaletteOverride.of(context).elevatedSurface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg.r),
                  ),
                ),
                child: Column(
                  children: [
                    _SheetHeader(scrollController: scrollCtrl),
                    Expanded(child: _SheetBody(scrollController: scrollCtrl)),
                  ],
                ),
              ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final ScrollController scrollController;
  const _SheetHeader({required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s4.w,
        end: AppSpacing.s1.w,
        top: AppSpacing.s2.h,
      ),
      child: Column(
        children: [
          Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: palette.border,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          SizedBox(height: AppSpacing.s2.h),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('إضافة عبادة', style: TextStyles.sectionTitle),
                    Text(
                      'اختر من العبادات أو أضف عبادة مخصصة',
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                tooltip: 'إغلاق',
                icon: Icons.close_rounded,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s2.h),
          Divider(height: 1, color: palette.border),
        ],
      ),
    );
  }
}

class _SheetBody extends StatelessWidget {
  final ScrollController scrollController;
  const _SheetBody({required this.scrollController});

  void _addTemplateTask(BuildContext context, WorshipTemplate template) {
    HapticFeedback.mediumImpact();
    context.read<RamadanTasksCubit>().addNewTask(
      title: template.title,
      type: TaskType.daily,
    );
    _showAddedSnackBar(context, template.title);
  }

  void _showAddedSnackBar(BuildContext context, String title) {
    showInfoSnackbar(context, 'تمت إضافة "$title"');
  }

  void _openCustomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: context.read<RamadanTasksCubit>(),
            child: const CustomTaskDialog(),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding =
        screenWidth >= 600 ? AppSpacing.s8.w : AppSpacing.s4.w;
    final palette = AppPaletteOverride.of(context);

    return BlocBuilder<RamadanTasksCubit, RamadanTasksState>(
      buildWhen: (prev, curr) {
        if (curr is! RamadanTasksLoaded || prev is! RamadanTasksLoaded) {
          return true;
        }
        return prev.availableSuggestions != curr.availableSuggestions;
      },
      builder: (context, state) {
        final sections =
            state is RamadanTasksLoaded
                ? state.availableSuggestions
                : kWorshipSections;

        return ListView(
          controller: scrollController,
          padding: EdgeInsetsDirectional.only(
            start: horizontalPadding,
            end: horizontalPadding,
            top: AppSpacing.s3.h,
            bottom: AppSpacing.s6.h,
          ),
          children: [
            if (sections.isEmpty)
              _AllAddedBanner()
            else
              for (int i = 0; i < sections.length; i++) ...[
                _AnimatedSection(
                  key: ValueKey(sections[i].title),
                  section: sections[i],
                  onItemTap: (t) => _addTemplateTask(context, t),
                ),
                if (i < sections.length - 1) SizedBox(height: AppSpacing.s4.h),
              ],

            SizedBox(height: AppSpacing.s4.h),

            Row(
              children: [
                Expanded(child: Divider(color: palette.border)),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.s3.w,
                  ),
                  child: Text(
                    'أو',
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ),
                Expanded(child: Divider(color: palette.border)),
              ],
            ),

            SizedBox(height: AppSpacing.s3.h),

            _CustomTaskButton(onTap: () => _openCustomDialog(context)),

            SizedBox(height: AppSpacing.s3.h),
          ],
        );
      },
    );
  }
}

class _AnimatedSection extends StatefulWidget {
  final WorshipSection section;
  final void Function(WorshipTemplate template) onItemTap;

  const _AnimatedSection({
    super.key,
    required this.section,
    required this.onItemTap,
  });

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection> {
  final _listKey = GlobalKey<AnimatedListState>();
  late List<WorshipTemplate> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.section.items);
  }

  @override
  void didUpdateWidget(covariant _AnimatedSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newTitles = widget.section.items.map((i) => i.title).toSet();
    for (int i = _items.length - 1; i >= 0; i--) {
      if (!newTitles.contains(_items[i].title)) {
        final removed = _items.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) => _buildRemoving(removed, animation),
          duration: AppMotion.base,
        );
      }
    }
    final oldTitles = _items.map((i) => i.title).toSet();
    for (final item in widget.section.items) {
      if (!oldTitles.contains(item.title)) {
        _items.add(item);
        _listKey.currentState?.insertItem(
          _items.length - 1,
          duration: AppMotion.base,
        );
      }
    }
  }

  Widget _buildRemoving(WorshipTemplate item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      axisAlignment: -1,
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s2.h),
          child: WorshipTile(
            title: item.title,
            icon: item.icon,
            accentColor: widget.section.accentColor,
            onTap: () {},
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s1.w,
            bottom: AppSpacing.s2.h,
          ),
          child: Row(
            children: [
              Icon(
                widget.section.icon,
                size: 20.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Semantics(
                header: true,
                child: Text(
                  widget.section.title,
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedList(
          key: _listKey,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          initialItemCount: _items.length,
          itemBuilder: (context, i, animation) {
            if (i >= _items.length) return const SizedBox.shrink();
            final item = _items[i];
            return SizeTransition(
              sizeFactor: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s2.h),
                child: WorshipTile(
                  title: item.title,
                  icon: item.icon,
                  accentColor: widget.section.accentColor,
                  onTap: () => widget.onItemTap(item),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AllAddedBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsetsDirectional.all(AppSpacing.s5.w),
      decoration: BoxDecoration(
        color: palette.successSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Column(
        children: [
          Icon(Icons.check_circle_rounded, size: 32.r, color: palette.success),
          SizedBox(height: AppSpacing.s2.h),
          Text(
            'ما شاء الله',
            style: TextStyles.titleLarge.copyWith(color: palette.primaryText),
          ),
          SizedBox(height: AppSpacing.s1.h),
          Text(
            'تمت إضافة جميع العبادات المقترحة',
            style: TextStyles.bodyMedium.copyWith(color: palette.secondaryText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CustomTaskButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CustomTaskButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s4.w,
            vertical: AppSpacing.s3.h,
          ),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.edit_note_rounded,
                  size: 20.r,
                  color: palette.purpleText,
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إضافة عبادة مخصصة',
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.purpleText,
                      ),
                    ),
                    Text(
                      'أضف عبادتك الخاصة بعنوان ووصف',
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.r,
                color: palette.gray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
