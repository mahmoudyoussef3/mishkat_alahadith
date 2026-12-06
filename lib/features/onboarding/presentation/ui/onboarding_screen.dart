import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/core/widgets/welcome_artwork.dart';
import 'package:mishkat_almasabih/features/onboarding/presentation/logic/onboarding_cubit.dart';

import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

import 'onboarding_illustration.dart';

const _pages = [
  (
    topic: OnboardingTopic.quran,
    section: 'القرآن الكريم',
    title: 'اقرأ القرآن على طريقتك',
    description:
        'تصفّح المصحف، واستمع إلى تلاوات قرّائك المفضّلين، وارجع إلى التفسير لفهم الآيات.',
  ),
  (
    topic: OnboardingTopic.hadith,
    section: 'مكتبة الحديث',
    title: 'اقرأ الحديث وارجع إلى مصادره',
    description:
        'تصفّح كتب الحديث وأبوابها، وابحث في النصوص والتصنيفات، واحفظ ما تود الرجوع إليه.',
  ),
  (
    topic: OnboardingTopic.worship,
    section: 'أدوات المسلم',
    title: 'عبادتك على مدار اليوم',
    description:
        'تابع مواقيت الصلاة، وحدّد اتجاه القبلة، واقرأ أذكار الصباح والمساء والأدعية.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  bool _completing = false;
  bool _completionFailed = false;

  bool get _isLastPage => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (!_controller.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: AppMotion.base,
        curve: AppMotion.curve,
      );
    }
  }

  Future<void> _complete() async {
    if (_completing) return;
    setState(() {
      _completing = true;
      _completionFailed = false;
    });
    try {
      await context.read<OnboardingCubit>().complete();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _completing = false;
        _completionFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette =
        theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light;

    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: (context, state) async {
        if (state is OnboardingCompleted) {
          await context.pushNamed(Routes.loginScreen);
          if (mounted) setState(() => _completing = false);
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: palette.secondaryBackground,
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.primarySoft, palette.secondaryBackground],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 528),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.s6,
                          AppSpacing.s1,
                          AppSpacing.s4,
                          AppSpacing.s1,
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              WelcomeArtwork.logoAsset,
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Expanded(
                              child: Text(
                                mishkatAppName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: palette.primaryText,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _completing ? null : _complete,
                              style: TextButton.styleFrom(
                                foregroundColor: palette.purpleText,
                                disabledForegroundColor: palette.disabledText,
                              ),
                              child: const Text('تخطّي'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _controller,
                          physics:
                              _completing
                                  ? const NeverScrollableScrollPhysics()
                                  : null,
                          onPageChanged: (page) => setState(() => _page = page),
                          itemCount: _pages.length,
                          itemBuilder: (context, index) {
                            final page = _pages[index];
                            return LayoutBuilder(
                              builder:
                                  (
                                    context,
                                    constraints,
                                  ) => SingleChildScrollView(
                                    padding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                          AppSpacing.s6,
                                          AppSpacing.s2,
                                          AppSpacing.s6,
                                          AppSpacing.s3,
                                        ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        OnboardingIllustration(
                                          topic: page.topic,
                                          height: (constraints.maxHeight * 0.53)
                                              .clamp(168.0, 300.0),
                                        ),
                                        const SizedBox(height: AppSpacing.s6),
                                        Text(
                                          page.section,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: palette.purpleText,
                                              ),
                                        ),
                                        const SizedBox(height: AppSpacing.s1),
                                        Semantics(
                                          header: true,
                                          child: Text(
                                            page.title,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.displayMedium
                                                ?.copyWith(
                                                  color: palette.primaryText,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.s2),
                                        Text(
                                          page.description,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color: palette.secondaryText,
                                                height: 1.8,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.s6,
                          AppSpacing.s2,
                          AppSpacing.s6,
                          AppSpacing.s3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              label: 'الصفحة ${['١', '٢', '٣'][_page]} من ٣',
                              liveRegion: true,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (
                                    var index = 0;
                                    index < _pages.length;
                                    index++
                                  )
                                    AnimatedContainer(
                                      duration:
                                          MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : AppMotion.base,
                                      curve: AppMotion.curve,
                                      margin: const EdgeInsetsDirectional.only(
                                        end: AppSpacing.s1,
                                      ),
                                      width: index == _page ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        color:
                                            index == _page
                                                ? palette.primaryPurple
                                                : palette.mediumGray,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_completionFailed)
                              Semantics(
                                liveRegion: true,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.s2,
                                  ),
                                  child: Text(
                                    'تعذّر حفظ التقدّم. حاول مرة أخرى.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 13,
                                      color: palette.error,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: AppSpacing.s3),
                            Row(
                              children: [
                                if (_page > 0) ...[
                                  // Not AppIconButton: this screen is laid
                                  // out without ScreenUtil.
                                  IconButton.outlined(
                                    onPressed:
                                        _completing
                                            ? null
                                            : () => _goToPage(_page - 1),
                                    tooltip: 'السابق',
                                    style: IconButton.styleFrom(
                                      minimumSize: const Size.square(
                                        AppSizes.button,
                                      ),
                                      foregroundColor: palette.primaryText,
                                      backgroundColor: palette.cardBackground,
                                      side: BorderSide(color: palette.border),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                      ),
                                    ),
                                    icon: const BackButtonIcon(),
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                ],
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(
                                        0,
                                        AppSizes.button,
                                      ),
                                    ),
                                    onPressed:
                                        _completing
                                            ? null
                                            : (_isLastPage
                                                ? _complete
                                                : () => _goToPage(_page + 1)),
                                    child: Text(
                                      _completing
                                          ? 'جارٍ المتابعة…'
                                          : (_isLastPage
                                              ? 'ابدأ الآن'
                                              : 'التالي'),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
