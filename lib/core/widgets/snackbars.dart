import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

/// Feedback snackbars. All share the theme's ink surface; the leading icon
/// carries the meaning, so a failure never turns the whole bar red.
void _show(BuildContext context, String message, IconData icon, Color tint) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, size: 20, color: tint),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Confirms a save to bookmarks.
void showBookmarkSnackbar(BuildContext context, String message) => _show(
  context,
  message,
  Icons.bookmark_added_rounded,
  ColorsManager.isDark ? ColorsManager.success : const Color(0xFF7BC9A0),
);

/// Reports a failure.
void showErrorSnackbar(BuildContext context, String message) => _show(
  context,
  message,
  Icons.error_outline_rounded,
  ColorsManager.isDark ? ColorsManager.error : const Color(0xFFF0948A),
);

/// Neutral confirmation in the theme's snackbar style.
void showInfoSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
