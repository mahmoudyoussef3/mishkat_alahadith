import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import 'package:mishkat_almasabih/core/routing/routes.dart';

/// The calendar's tools as gradient tiles, two to a row.
class CalendarToolsGrid extends StatelessWidget {
  const CalendarToolsGrid({super.key});

  static const List<_Tool> _tools = [
    _Tool(
      title: 'محوّل التاريخ',
      subtitle: 'ميلادي ⇄ هجري',
      icon: Icons.swap_horiz_rounded,
      tint: UmmahTint.purple,
      route: Routes.islamicCalendarConverter,
    ),
    _Tool(
      title: 'الأشهر الهجرية',
      subtitle: 'أطوال الشهور ومكانتها',
      icon: Icons.calendar_view_month_rounded,
      tint: UmmahTint.emerald,
      route: Routes.islamicCalendarMonths,
    ),
    _Tool(
      title: 'المناسبات الإسلامية',
      subtitle: 'الأعياد والأيام الفاضلة',
      icon: Icons.celebration_rounded,
      tint: UmmahTint.gold,
      route: Routes.islamicCalendarEvents,
    ),
    _Tool(
      title: 'أطوار القمر',
      subtitle: 'القمر والأهلّة القادمة',
      icon: Icons.nightlight_round,
      tint: UmmahTint.ocean,
      route: Routes.islamicCalendarMoon,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < _tools.length; row += 2) ...[
          if (row > 0) SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(child: _ToolTile(tool: _tools[row])),
              SizedBox(width: 12.w),
              Expanded(child: _ToolTile(tool: _tools[row + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _Tool {
  final String title;
  final String subtitle;
  final IconData icon;
  final UmmahTint tint;
  final String route;

  const _Tool({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.route,
  });
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});

  final _Tool tool;

  @override
  Widget build(BuildContext context) => UmmahGradientTile(
    title: tool.title,
    subtitle: tool.subtitle,
    icon: tool.icon,
    tint: tool.tint,
    height: 124.h,
    onTap: () => Navigator.of(context).pushNamed(tool.route),
  );
}
