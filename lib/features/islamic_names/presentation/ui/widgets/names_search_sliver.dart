import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_search/names_search_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/islamic_name_tile.dart';

/// What the names search found, in place of the browsable list.
class NamesSearchSliver extends StatelessWidget {
  const NamesSearchSliver({super.key, required this.onOpen});

  final ValueChanged<IslamicName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NamesSearchCubit, NamesSearchState>(
      builder: (context, state) {
        return switch (state) {
          NamesSearchIdle() || NamesSearchTooShort() => const UmmahEmptySliver(
            title: 'ابحث في الأسماء',
            subtitle:
                'اكتب حرفين على الأقل: معنى بالإنجليزية مثل light، أو الاسم '
                'بالحروف اللاتينية',
            icon: Icons.manage_search_rounded,
          ),
          NamesSearchLoading() => UmmahLoadingSliver(itemHeight: 96.h),
          NamesSearchFailure(:final query, :final message) => UmmahErrorSliver(
            message: message,
            onRetry: () => context.read<NamesSearchCubit>().search(query),
          ),
          NamesSearchEmpty() => const UmmahEmptySliver(
            title: 'لا توجد نتائج',
            subtitle:
                'جرّب كلمة أخرى، أو اكتب الاسم بالحروف اللاتينية أو بتشكيله',
          ),
          NamesSearchSuccess(:final result) => SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            sliver: SliverList.builder(
              itemCount: result.names.length + 1,
              itemBuilder:
                  (context, index) =>
                      index == 0
                          ? _ResultsCount(
                            shown: result.names.length,
                            total: result.totalMatches,
                          )
                          : IslamicNameTile(
                            name: result.names[index - 1],
                            onTap: () => onOpen(result.names[index - 1]),
                          ),
            ),
          ),
        };
      },
    );
  }
}

class _ResultsCount extends StatelessWidget {
  const _ResultsCount({required this.shown, required this.total});

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final label =
        shown < total
            ? 'أول ${toArabicDigits('$shown')} من ${toArabicDigits('$total')} نتيجة'
            : arabicCount(total, resultNoun);
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.s4.h, bottom: AppSpacing.s2.h),
      child: Text(
        label,
        style: TextStyles.caption.copyWith(color: palette.gray),
      ),
    );
  }
}
