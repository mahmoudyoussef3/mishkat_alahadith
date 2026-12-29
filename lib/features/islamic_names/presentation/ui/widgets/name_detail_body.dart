import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/helpers/name_labels.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/name_gender_badge.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/widgets/root_letters.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// A name in full: the Arabic large, its transliteration, meaning, origin,
/// root letters, note and other spellings.
class NameDetailBody extends StatelessWidget {
  const NameDetailBody({super.key, required this.name, required this.onOpen});

  final IslamicName name;

  /// Opens another spelling of the name.
  final ValueChanged<NameRef> onOpen;

  @override
  Widget build(BuildContext context) {
    final note = name.note;
    final letters = name.rootLetters;
    final related = [
      if (name.variantOf case final main?) main,
      ...name.variants,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NameHeroCard(name: name),
        UmmahSection(
          title: 'المعنى',
          child: _Padded(child: _EnglishText(name.meaning, large: true)),
        ),
        UmmahSection(
          title: 'الأصل',
          child: _Padded(
            child: UmmahCard(
              child: Text(
                NameLabels.origin(name),
                style: TextStyles.titleMedium.copyWith(
                  color: AppPaletteOverride.of(context).primaryText,
                ),
              ),
            ),
          ),
        ),
        if (letters.isNotEmpty)
          UmmahSection(
            title: 'الجذر',
            child: _Padded(
              child: UmmahCard(child: RootLetters(letters: letters)),
            ),
          ),
        if (note != null)
          UmmahSection(
            title: 'ملاحظة',
            child: _Padded(child: _EnglishText(note)),
          ),
        if (related.isNotEmpty)
          UmmahSection(
            title: 'صيغ أخرى للاسم',
            child: _Padded(
              child: Wrap(
                spacing: AppSpacing.s2.w,
                runSpacing: AppSpacing.s2.h,
                children: [
                  for (final ref in related)
                    ActionChip(
                      label: Text(ref.name, textDirection: TextDirection.ltr),
                      tooltip: 'عرض ${ref.name}',
                      onPressed: () => onOpen(ref),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NameHeroCard extends StatelessWidget {
  const _NameHeroCard({required this.name});

  final IslamicName name;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        0,
      ),
      child: HeroSurface(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s5.w,
          vertical: AppSpacing.s6.h,
        ),
        child: Column(
          children: [
            Text(
              name.arabic,
              textAlign: TextAlign.center,
              style: TextStyles.screenTitle.copyWith(
                fontSize: 44.sp,
                height: 1.4,
                color: palette.onHeader,
              ),
            ),
            Text(
              name.name,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: TextStyles.titleLarge.copyWith(
                color: palette.onHeaderMuted,
              ),
            ),
            SizedBox(height: AppSpacing.s3.h),
            NameGenderBadge(gender: name.gender),
          ],
        ),
      ),
    );
  }
}

class _EnglishText extends StatelessWidget {
  const _EnglishText(this.text, {this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      child: Text(
        text,
        textDirection: TextDirection.ltr,
        style: (large ? TextStyles.bodyLarge : TextStyles.bodyMedium).copyWith(
          color: palette.primaryText,
          height: 1.6,
        ),
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
    child: child,
  );
}
