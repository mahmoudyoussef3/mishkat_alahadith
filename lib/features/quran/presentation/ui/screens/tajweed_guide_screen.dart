import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/mushaf_palette.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/rule_swatch.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/tajweed_rule_details.dart';
import 'package:mushaf_text/mushaf_text.dart';

/// Every tajweed rule the mushaf colours, grouped by family, each with its
/// colour, definition, letters and the verse it is taken from.
class TajweedGuideScreen extends StatelessWidget {
  const TajweedGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              DetailHeader(
                title: 'دليل أحكام التجويد',
                subtitle: [
                  arabicCount(TajweedRule.values.length, ArabicNoun.ruling),
                  'برواية حفص عن عاصم',
                ].join(' '),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                      sliver: const SliverToBoxAdapter(child: _GuideIntro()),
                    ),
                    for (final family in TajweedFamily.values) ...[
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 8.h),
                        sliver: SliverToBoxAdapter(
                          child: _FamilyHeader(
                            family: family,
                            count: _rulesOf(family).length,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        sliver: SliverToBoxAdapter(
                          child: _FamilyCard(rules: _rulesOf(family)),
                        ),
                      ),
                    ],
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
                      sliver: const SliverToBoxAdapter(
                        child: _GuideLimitations(),
                      ),
                    ),
                    SliverSafeArea(
                      top: false,
                      sliver: SliverToBoxAdapter(
                        child: SizedBox(height: 32.h),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<TajweedRule> _rulesOf(TajweedFamily family) =>
      TajweedRule.values.where((r) => r.family == family).toList();
}

class _GuideIntro extends StatelessWidget {
  const _GuideIntro();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: palette.cardBackground,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: 22.r,
              color: palette.purpleText,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'مواضع الأحكام في المصحف مستخرجة من رسم مصحف المدينة نفسه، '
              'ولكل حكم مرجعه: تحفة الأطفال للجمزوري، والمقدمة الجزرية لابن '
              'الجزري، ودليل ضبط مجمّع الملك فهد. فعّل التلوين في المصحف، '
              'ثم المس أي حرف ملوّن لترى حكمه.',
              style: TextStyles.bodyMedium.copyWith(
                height: 1.8,
                color: palette.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyHeader extends StatelessWidget {
  final TajweedFamily family;
  final int count;

  const _FamilyHeader({required this.family, required this.count});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  family.label,
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          arabicCount(count, ArabicNoun.ruling),
          style: TextStyles.caption.copyWith(color: palette.gray),
        ),
      ],
    );
  }
}

/// A family's rules as expandable rows of one card.
class _FamilyCard extends StatelessWidget {
  final List<TajweedRule> rules;

  const _FamilyCard({required this.rules});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.cardBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        side: BorderSide(color: palette.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rules.length; i++) ...[
            if (i > 0) Divider(height: 1, color: palette.border),
            _GuideRuleTile(rule: rules[i]),
          ],
        ],
      ),
    );
  }
}

class _GuideRuleTile extends StatelessWidget {
  final TajweedRule rule;

  const _GuideRuleTile({required this.rule});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ruleColor = MushafPalette.of(palette).tajweedColor(rule);
    return ExpansionTile(
      // The card draws the dividers between rows.
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 12.w, 4.h),
      childrenPadding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      iconColor: palette.purpleText,
      collapsedIconColor: palette.gray,
      leading: RuleWell(color: ruleColor),
      title: Text(
        rule.label,
        style: TextStyles.titleMedium.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.5,
          color: palette.primaryText,
        ),
      ),
      subtitle: Text(
        rule.amount,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.caption.copyWith(height: 1.6, color: palette.gray),
      ),
      children: [TajweedRuleDetails(rule: rule)],
    );
  }
}

class _GuideLimitations extends StatelessWidget {
  const _GuideLimitations();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: palette.goldInk,
            size: 20.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'لا يُلوَّن بعدُ: السكت والإمالة والتسهيل والإشمام، ولا علامات '
              'الوقف (تظهر دون لون). والألوان اجتهاد في العرض وليست نقلًا عن '
              'مصحف ملوّن مطبوع، ويُستحسن مراجعة الأحكام مع معلّم مُجاز.',
              style: TextStyles.bodySmall.copyWith(
                height: 1.8,
                color: palette.goldInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
