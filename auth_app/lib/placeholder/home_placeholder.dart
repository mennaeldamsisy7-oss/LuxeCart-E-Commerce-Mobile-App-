import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../main.dart';


class HomePlaceholder extends StatefulWidget {
  const HomePlaceholder({super.key});

  @override
  State<HomePlaceholder> createState() => _HomePlaceholderState();
}

class _HomePlaceholderState extends State<HomePlaceholder> {
  bool busy = false;

  Future<void> logout() async {
    setState(() => busy = true);
    await context.read<AuthRepository>().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text("You're logged in successfully"),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : logout,
              child: Text(busy ? 'Logging out...' : 'Log out'),
            ),
          ]),
        ),
      );
}
