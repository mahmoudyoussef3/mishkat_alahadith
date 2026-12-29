import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/widgets/loading_progress_indicator.dart';

import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/widgets/app_text_button.dart';
import '../../logic/signup_cubit.dart';
import 'package:mishkat_almasabih/core/theming/auth_styles.dart';

class SignupBlocListener extends StatelessWidget {
  const SignupBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignupCubit, SignupState>(
      listenWhen:
          (previous, current) =>
              current is SignupLoading ||
              current is SignupSuccess ||
              current is SignupError,
      listener: (context, state) {
        if (state is SignupLoading) {
          showDialog(
            context: context,
            builder: (context) => loadingProgressIndicator(),
          );
        } else if (state is SignupSuccess) {
          context.pop();
          showSuccessDialog(context);
        } else if (state is SignupError) {
          setupErrorState(context, state.errorMessage);
        }
      },

      child: AppTextButton(
        buttonText: 'إنشاء الحساب',
        onPressed: () {
          if (context.read<SignupCubit>().formKey.currentState!.validate()) {
            context.read<SignupCubit>().emitSignUpStates();
          }
        },
        textStyle: AuthTextStyles.primaryButtonText,
      ),
    );
  }

  void showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تم التسجيل بنجاح'),
            content: const SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text('تم إنشاء حسابك بنجاح. استمتع بتجربتك الجديدة.'),
                ],
              ),
            ),
            actions: <Widget>[
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    context.pushNamed(Routes.loginScreen);
                  },
                  child: const Text('استمرار'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
