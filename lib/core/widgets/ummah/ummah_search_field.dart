import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:share_plus/share_plus.dart';

/// The rounded search pill of the UmmahAPI screens. The [controller] is
/// owned by the caller's `State`, never created in a build.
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
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      textDirection: textDirection,
      style: TextStyles.bodyMedium.copyWith(color: palette.primaryText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyles.bodyMedium.copyWith(color: palette.gray),
        prefixIcon: Icon(Icons.search_rounded, color: palette.gray),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder:
              (context, value, _) =>
                  value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                        tooltip: 'مسح',
                        icon: Icon(Icons.close_rounded, color: palette.gray),
                        onPressed: () {
                          controller.clear();
                          onClear?.call();
                          onChanged?.call('');
                        },
                      ),
        ),
        filled: true,
        fillColor: palette.cardBackground,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28.r),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28.r),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28.r),
          borderSide: BorderSide(color: palette.primaryPurple, width: 1.4),
        ),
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
