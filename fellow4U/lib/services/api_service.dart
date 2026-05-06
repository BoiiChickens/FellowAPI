import 'package:dio/dio.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: "http://localhost:3000/api",
    connectTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  // Phải có chữ static ở đây
  static Future<bool> updateProfile(String id, String fName, String lName) async {
    try {
      final res = await _dio.put('/user/update', data: {
        "userId": id,
        "firstName": fName,
        "lastName": lName
      });
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Phải có chữ static ở đây
  static Future<bool> createTrip(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/trips', data: data);
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}