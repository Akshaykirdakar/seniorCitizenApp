import 'package:shared_preferences/shared_preferences.dart';

class Session {
  final String mobile;
  final String role; // admin | user

  const Session({required this.mobile, required this.role});

  bool get isAdmin => role == "admin";
}

class SessionService {
  static const _mobileKey = "session_mobile";
  static const _roleKey = "session_role";

  static Future<Session?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final mobile = prefs.getString(_mobileKey);
    final role = prefs.getString(_roleKey);

    if (mobile == null || mobile.trim().isEmpty) return null;
    if (role == null || role.trim().isEmpty) return null;

    return Session(mobile: mobile, role: role);
  }

  static Future<void> save({required String mobile, required String role}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mobileKey, mobile.trim());
    await prefs.setString(_roleKey, role.trim());
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_mobileKey);
    await prefs.remove(_roleKey);
  }
}

