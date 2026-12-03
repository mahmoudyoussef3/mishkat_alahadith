import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:share_plus/share_plus.dart';

/// The search field of the UmmahAPI screens, drawn like `SearchBarWidget`:
/// 52 tall, radius 14, a hairline that turns into the focus ring. The
/// [controller] is owned by the caller's `State`, never created in a build.
class UmmahSearchField extends StatelessWidget {
  const UmmahSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.autofocus = false,
    this.textDirection,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;

  /// For queries in another script, such as English search terms.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      textDirection: textDirection,
      style: TextStyles.bodyMedium.copyWith(
        fontSize: 15.sp,
        color: palette.primaryText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyles.bodyMedium.copyWith(
          fontSize: 15.sp,
          color: palette.gray,
        ),
        prefixIcon: Icon(Icons.search_rounded, size: 20.r, color: palette.gray),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder:
              (context, value, _) =>
                  value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                        tooltip: 'مسح',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20.r,
                          color: palette.gray,
                        ),
                        onPressed: () {
                          controller.clear();
                          onClear?.call();
                          onChanged?.call('');
                        },
                      ),
        ),
        filled: true,
        fillColor: palette.cardBackground,
        constraints: BoxConstraints(minHeight: AppSizes.field.h),
        contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.s4.h),
        border: border(palette.border),
        enabledBorder: border(palette.border),
        focusedBorder: border(palette.focus, width: 2),
      ),
    );
  }
}

/// Copying and sharing a passage — an ayah, a hadith, a dua — the same way
/// across the UmmahAPI screens.
abstract final class UmmahShare {
  static Future<void> copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showInfoSnackbar(context, 'تم النسخ');
  }

  static Future<void> share(String text, {String? subject}) =>
      SharePlus.instance.share(ShareParams(text: text, subject: subject));
}
