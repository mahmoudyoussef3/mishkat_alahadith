import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/entities/search_history_entry.dart';

class HistoryListItem extends StatelessWidget {
  final SearchHistoryEntry item;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const HistoryListItem({
    super.key,
    required this.item,
    required this.onRemove,
    required this.onTap,
  });

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (_) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final formattedDate = _formatDate(item.date);
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.border)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: palette.gray, size: 20.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyles.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        color: palette.primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "${item.time}  |  $formattedDate",
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                tooltip: 'حذف من السجل',
                icon: Icons.close_rounded,
                variant: AppIconButtonVariant.ghost,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
