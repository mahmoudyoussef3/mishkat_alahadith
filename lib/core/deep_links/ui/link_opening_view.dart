import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

/// What a screen opened by a hadith link shows while the hadith loads, or
/// why it could not ([error]).
class LinkOpeningView extends StatelessWidget {
  const LinkOpeningView({super.key, this.error, required this.onRetry});

  /// Why the hadith could not be loaded; null while it loads.
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          child: Center(
            child:
                error != null
                    ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StateMessage.error(
                          message: 'تعذر فتح الرابط: $error',
                          onRetry: onRetry,
                        ),
                        TextButton(
                          onPressed:
                              () => Navigator.of(
                                context,
                              ).pushNamedAndRemoveUntil(
                                Routes.homeScreen,
                                (route) => false,
                              ),
                          child: const Text('العودة إلى الرئيسية'),
                        ),
                      ],
                    )
                    : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox.square(
                          dimension: 32,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'جاري فتح الحديث…',
                          style: TextStyles.caption.copyWith(
                            color: ColorsManager.gray,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}

/// Once the hadith a link points to has loaded, resets the stack to Home
/// with [routeName] above it.
void openLinkedHadith(
  BuildContext context,
  String routeName, {
  Object? arguments,
}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // A newer link opened on top owns navigation now.
    if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return;
    }
    final navigator = Navigator.of(context);
    navigator.pushNamedAndRemoveUntil(Routes.homeScreen, (route) => false);
    navigator.pushNamed(routeName, arguments: arguments);
  });
}
