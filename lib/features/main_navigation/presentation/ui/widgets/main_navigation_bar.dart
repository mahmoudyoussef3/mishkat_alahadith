import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';

/// The app's tabs, with a raised Quran action centered above the bar.
class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final MainTab selected;
  final ValueChanged<MainTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return ColoredBox(
      color: palette.secondaryBackground,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(8, 0, 8, 6),
        child: Semantics(
          role: SemanticsRole.tabBar,
          explicitChildNodes: true,
          container: true,
          child: Stack(
            children: [
              Positioned.fill(
                top: 18,
                child: DecoratedBox(decoration: AppSurfaces.card(palette)),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final tab in MainTab.values)
                      Expanded(
                        child:
                            tab == MainTab.quran
                                ? _QuranAction(
                                  selected: selected == tab,
                                  onTap: () => onSelected(tab),
                                )
                                : _TabButton(
                                  tab: tab,
                                  selected: selected == tab,
                                  onTap: () => onSelected(tab),
                                ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final MainTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (label, icon, activeIcon) = switch (tab) {
      MainTab.home => ('الرئيسية', Icons.home_outlined, Icons.home_rounded),
      MainTab.library => (
        'الأحاديث',
        Icons.local_library_outlined,
        Icons.local_library_rounded,
      ),
      MainTab.saved => (
        'المحفوظات',
        Icons.bookmark_border_rounded,
        Icons.bookmark_rounded,
      ),
      MainTab.profile => (
        'حسابي',
        Icons.person_outline_rounded,
        Icons.person_rounded,
      ),
      MainTab.quran => (
        'القرآن',
        Icons.menu_book_outlined,
        Icons.menu_book_rounded,
      ),
    };
    final color = selected ? palette.purpleText : palette.secondaryText;
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Ink(
                  width: 38,
                  height: 30,
                  decoration: ShapeDecoration(
                    color:
                        selected ? palette.primaryPurple : Colors.transparent,
                    shape: const StadiumBorder(),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    size: AppSizes.icon,
                    color: selected ? Colors.white : color,
                  ),
                ),
                const SizedBox(height: 3),
                _NavLabel(label, color: color, selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuranAction extends StatelessWidget {
  static const _label = 'القران الكريم';

  const _QuranAction({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      label: _label,
      onTap: onTap,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: null,
            tooltip: _label,
            onPressed: onTap,
            shape: CircleBorder(
              side: BorderSide(color: palette.cardBackground, width: 3),
            ),
            elevation: 3,
            backgroundColor: palette.primaryPurple,
            foregroundColor: Colors.white,
            child: Icon(
              selected ? Icons.menu_book_rounded : Icons.menu_book_outlined,
              size: 26,
            ),
          ),
          const SizedBox(height: 5),
          _NavLabel(_label, color: palette.purpleText, selected: selected),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel(this.text, {required this.color, required this.selected});

  final String text;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}
