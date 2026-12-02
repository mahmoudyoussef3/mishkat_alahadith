import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/common/hub_load.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_mutashabihat_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/hub_visuals.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;

class AyahMutashabihatSection extends StatelessWidget {
  final int surah;
  final int ayah;

  const AyahMutashabihatSection({
    super.key,
    required this.surah,
    required this.ayah,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              getIt<AyahMutashabihatCubit>(param1: surah, param2: ayah)..load(),
      child: BlocBuilder<AyahMutashabihatCubit, HubLoad<MutashabihEntry?>>(
        builder: (context, state) {
          if (state is HubLoadFailed<MutashabihEntry?>) {
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: context.read<AyahMutashabihatCubit>().load,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة تحميل المتشابهات'),
              ),
            );
          }
          final similar = state.dataOrNull?.similar;
          if (similar == null || similar.isEmpty) {
            return const SizedBox.shrink();
          }

          final palette = AppPaletteOverride.of(context);
          return Padding(
            padding: EdgeInsets.only(top: 22.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'المتشابهات',
                    style: TextStyles.sectionTitle.copyWith(
                      fontSize: 16.sp,
                      color: palette.primaryText,
                    ),
                  ),
                ),
                for (final verse in similar) ...[
                  SizedBox(height: 10.h),
                  UmmahCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'سورة ${verse.surahNameArabic} · '
                          'الآية ${toArabicNumerals(verse.ayah)}',
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        QuranVerseText(
                          text: verse.arabic,
                          plain: true,
                          size: 21.sp,
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
