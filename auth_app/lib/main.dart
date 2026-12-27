import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/auth_repository.dart';
import 'placeholder/home_placeholder.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/verify_email_screen.dart';

const appName = 'MyShop'; // placeholder name

void main() {
  runApp(RepositoryProvider(create: (_) => AuthRepository(), child: const App()));
}

/// Route names. Change `home` in the map below to plug in the real Home screen.
class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verify = '/verify';
  static const home = '/home';
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0B6E69),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.onboarding: (_) => const OnboardingScreen(),
        Routes.login: (_) => const LoginScreen(),
        Routes.register: (_) => const RegisterScreen(),
        Routes.verify: (_) => const VerifyEmailScreen(),
        Routes.home: (_) => const HomePlaceholder(),
      },
    );
  }
}
