import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../main.dart';
import '../widgets/auth_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthForm(
        title: 'Log in',
        buttonText: 'Log in',
        fields: [
          AppField('Email', email,
              validator: emailField, keyboard: TextInputType.emailAddress),
          AppField('Password', password, isPassword: true, isLast: true),
        ],
        onSubmit: () => context
            .read<AuthRepository>()
            .login(email.text.trim(), password.text),
        onSuccess: () => Navigator.pushNamedAndRemoveUntil(
            context, Routes.home, (_) => false),
        footer: Column(children: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, Routes.register),
            child: const Text('Create an account'),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, Routes.verify,
                arguments: email.text.trim()),
            child: const Text('Verify your email'),
          ),
        ]),
      );
}
