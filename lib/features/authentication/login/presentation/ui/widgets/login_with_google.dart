import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/logic/cubit/login_cubit.dart';

import '../../../../presentation/widgets/auth_option_button.dart';

/// Outlined, full-width sign-in with Google.
class LoginWithGoogle extends StatelessWidget {
  const LoginWithGoogle({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthOptionButton(
      icon: const FaIcon(FontAwesomeIcons.google),
      label: 'تسجيل الدخول عبر جوجل',
      onPressed: () {
        context.read<LoginCubit>().emitGoogleLoginStates();
      },
    );
  }
}
