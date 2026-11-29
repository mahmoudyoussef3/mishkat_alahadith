import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';

/// The page every UmmahAPI feature screen is drawn on: right to left, the
/// reading paper behind, a [DetailHeader] on top and [slivers] under it,
/// pulled down to [onRefresh] when given.
///
/// Content is held to a readable width on tablets.
class UmmahScreen extends StatelessWidget {
  const UmmahScreen({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.actions = const [],
    this.headerBottom,
    this.onRefresh,
    this.controller,
    this.floatingActionButton,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Under the title, above the hairline: a search field, filters, tabs.
  final Widget? headerBottom;
  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget scroll = CustomScrollView(
      controller: controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        ...slivers,
        SliverToBoxAdapter(child: SizedBox(height: 32.h)),
      ],
    );
    final refresh = onRefresh;
    if (refresh != null) {
      scroll = RefreshIndicator(
        onRefresh: refresh,
        color: palette.primaryPurple,
        child: scroll,
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.secondaryBackground,
        floatingActionButton: floatingActionButton,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              DetailHeader(
                title: title,
                subtitle: subtitle,
                actions: actions,
                bottom: headerBottom,
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: scroll,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
