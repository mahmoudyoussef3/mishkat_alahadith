import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/build_info_section.dart';
import 'package:mishkat_almasabih/features/profile/presentation/ui/widgets/section_title.dart';

class WhoAreWe extends StatelessWidget {
  const WhoAreWe({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BuildInfoSection(
            icon: Icons.info_outline,
            text:
                "مشروع متخصص في نشر العلوم الإسلامية والحديثية بأسلوب معاصر وسلس. نهدف إلى تقريب تراث الإسلام وعلومه للمسلمين والمهتمين بطريقة سهلة وموثوقة.",
          ),
          SizedBox(height: AppSpacing.s6.h),

          const SectionTitle(title: "رؤيتنا"),
          SizedBox(height: AppSpacing.s3.h),
          BuildInfoSection(
            icon: Icons.visibility_outlined,
            text:
                "أن نكون المرجع الأول والأكثر موثوقية في تقديم العلوم الحديثية بشكل سهل ومفهوم للجميع.",
          ),
          SizedBox(height: AppSpacing.s6.h),

          const SectionTitle(title: "رسالتنا"),
          SizedBox(height: AppSpacing.s3.h),
          BuildInfoSection(
            icon: Icons.lightbulb_outline,
            text:
                "توفير مصادر علمية دقيقة للأحاديث النبوية وشروحها، مع الحرص على الوضوح والدقة العلمية.",
          ),
          SizedBox(height: AppSpacing.s6.h),

          const SectionTitle(title: "قيمنا"),
          SizedBox(height: AppSpacing.s3.h),
          BuildInfoSection(
            icon: Icons.favorite_outline,
            text:
                "الأمانة العلمية، الموثوقية، الابتكار، والسهولة في تقديم المعلومة.",
          ),
        ],
      ),
    );
  }
}
