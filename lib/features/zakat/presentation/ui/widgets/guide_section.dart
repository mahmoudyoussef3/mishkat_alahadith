import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// A section of the zakat guide: an Arabic heading over the API's English
/// text, written left to right.
class GuideSection extends StatelessWidget {
  const GuideSection({
    super.key,
    required this.title,
    this.text,
    this.items = const [],
    this.numbered = false,
  });

  final String title;
  final String? text;

  /// Shown as a list under [text].
  final List<String> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if ((text == null || text.isEmpty) && items.isEmpty) {
      return const SizedBox.shrink();
    }
    return UmmahSection(
      title: title,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: UmmahCard(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (text != null && text.isNotEmpty) GuideText(text),
                for (var i = 0; i < items.length; i++)
                  _GuideItem(
                    text: items[i],
                    marker: numbered ? '${i + 1}' : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A paragraph of the API's English text.
class GuideText extends StatelessWidget {
  const GuideText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Text(
        text,
        textDirection: TextDirection.ltr,
        style: TextStyles.bodyMedium.copyWith(
          color: palette.primaryText,
          height: 1.6,
        ),
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  const _GuideItem({required this.text, this.marker});

  final String text;

  /// A number for an ordered list; a dot otherwise.
  final String? marker;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final marker = this.marker;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.s1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24.r,
            height: 24.r,
            margin: EdgeInsets.only(top: 1.h),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
            child:
                marker == null
                    ? Icon(Icons.circle, size: 6.r, color: palette.purpleText)
                    : Text(
                      marker,
                      style: TextStyles.chipLabel.copyWith(
                        fontSize: 12.sp,
                        color: palette.purpleText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Text(
              text,
              style: TextStyles.bodyMedium.copyWith(
                color: palette.primaryText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
