import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Tokens {
  const Tokens(this.access, this.refresh, this.expiresAt);
  final String access;
  final String refresh;
  final DateTime expiresAt;

  /// 30 seconds of margin, so a token does not expire mid-request.
  bool get isValid =>
      expiresAt.isAfter(DateTime.now().toUtc().add(const Duration(seconds: 30)));
}

/// Flags go in SharedPreferences (plain text). Tokens go in secure storage.
class SessionStorage {
  static const _onboarding = 'onboarding_done';
  static const _loggedIn = 'logged_in';
  final _secure = const FlutterSecureStorage();

  Future<bool> get onboardingDone async =>
      (await SharedPreferences.getInstance()).getBool(_onboarding) ?? false;

  Future<void> completeOnboarding() async =>
      (await SharedPreferences.getInstance()).setBool(_onboarding, true);

  Future<void> save(Tokens t) async {
    await _secure.write(key: 'access', value: t.access);
    await _secure.write(key: 'refresh', value: t.refresh);
    await _secure.write(key: 'expires', value: t.expiresAt.toIso8601String());
    await (await SharedPreferences.getInstance()).setBool(_loggedIn, true);
  }

  Future<Tokens?> read() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_loggedIn) ?? false)) return null;
    try {
      final access = await _secure.read(key: 'access');
      final refresh = await _secure.read(key: 'refresh');
      final expires = DateTime.tryParse(await _secure.read(key: 'expires') ?? '');
      if (access == null || refresh == null || expires == null) return null;
      return Tokens(access, refresh, expires.toUtc());
    } catch (_) {
      return null; // unreadable storage: ask the user to log in again
    }
  }

  Future<void> clear() async {
    await (await SharedPreferences.getInstance()).remove(_loggedIn);
    await _secure.deleteAll();
  }
}
