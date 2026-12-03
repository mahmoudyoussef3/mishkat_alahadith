import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:url_launcher/url_launcher.dart';

/// An outlined icon button that opens [url] outside the app.
class BuildSocialIcon extends StatelessWidget {
  const BuildSocialIcon({
    super.key,
    required this.icon,
    required this.url,
    this.label,
  });
  final IconData icon;
  final String url;

  /// Read by screen readers and shown on long press.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      tooltip: label,
      icon: icon,
      variant: AppIconButtonVariant.outlined,
      onPressed: () async {
        final Uri uri = Uri.parse(url);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
    );
  }
}
