import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_number.dart';

/// Asks for a hadith number to open; pops it as the service writes numbers
/// (`7`, `2787.2`), or null when dismissed.
class JumpToHadithDialog extends StatefulWidget {
  const JumpToHadithDialog({super.key, this.total});

  /// The collection's size when known; a larger number is refused.
  final int? total;

  /// Shows the dialog over [context].
  static Future<String?> show(BuildContext context, {int? total}) =>
      showDialog<String>(
        context: context,
        builder: (_) => JumpToHadithDialog(total: total),
      );

  @override
  State<JumpToHadithDialog> createState() => _JumpToHadithDialogState();
}

class _JumpToHadithDialogState extends State<JumpToHadithDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    // Arabic digits and decimal marks are read as Western ones.
    final typed = toWesternDigits(
      _controller.text,
    ).replaceAll('٫', '.').replaceAll(',', '.');
    final number = HadithNumber.tryParse(typed);
    final total = widget.total;
    final String? error;
    if (number == null) {
      error = 'أدخل رقماً صحيحاً، مثل ١٢ أو ٢٧٨٧٫٢';
    } else if (total != null && number.whole > total) {
      error = 'في هذا الكتاب ${toArabicDigits('$total')} حديثاً فقط';
    } else {
      error = null;
    }
    if (error != null || number == null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(number.text);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: palette.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          'الانتقال إلى حديث',
          style: TextStyles.titleLarge.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _submit(),
          style: TextStyles.bodyLarge.copyWith(color: palette.primaryText),
          decoration: InputDecoration(
            labelText: 'رقم الحديث',
            hintText: 'مثل ١٢',
            errorText: _error,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(onPressed: _submit, child: const Text('انتقال')),
        ],
      ),
    );
  }
}
