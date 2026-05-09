import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

/// AddPhotosScreen — màn hình thêm ảnh đơn lẻ
/// Được gọi từ bên ngoài MyPhotosScreen nếu cần
/// Trên Flutter Web: dùng HTML file input qua image_picker
class AddPhotosScreen extends StatefulWidget {
  const AddPhotosScreen({super.key});

  @override
  State<AddPhotosScreen> createState() => _AddPhotosScreenState();
}

class _AddPhotosScreenState extends State<AddPhotosScreen> {
  final _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickAndUpload() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    setState(() => _isUploading = true);

    final result = await ApiService.uploadPhoto(
        file, AppConstants.defaultUserId);

    if (!mounted) return;
    setState(() => _isUploading = false);

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Upload thành công!'),
          backgroundColor: Color(0xFF00BFA5),
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Trả true để màn hình gọi biết cần reload
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Upload thất bại, thử lại'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Thêm ảnh',
            style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Center(
        child: _isUploading
        // Trạng thái đang upload
            ? const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF00BFA5)),
            SizedBox(height: 20),
            Text('Đang upload ảnh...',
                style: TextStyle(
                    color: Color(0xFF00BFA5),
                    fontSize: 15,
                    fontWeight: FontWeight.w500)),
          ],
        )
        // Nút chọn ảnh
            : GestureDetector(
          onTap: _pickAndUpload,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              border: Border.all(
                  color: const Color(0xFF00BFA5), width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo,
                    size: 56, color: Color(0xFF00BFA5)),
                SizedBox(height: 12),
                Text('Bấm để chọn ảnh',
                    style: TextStyle(
                        color: Color(0xFF00BFA5),
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                SizedBox(height: 4),
                Text('từ thư viện máy tính',
                    style:
                    TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}