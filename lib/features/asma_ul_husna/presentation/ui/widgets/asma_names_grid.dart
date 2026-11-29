import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';

/// All 99 names in a three-column grid, as slivers.
class AsmaNamesGrid extends StatelessWidget {
  const AsmaNamesGrid({super.key, required this.onOpen});

  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AsmaHomeCubit, AsmaHomeState>(
      builder:
          (context, state) => switch (state) {
            AsmaHomeLoading() => UmmahLoadingSliver(count: 4, itemHeight: 104.h),
            AsmaHomeFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<AsmaHomeCubit>().load,
            ),
            AsmaHomeEmpty() => const UmmahEmptySliver(
              title: 'لم تصل الأسماء بعد',
              subtitle: 'اسحب للأسفل لإعادة المحاولة',
              icon: Icons.auto_awesome_outlined,
            ),
            AsmaHomeLoaded(:final asma) => SliverMainAxisGroup(
              slivers: [
                const SliverToBoxAdapter(
                  child: UmmahSection(
                    title: 'الأسماء التسعة والتسعون',
                    child: SizedBox.shrink(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10.h,
                      crossAxisSpacing: 10.w,
                      mainAxisExtent: 112.h,
                    ),
                    itemCount: asma.names.length,
                    itemBuilder: (context, index) {
                      final name = asma.names[index];
                      return _NameCell(name: name, onTap: () => onOpen(name));
                    },
                  ),
                ),
              ],
            ),
          },
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({required this.name, required this.onTap});

  final AsmaName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label:
          '${toArabicDigits('${name.number}')}، ${name.arabic}، '
          '${name.transliteration}',
      excludeSemantics: true,
      child: UmmahCard(
        onTap: onTap,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                toArabicDigits('${name.number}'),
                style: TextStyles.labelSmall.copyWith(
                  color: palette.goldInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name.arabic,
                    maxLines: 1,
                    style: TextStyles.arabicTitle.copyWith(
                      fontSize: 22.sp,
                      color: palette.purpleText,
                    ),
                  ),
                ),
              ),
            ),
            Text(
              name.transliteration,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.caption.copyWith(
                fontSize: 11.sp,
                color: palette.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
