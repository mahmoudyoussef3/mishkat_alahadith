import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/send_suggestion/presentation/logic/send_suggestion_cubit.dart';

/// "شاركنا اقتراحاتك": one field and a send button, with a note that only
/// the suggestion itself is sent.
class SuggestionForm extends StatefulWidget {
  const SuggestionForm({super.key});

  @override
  State<SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends State<SuggestionForm> {
  final TextEditingController _ctrl = TextEditingController();

  void _onSend() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
      showInfoSnackbar(context, 'من فضلك اكتب اقتراحك أولًا');
      return;
    }

    context.read<SendSuggestionCubit>().send(text);
  }

  void _onSendStateChanged(BuildContext context, SendSuggestionState state) {
    if (state is SendSuggestionSent) {
      _ctrl.clear();
      showInfoSnackbar(context, 'تم إرسال الاقتراح بنجاح ✓');
      Navigator.of(context).pop();
    } else if (state is SendSuggestionFailed) {
      showErrorSnackbar(context, 'فشل إرسال الاقتراح — حاول مرة أخرى');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return BlocListener<SendSuggestionCubit, SendSuggestionState>(
      listener: _onSendStateChanged,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: palette.secondaryBackground,
          body: SafeArea(
            child: Column(
              children: [
                const DetailHeader(
                  title: 'شاركنا اقتراحاتك',
                  subtitle: 'آراؤكم تهمنا وتساعدنا على التطور',
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter.w,
                      AppSpacing.s6.h,
                      AppSpacing.gutter.w,
                      AppSpacing.s8.h,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 550),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'اقتراحك يساعدنا في تحسين التجربة وتقديم أفضل محتوى',
                              style: TextStyles.bodyLarge.copyWith(
                                fontSize: 15.sp,
                                color: palette.secondaryText,
                              ),
                            ),
                            SizedBox(height: AppSpacing.s4.h),
                            TextField(
                              controller: _ctrl,
                              maxLines: screenHeight > 700 ? 6 : 4,
                              maxLength: 500,
                              textAlign: TextAlign.right,
                              decoration: const InputDecoration(
                                hintText: 'اكتب اقتراحك هنا',
                              ),
                              style: TextStyles.bodyLarge.copyWith(
                                fontSize: 15.sp,
                                color: palette.primaryText,
                              ),
                            ),
                            SizedBox(height: AppSpacing.s1.h),
                            Text(
                              'لن يتم إرسال بريدك الإلكتروني أو اسم المستخدم، مجرد اقتراحك فقط.',
                              style: TextStyles.caption,
                            ),
                            SizedBox(height: AppSpacing.s6.h),
                            BlocBuilder<
                              SendSuggestionCubit,
                              SendSuggestionState
                            >(
                              builder: (context, state) {
                                final loading = state is SendSuggestionSending;
                                return FilledButton.icon(
                                  onPressed: loading ? null : _onSend,
                                  style: FilledButton.styleFrom(
                                    minimumSize: Size.fromHeight(
                                      AppSizes.button.h,
                                    ),
                                  ),
                                  icon:
                                      loading
                                          ? SizedBox.square(
                                            dimension: 18.r,
                                            child:
                                                const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                          )
                                          : Icon(
                                            Icons.send_rounded,
                                            size: 20.r,
                                          ),
                                  label: Text(
                                    loading ? 'جارٍ الإرسال' : 'إرسال الاقتراح',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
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
