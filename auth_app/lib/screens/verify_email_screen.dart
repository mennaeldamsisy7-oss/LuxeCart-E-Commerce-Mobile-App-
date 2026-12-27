import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/api_error.dart';
import '../data/auth_repository.dart';
import '../main.dart';
import '../widgets/auth_form.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final email = TextEditingController();
  final code = TextEditingController();
  bool sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (email.text.isEmpty && argument is String) email.text = argument;
  }

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> resend() async {
    if (emailField(email.text) != null) {
      showMessage(context, 'Enter a valid email address first.');
      return;
    }
    setState(() => sending = true);
    var message = 'A new code was requested. Check your email.';
    try {
      await context.read<AuthRepository>().resendOtp(email.text.trim());
    } catch (e) {
      message = apiErrorMessage(e);
    }
    if (!mounted) return;
    setState(() => sending = false);
    showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) => AuthForm(
        title: 'Verify your email',
        buttonText: 'Verify',
        fields: [
          AppField('Email', email,
              validator: emailField, keyboard: TextInputType.emailAddress),
          AppField('Code from your email', code, isLast: true),
        ],
        onSubmit: () => context
            .read<AuthRepository>()
            .verifyEmail(email.text.trim(), code.text.trim()),
        onSuccess: () {
          showMessage(context, 'Email verified. You can now log in.');
          Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
        },
        footer: TextButton(
          onPressed: sending ? null : resend,
          child: Text(sending ? 'Sending...' : 'Resend code'),
        ),
      );
}
