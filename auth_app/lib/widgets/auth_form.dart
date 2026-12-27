import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/form_cubit.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String? requiredField(String? v) =>
    (v == null || v.trim().isEmpty) ? 'This field is required' : null;

String? emailField(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
        ? null
        : 'Enter a valid email address';

class AppField extends StatefulWidget {
  const AppField(this.label, this.controller,
      {super.key,
      this.validator = requiredField,
      this.keyboard,
      this.isPassword = false,
      this.isLast = false});

  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType? keyboard;
  final bool isPassword;
  final bool isLast;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool hidden = widget.isPassword;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboard,
          obscureText: hidden,
          autocorrect: false,
          textInputAction:
              widget.isLast ? TextInputAction.done : TextInputAction.next,
          decoration: InputDecoration(
            labelText: widget.label,
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: hidden ? 'Show password' : 'Hide password',
                    icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => hidden = !hidden),
                  )
                : null,
          ),
        ),
      );
}

/// Shared layout: title, fields, submit button with spinner, footer links.
class AuthForm extends StatefulWidget {
  const AuthForm(
      {super.key,
      required this.title,
      required this.fields,
      required this.buttonText,
      required this.onSubmit,
      required this.onSuccess,
      this.footer});

  final String title;
  final List<Widget> fields;
  final String buttonText;
  final Future<void> Function() onSubmit;
  final VoidCallback onSuccess;
  final Widget? footer;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => FormCubit(),
        child: BlocConsumer<FormCubit, FormStatus>(
          listener: (context, state) {
            if (state is FormFailure) showMessage(context, state.message);
            if (state is FormSuccess) widget.onSuccess();
          },
          builder: (context, state) {
            final loading = state is FormLoading;
            return PopScope(
              canPop: !loading,
              child: Scaffold(
                appBar: AppBar(),
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: AbsorbPointer(
                          absorbing: loading,
                          child: Form(
                            key: formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(widget.title,
                                    style: Theme.of(context).textTheme.headlineMedium),
                                const SizedBox(height: 24),
                                ...widget.fields,
                                FilledButton(
                                  onPressed: () {
                                    if (!formKey.currentState!.validate()) return;
                                    FocusScope.of(context).unfocus();
                                    context.read<FormCubit>().run(widget.onSubmit);
                                  },
                                  child: loading
                                      ? const SizedBox.square(
                                          dimension: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2, color: Colors.white))
                                      : Text(widget.buttonText),
                                ),
                                if (widget.footer != null) widget.footer!,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
}
