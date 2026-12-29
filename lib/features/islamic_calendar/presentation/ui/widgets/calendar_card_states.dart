import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

/// A shimmering stand-in of [height] for a card that is loading.
class CalendarCardShimmer extends StatelessWidget {
  const CalendarCardShimmer({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) =>
      UmmahLoadingList(count: 1, itemHeight: height, padding: EdgeInsets.zero);
}

/// A card that failed to load: the shared error state, with its reason
/// and a retry, inside a card.
class CalendarCardError extends StatelessWidget {
  const CalendarCardError({
    super.key,
    required this.message,
    required this.onRetry,
    this.title,
  });

  final String message;
  final VoidCallback onRetry;

  /// What failed; «تعذر التحميل» by default.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return UmmahCard(
      padding: EdgeInsets.zero,
      child:
          title == null
              ? StateMessage.error(message: message, onRetry: onRetry)
              : StateMessage(
                icon: Icons.cloud_off_rounded,
                title: title,
                subtitle: message,
                actionLabel: 'إعادة المحاولة',
                actionIcon: Icons.refresh_rounded,
                onAction: onRetry,
                tone: StateTone.error,
              ),
    );
  }
}

/// English text from the service, set left to right inside the Arabic
/// layout.
class CalendarLatinText extends StatelessWidget {
  const CalendarLatinText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.textAlign = TextAlign.left,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.ltr,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: style,
  );
}
