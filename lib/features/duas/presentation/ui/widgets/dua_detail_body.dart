import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/helpers/dua_category_style.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_repeat_counter.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/widgets/dua_step_bar.dart';

/// Everything about one dua: its Arabic text large, a counter, its reading
/// and meaning in English, its source and any note on its grading.
class DuaDetailBody extends StatelessWidget {
  const DuaDetailBody({
    super.key,
    required this.state,
    required this.onOpenDua,
    required this.onPrevious,
    required this.onNext,
  });

  final DuaDetailLoaded state;

  /// Opens another dua by id, for one this repeats.
  final ValueChanged<int> onOpenDua;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final dua = state.dua;
    final sameAs = dua.sameAs;
    final note = dua.authenticityNote;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleBlock(state: state),
          SizedBox(height: 14.h),
          _ArabicCard(text: dua.arabic),
          SizedBox(height: 12.h),
          DuaRepeatCounter(key: ValueKey(dua.id), repeat: dua.repeat),
          if (dua.transliteration.isNotEmpty)
            _LatinSection(
              label: 'النطق بالحروف اللاتينية',
              text: dua.transliteration,
              italic: true,
            ),
          if (dua.translation.isNotEmpty)
            _LatinSection(label: 'الترجمة الإنجليزية', text: dua.translation),
          _SourceSection(dua: dua),
          if (note != null) _AuthenticityNote(note: note),
          if (sameAs != null)
            _SameAsCard(duaId: sameAs, onTap: () => onOpenDua(sameAs)),
          if (state.canStep) ...[
            SizedBox(height: 20.h),
            DuaStepBar(
              hasPrevious: state.hasPrevious,
              hasNext: state.hasNext,
              onPrevious: onPrevious,
              onNext: onNext,
            ),
          ],
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.state});

  final DuaDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final style = DuaCategoryStyle.of(
      state.category.id,
      fallbackName: state.category.name,
    );
    final title = state.dua.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            UmmahChip(label: style.title, icon: style.icon),
            if (state.canStep)
              UmmahChip(
                label:
                    'الدعاء ${toArabicDigits('${state.index + 1}')} من '
                    '${toArabicDigits('${state.siblings.length}')}',
                foreground: palette.goldInk,
                background: palette.goldSoft,
              ),
          ],
        ),
        if (title.isNotEmpty) ...[
          SizedBox(height: 10.h),
          Text(
            title,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: TextStyles.titleMedium.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _ArabicCard extends StatelessWidget {
  const _ArabicCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      child: SelectableText(
        text,
        textAlign: TextAlign.center,
        style: TextStyles.readingLarge.copyWith(color: palette.primaryText),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: TextStyles.sectionTitle.copyWith(
            fontSize: 15.sp,
            color: palette.primaryText,
          ),
        ),
      ),
    );
  }
}

/// A heading over English text, laid out left to right.
class _LatinSection extends StatelessWidget {
  const _LatinSection({
    required this.label,
    required this.text,
    this.italic = false,
  });

  final String label;
  final String text;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(label),
        UmmahCard(
          child: SelectableText(
            text,
            textDirection: TextDirection.ltr,
            style: TextStyles.bodyMedium.copyWith(
              height: 1.7,
              fontStyle: italic ? FontStyle.italic : null,
              color: palette.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _SourceSection extends StatelessWidget {
  const _SourceSection({required this.dua});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final reference = dua.reference;
    final hasReference = reference != null && reference != dua.source;
    if (dua.source.isEmpty && !hasReference) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('المصدر'),
        // Source names are English: laid out left to right as written.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              if (dua.source.isNotEmpty)
                UmmahChip(label: dua.source, icon: Icons.menu_book_rounded),
              if (hasReference)
                UmmahChip(label: reference, icon: Icons.tag_rounded),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthenticityNote extends StatelessWidget {
  const _AuthenticityNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: palette.goldSoft,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: palette.primaryGold.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18.r,
                  color: palette.goldInk,
                ),
                SizedBox(width: 8.w),
                Text(
                  'تنبيه على درجة الدعاء',
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.goldInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              note,
              textDirection: TextDirection.ltr,
              style: TextStyles.bodySmall.copyWith(
                height: 1.6,
                color: palette.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SameAsCard extends StatelessWidget {
  const _SameAsCard({required this.duaId, required this.onTap});

  final int duaId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: UmmahCard(
        onTap: onTap,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Icon(Icons.link_rounded, size: 20.r, color: palette.purpleText),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'هذا الدعاء مذكور أيضاً برقم ${toArabicDigits('$duaId')}',
                style: TextStyles.bodyMedium.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 18.r,
              color: palette.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
