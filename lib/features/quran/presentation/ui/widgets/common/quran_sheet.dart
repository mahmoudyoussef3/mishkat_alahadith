import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A draggable, right-to-left bottom sheet in the theme around [context]:
/// over the mushaf, the reader's palette rather than the app's. The theme
/// draws it on the elevated surface with a 20 top radius.
Future<T?> showQuranSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, ScrollController controller)
  builder,
  double initialChildSize = 0.6,
  double maxChildSize = 0.92,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    clipBehavior: Clip.antiAlias,
    builder:
        (sheetContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: initialChildSize,
            minChildSize: 0.3,
            maxChildSize: maxChildSize,
            builder: builder,
          ),
        ),
  );
}

/// The grip at the top of a [showQuranSheet], drawn like the theme's own
/// (36 × 4 in the border colour).
///
/// It scrolls with the sheet's content, so dragging it drags the sheet.
class QuranSheetHandle extends StatelessWidget {
  const QuranSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final handle =
        Theme.of(context).bottomSheetTheme.dragHandleSize ?? const Size(36, 4);
    return Center(
      child: Container(
        width: handle.width,
        height: handle.height,
        margin: EdgeInsets.only(top: 12.h, bottom: 16.h),
        decoration: BoxDecoration(
          color: AppPaletteOverride.of(context).border,
          borderRadius: BorderRadius.circular(handle.height / 2),
        ),
      ),
    );
  }
}

/// A sheet's title (`sectionTitle`) with an optional line under it and a
/// trailing widget. Every Quran and hub sheet opens with it, inside a 16
/// gutter.
class QuranSheetHeader extends StatelessWidget {
  const QuranSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    final trailing = this.trailing;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: TextStyles.sectionTitle.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[SizedBox(width: 12.w), trailing],
      ],
    );
  }
}
