import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';

import 'auth_option_button.dart';

class LoginAsGuestButton extends StatelessWidget {
  const LoginAsGuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthOptionButton(
      icon: const Icon(Icons.person_outline_rounded),
      label: 'المتابعة كزائر دون حساب',
      onPressed: () {
        context.pushNamedAndRemoveUntil(
          Routes.homeScreen,
          predicate: (route) => false,
        );
      },
    );
  }
}
