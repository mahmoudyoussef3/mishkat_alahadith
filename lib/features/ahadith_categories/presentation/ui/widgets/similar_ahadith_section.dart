import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/entities/category_entity.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/entities/hadith_entity.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_by_category/ahadith_by_category_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_by_category/ahadith_by_category_state.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/category_style.dart';

/// A preview of other hadiths from [category].
class SimilarAhadithSection extends StatefulWidget {
  const SimilarAhadithSection({
    super.key,
    required this.category,
    required this.onOpen,
    this.excludeId,
    this.busy = false,
  });

  final CategoryEntity category;

  /// The hadith already on screen, left out of the preview.
  final String? excludeId;
  final ValueChanged<HadithEntity> onOpen;

  /// True while a tapped hadith is being opened; further taps wait.
  final bool busy;

  @override
  State<SimilarAhadithSection> createState() => _SimilarAhadithSectionState();
}

class _SimilarAhadithSectionState extends State<SimilarAhadithSection> {
  late final HadithByCategoryCubit _cubit =
      getIt<HadithByCategoryCubit>()..getAhadithByCategory(widget.category.id);

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithByCategoryCubit, HadithByCategoryState>(
      bloc: _cubit,
      builder: (context, state) {
        final loaded = state is HadithByCategoryLoaded ? state : null;
        final ahadith =
            loaded?.ahadith
                .where((hadith) => hadith.id != widget.excludeId)
                .take(3)
                .toList();
        final loading =
            state is HadithByCategoryLoading ||
            state is HadithByCategoryInitial;

        return Padding(
          padding: EdgeInsets.only(top: 10.h),
          child: Material(
            color: ColorsManager.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
              side: BorderSide(color: ColorsManager.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    14.w,
                    12.h,
                    14.w,
                    8.h,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      widget.category.title,
                      style: TextStyles.titleMedium,
                    ),
                  ),
                ),
                if (loading)
                  LinearProgressIndicator(
                    minHeight: 2.h,
                    semanticsLabel: 'جارٍ تحميل أحاديث مشابهة',
                  )
                else if (state is HadithByCategoryError)
                  TextButton(
                    onPressed:
                        () => _cubit.getAhadithByCategory(
                          widget.category.id,
                          refresh: true,
                        ),
                    child: const Text('تعذّر التحميل، حاول مجددًا'),
                  )
                else if (ahadith != null && ahadith.isEmpty)
                  Padding(
                    padding: EdgeInsetsDirectional.symmetric(horizontal: 14.w),
                    child: Text(
                      'لا توجد معاينات لأحاديث أخرى',
                      style: TextStyles.caption,
                    ),
                  ),
                if (ahadith != null)
                  for (final hadith in ahadith) ...[
                    Divider(height: 1, color: ColorsManager.border),
                    _SimilarHadithRow(
                      hadith: hadith,
                      onTap: widget.busy ? null : () => widget.onOpen(hadith),
                    ),
                  ],
                if (loaded != null)
                  TextButton(
                    onPressed:
                        widget.busy
                            ? null
                            : () => context.pushNamed(
                              Routes.ahadithListScreen,
                              arguments: CategoryHadithsArgs(
                                categoryId: widget.category.id,
                                title: widget.category.title,
                                hadithsCount: loaded.meta.totalItems,
                              ),
                            ),
                    child: Text(
                      'عرض كل أحاديث التصنيف',
                      style: TextStyles.actionLabel,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SimilarHadithRow extends StatelessWidget {
  const _SimilarHadithRow({required this.hadith, required this.onTap});

  final HadithEntity hadith;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      enabled: onTap != null,
      contentPadding: EdgeInsetsDirectional.symmetric(horizontal: 14.w),
      title: Text(
        hadith.title,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.readingMedium.copyWith(fontSize: 16.sp, height: 1.6),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 15.r,
        color: ColorsManager.secondaryText,
      ),
    );
  }
}
