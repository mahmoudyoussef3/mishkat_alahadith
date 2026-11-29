import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

/// A shimmering stand-in of [height] for a card that is loading.
class CalendarCardShimmer extends StatelessWidget {
  const CalendarCardShimmer({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) =>
      UmmahLoadingList(count: 1, itemHeight: height, padding: EdgeInsets.zero);
}

/// A card that failed to load, with its reason and a retry.
class CalendarCardError extends StatelessWidget {
  const CalendarCardError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahCard(
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: palette.errorSoft,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.cloud_off_rounded,
              size: 20.r,
              color: palette.error,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              message,
              style: TextStyles.caption.copyWith(
                fontSize: 13.sp,
                height: 1.5,
                color: palette.secondaryText,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(
              Icons.refresh_rounded,
              size: 18.r,
              color: palette.purpleText,
            ),
            label: Text(
              'إعادة المحاولة',
              style: TextStyles.actionLabel.copyWith(color: palette.purpleText),
            ),
          ),
        ],
      ),
    );
  }
}

/// English text from the service, set left to right inside the Arabic
/// layout.
class CalendarLatinText extends StatelessWidget {
  const CalendarLatinText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.textAlign = TextAlign.left,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.ltr,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: style,
  );
}
