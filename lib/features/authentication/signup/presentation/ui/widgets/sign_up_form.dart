import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/app_text_form_field.dart';
import '../../logic/signup_cubit.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  bool isPasswordObscureText = false;
  bool isPasswordConfirmationObscureText = false;

  @override
  Widget build(BuildContext context) {
    final signupCubit = context.read<SignupCubit>();

    return Form(
      key: signupCubit.formKey,
      child: Column(
        children: [
          AppTextFormField(
            controller: signupCubit.userNameController,

            label: 'الاسم الكامل',
            hintText: '',
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال الاسم الكامل';
              }
              if (value.length < 3) {
                return 'الاسم يجب أن يكون 3 أحرف على الأقل';
              }
              return null;
            },
          ),

          SizedBox(height: AppSpacing.s4.h),

          AppTextFormField(
            controller: signupCubit.emailController,
            label: 'البريد الإلكتروني',
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال البريد الإلكتروني';
              }
              if (!RegExp(
                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
              ).hasMatch(value)) {
                return 'يرجى إدخال بريد إلكتروني صحيح';
              }
              return null;
            },
          ),

          SizedBox(height: AppSpacing.s4.h),

          AppTextFormField(
            controller: signupCubit.passwordController,
            label: 'كلمة المرور',
            hintText: '',
            helperText: '٦ أحرف على الأقل',
            textInputAction: TextInputAction.next,
            isObscureText: !isPasswordObscureText,
            suffixIcon: IconButton(
              tooltip:
                  isPasswordObscureText
                      ? 'إخفاء كلمة المرور'
                      : 'إظهار كلمة المرور',
              icon: Icon(
                isPasswordObscureText ? Icons.visibility_off : Icons.visibility,
                size: 20.r,
              ),
              onPressed: () {
                setState(() {
                  isPasswordObscureText = !isPasswordObscureText;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال كلمة المرور';
              }
              if (value.length < 6) {
                return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
              }
              return null;
            },
          ),

          SizedBox(height: AppSpacing.s4.h),

          AppTextFormField(
            controller: signupCubit.confirmPasswordController,
            label: 'تأكيد كلمة المرور',
            hintText: '',
            isObscureText: !isPasswordConfirmationObscureText,
            suffixIcon: IconButton(
              tooltip:
                  isPasswordConfirmationObscureText
                      ? 'إخفاء كلمة المرور'
                      : 'إظهار كلمة المرور',
              icon: Icon(
                isPasswordConfirmationObscureText
                    ? Icons.visibility_off
                    : Icons.visibility,
                size: 20.r,
              ),
              onPressed: () {
                setState(() {
                  isPasswordConfirmationObscureText =
                      !isPasswordConfirmationObscureText;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى تأكيد كلمة المرور';
              }
              if (value != signupCubit.passwordController.text) {
                return 'كلمة المرور غير متطابقة';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
