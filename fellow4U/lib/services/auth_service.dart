import 'package:shared_preferences/shared_preferences.dart';

/// AuthService — quản lý trạng thái đăng nhập
/// Lưu userId và token vào SharedPreferences
/// để app nhớ đăng nhập sau khi tắt/mở lại
class AuthService {
  static const _keyUserId = 'userId';
  static const _keyToken = 'token';
  static const _keyFirstName = 'firstName';
  static const _keyLastName = 'lastName';

  // ── Lưu thông tin sau khi đăng nhập thành công ──────────────────────────

  static Future<void> saveSession({
    required String userId,
    required String token,
    required String firstName,
    required String lastName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyFirstName, firstName);
    await prefs.setString(_keyLastName, lastName);
  }

  // ── Lấy userId đang đăng nhập ───────────────────────────────────────────

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<String> getFirstName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFirstName) ?? '';
  }

  // ── Kiểm tra đã đăng nhập chưa ─────────────────────────────────────────

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_keyUserId);
    return userId != null && userId.isNotEmpty;
  }

  // ── Đăng xuất — xóa toàn bộ session ────────────────────────────────────

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}