import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;

class AppConstants {
  static const String defaultUserId = "660000000000000000000001";
  static const Color primaryColor = Color(0xFF00BFA5);

  // Web (Chrome) → localhost:3000 | Android Emulator → 10.0.2.2:3000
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

  // ─── USER ─────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> getUser(String id) async {
    try {
      final res = await _dio.get('/user/$id');
      if (res.data is Map<String, dynamic>) return res.data;
      return null;
    } catch (e) {
      debugPrint('❌ getUser: $e');
      return null;
    }
  }

  static Future<bool> updateProfile(String id, String fName, String lName) async {
    try {
      final res = await _dio.put('/user/update',
          data: {"userId": id, "firstName": fName, "lastName": lName});
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ updateProfile: $e');
      return false;
    }
  }

  static Future<bool> changePassword(String id, String oldPass, String newPass) async {
    try {
      final res = await _dio.put('/user/change-password',
          data: {"userId": id, "currentPassword": oldPass, "newPassword": newPass});
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ changePassword: $e');
      return false;
    }
  }

  /// Cập nhật avatarUrl của user trong MongoDB
  static Future<bool> updateAvatar(String userId, String avatarUrl) async {
    try {
      final res = await _dio.put('/user/update-avatar',
          data: {"userId": userId, "avatarUrl": avatarUrl});
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ updateAvatar: $e');
      return false;
    }
  }

  // ─── TRIPS ────────────────────────────────────────────────────────────────

  static Future<bool> createTrip(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/trips', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      debugPrint('❌ createTrip: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getTrips() async {
    try {
      final res = await _dio.get('/trips');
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
      final res = await _dio.get('/photos');
      if (res.data is List) return res.data as List<dynamic>;
      return [];
    } catch (e) {
      debugPrint('❌ getPhotos: $e');
      return [];
    }
  }

  static Future<bool> deletePhoto(String photoId) async {
    try {
      final res = await _dio.delete('/photos/$photoId');
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (e) {
      debugPrint('❌ deletePhoto: $e');
      return false;
    }
  }

  /// Upload ảnh — hoạt động trên cả Web lẫn Mobile
  /// [imageFile] là XFile từ image_picker
  /// Trả về Map chứa photo document từ MongoDB, hoặc null nếu lỗi
  static Future<Map<String, dynamic>?> uploadPhoto(
      dynamic imageFile, String userId) async {
    try {
      // Đọc bytes — cách duy nhất hoạt động đúng trên Flutter Web
      final bytes = await imageFile.readAsBytes();
      final filename = imageFile.name as String? ?? 'photo.jpg';

      final formData = FormData.fromMap({
        "userId": userId,
        "image": MultipartFile.fromBytes(bytes, filename: filename),
      });

      // Tạo Dio instance riêng không có Content-Type JSON header
      // vì multipart/form-data cần boundary tự động từ Dio
      final uploadDio = Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ));

      final res = await uploadDio.post('/photos/upload', data: formData);

      if ((res.statusCode == 201 || res.statusCode == 200) &&
          res.data is Map<String, dynamic>) {
        return res.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('❌ uploadPhoto: $e');
      return null;
    }
  }
}