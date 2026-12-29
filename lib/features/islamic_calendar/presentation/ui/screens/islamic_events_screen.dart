import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/islamic_event.dart';
import '../../logic/islamic_events/islamic_events_cubit.dart';
import '../calendar_labels.dart';
import '../widgets/islamic_event_card.dart';
import '../widgets/next_event_card.dart';

/// Every yearly event with its Hijri day, the next one highlighted.
class IslamicEventsScreen extends StatelessWidget {
  const IslamicEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<IslamicEventsCubit>();
    return UmmahScreen(
      title: 'المناسبات الإسلامية',
      subtitle: 'الأعياد والأيام الفاضلة في العام الهجري',
      onRefresh: cubit.load,
      slivers: [
        BlocBuilder<IslamicEventsCubit, IslamicEventsState>(
          builder:
              (context, state) => switch (state) {
                IslamicEventsLoading() => UmmahLoadingSliver(
                  count: 7,
                  itemHeight: 92.h,
                ),
                IslamicEventsFailure(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.load,
                ),
                IslamicEventsLoaded(:final overview)
                    when overview.events.isEmpty =>
                  const UmmahEmptySliver(
                    title: 'لا توجد مناسبات لعرضها',
                    icon: Icons.event_busy_outlined,
                  ),
                IslamicEventsLoaded(:final overview) => _EventsList(
                  overview: overview,
                ),
              },
        ),
      ],
    );
  }
}

class _EventsList extends StatelessWidget {
  const _EventsList({required this.overview});

  final IslamicEventsOverview overview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final upcoming = overview.upcoming;
    final events = overview.events;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        0,
      ),
      sliver: SliverList.list(
        children: [
          Text(
            'اليوم ${formatHijriArabic(overview.today.hijri)}',
            style: TextStyles.titleSmall.copyWith(color: palette.secondaryText),
          ),
          SizedBox(height: AppSpacing.s3.h),
          if (upcoming != null) ...[
            NextEventCard(upcoming: upcoming),
            SizedBox(height: AppSpacing.s6.h),
          ],
          Semantics(
            header: true,
            child: Text(
              'مناسبات العام',
              style: TextStyles.sectionTitle.copyWith(
                color: palette.primaryText,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s3.h),
          for (final event in events)
            IslamicEventCard(
              event: event,
              upcoming: overview.isUpcoming(event) ? upcoming : null,
            ),
          SizedBox(height: AppSpacing.s1.h),
          Text(
            'قد تختلف المواعيد يوماً أو يومين بحسب رؤية الهلال في كل بلد.',
            style: TextStyles.caption.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
