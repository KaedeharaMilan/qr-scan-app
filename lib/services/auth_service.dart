import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyUser = 'username';
  static const _keyDark = 'is_dark';

  Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_keyLoggedIn) ?? false;
  }

  Future<void> login(String username) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_keyLoggedIn, true);
    await p.setString(_keyUser, username);
  }

  Future<void> register(String username) async {
    // Dummy register: same as login
    await login(username);
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_keyLoggedIn);
    await p.remove(_keyUser);
  }

  Future<String?> username() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_keyUser);
  }

  Future<bool> isDarkMode() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_keyDark) ?? false;
  }

  Future<void> setDarkMode(bool dark) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_keyDark, dark);
  }
}
