import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/surah_download.dart';
import '../../logic/downloads/surah_downloads_cubit.dart';

/// Saves [surah] as [reciter] recites it on the device, to listen to
/// offline. While it downloads, its progress — tapped, it is cancelled;
/// once saved, a tick — tapped, it offers to remove it. Watches only this
/// surah's download.
class SurahDownloadButton extends StatelessWidget {
  const SurahDownloadButton({
    super.key,
    required this.surah,
    required this.reciter,
    this.color,
    this.activeColor,
  });

  final int surah;
  final HubReciter reciter;

  /// The icon's colour before the download; the palette's muted text by
  /// default.
  final Color? color;

  /// Its colour while downloading and once saved; the palette's accent by
  /// default.
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final idle = color ?? palette.secondaryText;
    final active = activeColor ?? palette.primaryPurple;
    final status = context.select<SurahDownloadsCubit, SurahDownloadStatus>(
      (cubit) => cubit.state.statusOf(surah, reciter.id),
    );
    return switch (status) {
      SurahNotDownloaded() => IconButton(
        tooltip: 'تنزيل للاستماع دون اتصال',
        color: idle,
        onPressed: () => _download(context),
        icon: const Icon(Icons.download_for_offline_outlined),
      ),
      SurahDownloading(:final progress) => IconButton(
        tooltip:
            progress == null
                ? 'جارٍ التنزيل، اضغط للإلغاء'
                : 'جارٍ التنزيل ${_percentOf(progress)}، اضغط للإلغاء',
        color: active,
        onPressed:
            () => context.read<SurahDownloadsCubit>().cancel(surah, reciter.id),
        icon: SizedBox.square(
          dimension: 22.r,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2.4,
                  color: active,
                  backgroundColor: idle.withValues(alpha: 0.25),
                ),
              ),
              Icon(Icons.close_rounded, size: 13.r),
            ],
          ),
        ),
      ),
      SurahDownloaded(:final download) => IconButton(
        tooltip: 'محفوظة على جهازك',
        color: active,
        onPressed: () => _confirmDelete(context, download),
        icon: const Icon(Icons.offline_pin_rounded),
      ),
    };
  }

  Future<void> _download(BuildContext context) async {
    final cubit = context.read<SurahDownloadsCubit>();
    final message = await cubit.download(surah, reciter.id);
    if (!context.mounted) return;
    if (message != null) {
      showErrorSnackbar(context, message);
    } else if (cubit.state.statusOf(surah, reciter.id) case SurahDownloaded(
      :final download,
    )) {
      showInfoSnackbar(
        context,
        'حُفظت سورة ${download.surahNameArabic} للاستماع دون اتصال',
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DownloadedSurah download,
  ) async {
    final cubit = context.read<SurahDownloadsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('حذف التلاوة من جهازك؟'),
            content: Text(
              'سورة ${download.surahNameArabic} بصوت ${reciter.displayName}'
              ' (${_sizeOf(download.sizeBytes)}). '
              'يمكنك تنزيلها مجدداً متى شئت.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('حذف'),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    final deleted = await cubit.delete(surah, reciter.id);
    if (!deleted && context.mounted) {
      showErrorSnackbar(context, 'تعذر حذف التلاوة، حاول مرة أخرى');
    }
  }

  static String _percentOf(double progress) =>
      '${toArabicDigits('${(progress * 100).round()}')}٪';

  static String _sizeOf(int bytes) {
    final megabytes = bytes / (1024 * 1024);
    return '${toArabicDigits(megabytes.toStringAsFixed(1))} ميجابايت';
  }
}
