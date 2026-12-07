import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/entities/hub_reading.dart';
import '../../../../domain/services/tajweed_markup.dart';
import '../hub_visuals.dart';

class FeaturedAyahShareSheet extends StatefulWidget {
  const FeaturedAyahShareSheet({super.key, required this.ayah});

  final FeaturedAyah ayah;

  @override
  State<FeaturedAyahShareSheet> createState() => _FeaturedAyahShareSheetState();
}

const _logo = AssetImage('assets/images/app_logo.png');
const _pattern = AssetImage('assets/images/islamic_pattern.jpg');

class _FeaturedAyahShareSheetState extends State<FeaturedAyahShareSheet> {
  final _cardKey = GlobalKey();
  bool _sharing = false;

  String get _surah => 'سورة ${widget.ayah.surahNameArabic}';
  String get _number => ayahLabel(widget.ayah.verse.ayah);
  String get _verse => TajweedMarkup.strip(widget.ayah.verse.arabic);

  Future<void> _share(
    BuildContext anchorContext, {
    required bool asImage,
  }) async {
    if (_sharing) return;
    final anchor = anchorContext.findRenderObject()! as RenderBox;
    final origin = anchor.localToGlobal(Offset.zero) & anchor.size;

    setState(() => _sharing = true);
    try {
      if (asImage) {
        await Future.wait([
          precacheImage(_logo, context),
          precacheImage(_pattern, context),
        ]);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;

        final boundary =
            _cardKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(
          pixelRatio: 1080 / boundary.size.width,
        );
        try {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          if (bytes == null) throw StateError('PNG encoding failed');
          if (!mounted) return;

          await SharePlus.instance.share(
            ShareParams(
              files: [
                XFile.fromData(
                  bytes.buffer.asUint8List(
                    bytes.offsetInBytes,
                    bytes.lengthInBytes,
                  ),
                  mimeType: 'image/png',
                ),
              ],
              fileNameOverrides: [
                'mishkat-ayah-${widget.ayah.surahNumber}-${widget.ayah.verse.ayah}.png',
              ],
              sharePositionOrigin: origin,
            ),
          );
        } finally {
          image.dispose();
        }
      } else {
        await SharePlus.instance.share(
          ShareParams(
            text: '$_verse\n\n﴿$_surah · $_number﴾',
            sharePositionOrigin: origin,
          ),
        );
      }
    } catch (_) {
      if (mounted) showErrorSnackbar(context, 'تعذرت المشاركة، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'مشاركة آية اليوم',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: _AyahShareCard(
                        surah: _surah,
                        verse: _verse,
                        number: _number,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Builder(
              builder:
                  (context) => OverflowBar(
                    alignment: MainAxisAlignment.center,
                    overflowAlignment: OverflowBarAlignment.center,
                    spacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed:
                            _sharing
                                ? null
                                : () => _share(context, asImage: true),
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('مشاركة الصورة'),
                      ),
                      TextButton(
                        onPressed:
                            _sharing
                                ? null
                                : () => _share(context, asImage: false),
                        child: const Text('مشاركة كنص'),
                      ),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahShareCard extends StatelessWidget {
  const _AyahShareCard({
    required this.surah,
    required this.verse,
    required this.number,
  });

  final String surah;
  final String verse;
  final String number;

  static const _paper = Color(0xFFFCF8EE);
  static const _ink = Color(0xFF282017);
  static const _gold = Color(0xFF8B6738);
  static const _line = Color(0xFFC6AA7C);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'Amiri', color: _ink, fontSize: 17),
        child: Container(
          color: _paper,
          padding: const EdgeInsets.all(7),
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: _line)),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDDFC4),
                    border: Border.all(color: _line),
                    borderRadius: BorderRadius.circular(5),
                    image: const DecorationImage(
                      image: _pattern,
                      fit: BoxFit.cover,
                      opacity: 0.26,
                      colorFilter: ColorFilter.mode(_gold, BlendMode.modulate),
                    ),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _paper,
                      border: Border.all(color: _line),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      surah,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 14, 4, 8),
                  child: Text(
                    verse,
                    textAlign: TextAlign.center,
                    style: QuranTextStyles.mushafText(color: _ink, size: 26),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: _line),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(number, style: const TextStyle(color: _gold)),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: _line, height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: const Image(image: _logo, width: 28, height: 28),
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      mishkatAppName,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
