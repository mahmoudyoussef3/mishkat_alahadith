import 'package:flutter/material.dart';

import '../calendar_labels.dart';

/// An event's name: in Arabic for the well-known ones, otherwise as the
/// service sent it, set left to right.
class EventNameText extends StatelessWidget {
  const EventNameText(this.name, {super.key, this.style, this.maxLines = 2});

  final String name;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final arabic = arabicEventName(name);
    return Text(
      arabic ?? name,
      textDirection: arabic == null ? TextDirection.ltr : null,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
