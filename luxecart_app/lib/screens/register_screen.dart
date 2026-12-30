import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../main.dart';
import '../widgets/auth_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final first = TextEditingController();
  final last = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [first, last, email, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthForm(
        title: 'Create account',
        buttonText: 'Register',
        fields: [
          AppField('First name', first),
          AppField('Last name', last),
          AppField('Email', email,
              validator: emailField, keyboard: TextInputType.emailAddress),
          AppField('Password', password,
              isPassword: true,
              validator: (v) =>
                  (v?.length ?? 0) < 6 ? 'Use at least 6 characters' : null),
          AppField('Confirm password', confirm,
              isPassword: true,
              isLast: true,
              validator: (v) =>
                  v != password.text ? 'Passwords do not match' : null),
        ],
        onSubmit: () => context.read<AuthRepository>().register(
              firstName: first.text.trim(),
              lastName: last.text.trim(),
              email: email.text.trim(),
              password: password.text,
            ),
        onSuccess: () => Navigator.pushReplacementNamed(context, Routes.verify,
            arguments: email.text.trim()),
      );
}
