import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/serag/presentation/ui/widgets/siraj_mark.dart';

/// Invitation to understand the hadith with Siraj, the AI assistant: a
/// quick structured analysis, or an open conversation.
class SirajPromptCard extends StatelessWidget {
  const SirajPromptCard({
    super.key,
    required this.onAnalyze,
    required this.onAsk,
  });

  final VoidCallback onAnalyze;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);

    return Container(
      padding: EdgeInsets.all(AppSpacing.s4.r),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SirajMark(onLight: true),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سراج · المساعد الذكي',
                      style: TextStyles.titleMedium.copyWith(
                        color: palette.darkPurpleText,
                      ),
                    ),
                    Text(
                      'شرح مختصر، فوائد الحديث، ومعاني الكلمات',
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAnalyze,
                  icon: Icon(Icons.bolt_rounded, size: 20.r),
                  label: const Text('تحليل سريع'),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAsk,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: palette.cardBackground,
                  ),
                  icon: Icon(Icons.chat_rounded, size: 20.r),
                  label: const Text('اسأل سراج'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
