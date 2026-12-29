import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/zakat_routes.dart';

/// The zakat tools: the wealth calculator, agricultural zakat and the guide.
class ZakatTools extends StatelessWidget {
  const ZakatTools({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.of(context).pushNamed(route);
    return UmmahSection(
      title: 'أدوات الزكاة',
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            UmmahGradientTile(
              title: 'حاسبة زكاة المال',
              subtitle: 'النقود والذهب والفضة والأسهم وعروض التجارة',
              icon: Icons.calculate_outlined,
              tint: UmmahTint.gold,
              onTap: () => open(ZakatRoutes.calculator),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: UmmahGradientTile(
                    title: 'زكاة الزروع',
                    subtitle: 'العُشر ونصف العُشر',
                    icon: Icons.grass_outlined,
                    tint: UmmahTint.emerald,
                    onTap: () => open(ZakatRoutes.agriculture),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: UmmahGradientTile(
                    title: 'دليل الزكاة',
                    subtitle: 'الشروط والمستحقون',
                    icon: Icons.menu_book_outlined,
                    tint: UmmahTint.purple,
                    onTap: () => open(ZakatRoutes.guide),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
