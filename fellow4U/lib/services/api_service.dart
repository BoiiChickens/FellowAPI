import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'auth_service.dart';

class AppConstants {
  static const Color primaryColor = Color(0xFF00BFA5);

  static String get baseUrl {
    if (kIsWeb) return "http://localhost:3000/api";
    return "http://10.0.2.2:3000/api";
  }
}

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Content-Type': 'application/json'},
  ));

  // ✅ Tự động gắn Authorization header từ token đã lưu
  static Future<Options> _authOptions() async {
    final token = await AuthService.getToken();
    return Options(headers: {
      if (token != null) 'Authorization': 'Bearer $token',
    });
  }

  // ─── AUTH ─────────────────────────────────────────────────────────────────

  /// Đăng ký — trả về Map user+token hoặc null nếu lỗi
  static Future<Map<String, dynamic>?> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/auth/register', data: {
        "firstName": firstName.trim(),
        "lastName": lastName.trim(),
        "email": email.trim().toLowerCase(),
        "password": password,
      });
      if ((res.statusCode == 201 || res.statusCode == 200) &&
          res.data is Map<String, dynamic>) {
        return res.data;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('❌ register: ${e.response?.data}');
      // Trả về message lỗi từ server để hiện cho user
      if (e.response?.data is Map) {
        return {'error': e.response?.data['message'] ?? 'Đăng ký thất bại'};
      }
      return {'error': 'Không thể kết nối server'};
    }
  }

  /// Đăng nhập — trả về Map user+token hoặc null nếu lỗi
  static Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/auth/login', data: {
        "email": email.trim().toLowerCase(),
        "password": password,
      });
      if (res.statusCode == 200 && res.data is Map<String, dynamic>) {
        return res.data;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('❌ login: ${e.response?.data}');
      if (e.response?.data is Map) {
        return {'error': e.response?.data['message'] ?? 'Đăng nhập thất bại'};
      }
      return {'error': 'Không thể kết nối server'};
    }
  }

  // ─── USER ─────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getUser(String id) async {
    try {
      final res = await _dio.get('/user/$id', options: await _authOptions());
      if (res.data is Map<String, dynamic>) return res.data;
      return null;
    } catch (e) {
      debugPrint('❌ getUser: $e');
      return null;
    }
  }

  static Future<bool> updateProfile(
      String id, String fName, String lName) async {
    try {
      final res = await _dio.put('/user/update',
          data: {"userId": id, "firstName": fName, "lastName": lName},
          options: await _authOptions());
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ updateProfile: $e');
      return false;
    }
  }

  static Future<bool> changePassword(
      String id, String oldPass, String newPass) async {
    try {
      final res = await _dio.put('/user/change-password',
          data: {
            "userId": id,
            "currentPassword": oldPass,
            "newPassword": newPass
          },
          options: await _authOptions());
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ changePassword: $e');
      return false;
    }
  }

  static Future<bool> updateAvatar(String userId, String avatarUrl) async {
    try {
      final res = await _dio.put('/user/update-avatar',
          data: {"userId": userId, "avatarUrl": avatarUrl},
          options: await _authOptions());
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ updateAvatar: $e');
      return false;
    }
  }

  // ─── TRIPS ────────────────────────────────────────────────────────────────

  static Future<bool> createTrip(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/trips',
          data: data, options: await _authOptions());
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ createTrip: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getTrips() async {
    try {
      final res =
      await _dio.get('/trips', options: await _authOptions());
      if (res.data is List) return res.data as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('❌ getTrips: $e');
      return [];
    }
  }

  // ─── PHOTOS ───────────────────────────────────────────────────────────────

  static Future<List<dynamic>> getPhotos() async {
    try {
      final res =
      await _dio.get('/photos', options: await _authOptions());
      if (res.data is List) return res.data as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('❌ getPhotos: $e');
      return [];
    }
  }

  static Future<bool> deletePhoto(String photoId) async {
    try {
      final res = await _dio.delete('/photos/$photoId',
          options: await _authOptions());
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) {
      debugPrint('❌ deletePhoto: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> uploadPhoto(
      dynamic imageFile, String userId) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final filename = imageFile.name as String? ?? 'photo.jpg';
      final token = await AuthService.getToken();

      final formData = FormData.fromMap({
        "userId": userId,
        "image": MultipartFile.fromBytes(bytes, filename: filename),
      });

      final uploadDio = Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ));

      final res = await uploadDio.post('/photos/upload', data: formData);
      if ((res.statusCode == 201 || res.statusCode == 200) &&
          res.data is Map<String, dynamic>) {
        return res.data;
      }
      return null;
    } catch (e) {
      debugPrint('❌ uploadPhoto: $e');
      return null;
    }
  }
}