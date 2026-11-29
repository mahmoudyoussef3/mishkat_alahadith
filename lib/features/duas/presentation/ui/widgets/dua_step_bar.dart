import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Steps to the previous or next item of a list, each turned off at its
/// end. Right to left, "previous" sits on the right.
class DuaStepBar extends StatelessWidget {
  const DuaStepBar({
    super.key,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    this.previousLabel = 'الدعاء السابق',
    this.nextLabel = 'الدعاء التالي',
  });

  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String previousLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: hasPrevious ? onPrevious : null,
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(previousLabel),
            style: _style(),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: hasNext ? onNext : null,
            icon: const Icon(Icons.arrow_forward_rounded),
            iconAlignment: IconAlignment.end,
            label: Text(nextLabel),
            style: _style(),
          ),
        ),
      ],
    );
  }

  ButtonStyle _style() => OutlinedButton.styleFrom(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
  );
}
