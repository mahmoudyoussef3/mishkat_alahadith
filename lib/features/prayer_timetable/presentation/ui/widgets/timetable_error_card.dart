import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// A failed load inside a section, with a retry, where a full-page error
/// would hide the rest of the screen.
class TimetableErrorCard extends StatelessWidget {
  const TimetableErrorCard({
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
          Icon(Icons.cloud_off_rounded, color: palette.error, size: 22.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              message,
              style: TextStyles.bodySmall.copyWith(color: palette.primaryText),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'إعادة المحاولة',
              style: TextStyles.actionLabel.copyWith(color: palette.purpleText),
            ),
          ),
        ],
      ),
    );
  }
}
