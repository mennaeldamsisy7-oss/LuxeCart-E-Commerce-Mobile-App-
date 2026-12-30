import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../main.dart';
import '../widgets/auth_form.dart';

/// Holds the next route once it has been decided.
class SplashCubit extends Cubit<({String route, String? message})?> {
  SplashCubit(this.repo) : super(null);
  final AuthRepository repo;

  Future<void> start() async {
    final minimum = Future<void>.delayed(const Duration(seconds: 1));
    var route = Routes.login;
    String? message;
    try {
      if (!await repo.storage.onboardingDone) {
        route = Routes.onboarding;
      } else {
        final status = await repo.restoreSession();
        if (status == SessionStatus.active) route = Routes.home;
        if (status == SessionStatus.unreachable) {
          message = 'Could not renew your session. Reopen the app when you are online.';
        }
      }
    } catch (_) {
      message = 'Could not load your session. Please log in.';
    }
    await minimum;
    if (!isClosed) emit((route: route, message: message));
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        lazy: false,
        create: (context) => SplashCubit(context.read<AuthRepository>())..start(),
        child: BlocListener<SplashCubit, ({String route, String? message})?>(
          listener: (context, next) {
            if (next == null) return;
            if (next.message != null) showMessage(context, next.message!);
            Navigator.pushReplacementNamed(context, next.route);
          },
          child: const Scaffold(
            body: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.shopping_bag, size: 96, color: Color(0xFF0B6E69)),
                SizedBox(height: 12),
                Text(appName, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                SizedBox(height: 32),
                CircularProgressIndicator(),
              ]),
            ),
          ),
        ),
      );
}
