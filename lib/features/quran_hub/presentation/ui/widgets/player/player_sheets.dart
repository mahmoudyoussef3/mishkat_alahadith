import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';

import '../../../../domain/entities/hub_catalog.dart';
import '../../../../domain/services/surah_filter.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../../logic/common/hub_load.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../hub_visuals.dart';

Future<void> _sheet(BuildContext context, WidgetBuilder builder) {
  final listen = context.read<QuranListenCubit>();
  final catalog = context.read<QuranCatalogCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
    builder:
        (sheetContext) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: listen),
            BlocProvider.value(value: catalog),
          ],
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Builder(builder: builder),
          ),
        ),
  );
}

/// The surahs queued, the one playing marked; tapping one plays it.
Future<void> showListenQueueSheet(BuildContext context) =>
    _sheet(context, (context) => const _QueueSheet());

class _QueueSheet extends StatefulWidget {
  const _QueueSheet();

  @override
  State<_QueueSheet> createState() => _QueueSheetState();
}

class _QueueSheetState extends State<_QueueSheet> {
  final _search = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final state = context.watch<QuranListenCubit>().state;
    final catalog = context.watch<QuranCatalogCubit>().state.dataOrNull;
    if (state is! ListenActive) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 32),
        child: StateMessage(
          icon: Icons.queue_music_rounded,
          title: 'قائمة التشغيل فارغة',
          subtitle: 'اختر سورة لتبدأ الاستماع',
        ),
      );
    }
    final queue = state.queue;
    final matching =
        catalog == null
            ? null
            : {for (final s in filterSurahs(catalog.surahs, _filter)) s.number};
    final entries = [
      for (var i = 0; i < queue.surahs.length; i++)
        if (matching == null || matching.contains(queue.surahs[i]))
          (index: i, number: queue.surahs[i]),
    ];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder:
          (context, controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سور القرآن الكريم',
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${toArabicDigits('${queue.surahs.length}')} سورة · اختر سورة لتشغيلها',
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                    if (catalog != null) ...[
                      SizedBox(height: 12.h),
                      UmmahSearchField(
                        controller: _search,
                        hint: 'ابحث باسم السورة أو رقمها',
                        onChanged: (value) => setState(() => _filter = value),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child:
                    entries.isEmpty
                        ? const StateMessage(
                          icon: Icons.search_off_rounded,
                          title: 'لا توجد سورة بهذا الاسم',
                          subtitle: 'جرّب البحث بكلمة أخرى أو برقم السورة',
                        )
                        : ListView.builder(
                          controller: controller,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                          itemCount: entries.length,
                          itemBuilder: (context, i) {
                            final number = entries[i].number;
                            final surah = catalog?.surah(number);
                            final current = entries[i].index == queue.position;
                            return UmmahListTile(
                              selected: current,
                              onTap: () {
                                Navigator.of(context).pop();
                                context.read<QuranListenCubit>().jumpTo(number);
                              },
                              leading: UmmahNumberBadge(
                                number: number,
                                active: current,
                              ),
                              title:
                                  surah == null
                                      ? 'سورة ${toArabicDigits('$number')}'
                                      : 'سورة ${surah.nameArabic}',
                              subtitle:
                                  surah == null ? null : surahSubtitle(surah),
                              trailing:
                                  current
                                      ? Icon(
                                        state.isPlaying
                                            ? Icons.graphic_eq_rounded
                                            : Icons.play_arrow_rounded,
                                        color: palette.primaryPurple,
                                      )
                                      : null,
                            );
                          },
                        ),
              ),
            ],
          ),
    );
  }
}

/// Stop after 15, 30, 45 or 60 minutes, or cancel the timer set.
Future<void> showSleepTimerSheet(BuildContext context) =>
    _sheet(context, (context) => const _SleepSheet());

class _SleepSheet extends StatelessWidget {
  const _SleepSheet();

  static const _choices = [5, 15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<QuranListenCubit>();
    final endsAt = cubit.sleepEndsAt;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'مؤقت النوم',
              style: TextStyles.titleLarge.copyWith(
                color: palette.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              endsAt == null
                  ? 'يوقف التلاوة تلقائياً بعد المدة التي تختارها'
                  : 'تتوقف التلاوة بعد ${toArabicDigits('${endsAt.difference(DateTime.now()).inMinutes + 1}')} دقيقة تقريباً',
              style: TextStyles.caption.copyWith(color: palette.secondaryText),
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final minutes in _choices)
                  ActionChip(
                    label: Text('${toArabicDigits('$minutes')} دقيقة'),
                    onPressed: () {
                      cubit.setSleepTimer(Duration(minutes: minutes));
                      Navigator.of(context).pop();
                      showInfoSnackbar(
                        context,
                        'ستتوقف التلاوة بعد ${toArabicDigits('$minutes')} دقيقة',
                      );
                    },
                  ),
              ],
            ),
            if (endsAt != null) ...[
              SizedBox(height: 12.h),
              OutlinedButton.icon(
                onPressed: () {
                  cubit.setSleepTimer(null);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.timer_off_rounded),
                label: const Text('إلغاء المؤقت'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The reciters, the listener's marked; picking one carries on with them.
Future<void> showReciterPickerSheet(BuildContext context) =>
    _sheet(context, (context) => const _ReciterSheet());

class _ReciterSheet extends StatelessWidget {
  const _ReciterSheet();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final catalog = context.watch<QuranCatalogCubit>().state;
    final selected = context.select<QuranListenCubit, int>(
      (cubit) => cubit.state.preferences.reciterId,
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      builder:
          (context, controller) => switch (catalog) {
            HubLoaded(:final data) => ListView.builder(
              controller: controller,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: data.reciters.length,
              itemBuilder: (context, index) {
                final reciter = data.reciters[index];
                return UmmahListTile(
                  selected: reciter.id == selected,
                  onTap: () => _pick(context, reciter),
                  leading: ReciterAvatar(reciter: reciter, size: 44.r),
                  title: reciter.displayName,
                  subtitle: reciter.name,
                  trailing:
                      reciter.id == selected
                          ? Icon(
                            Icons.check_circle_rounded,
                            color: palette.primaryPurple,
                          )
                          : null,
                );
              },
            ),
            HubLoadFailed(:final message) => StateMessage.error(
              message: message,
              onRetry: context.read<QuranCatalogCubit>().load,
            ),
            HubLoading() => const Center(child: CircularProgressIndicator()),
          },
    );
  }

  Future<void> _pick(BuildContext context, HubReciter reciter) async {
    final cubit = context.read<QuranListenCubit>();
    Navigator.of(context).pop();
    final saved = await cubit.selectReciter(reciter);
    if (!saved && context.mounted) {
      showErrorSnackbar(context, 'تعذر حفظ اختيارك لمرة قادمة');
    }
  }
}
