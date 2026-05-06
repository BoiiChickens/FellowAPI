import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'change_password_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstNameController = TextEditingController(text: 'Quang');
  final _lastNameController = TextEditingController(text: 'Thắng');

  // ID này phải khớp với ID bạn đã tạo thủ công trong MongoDB Compass/Atlas
  final String userId = "660000000000000000000001";
  bool _isSaving = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // Hàm xử lý lưu thông tin
  void _handleSave() async {
    setState(() => _isSaving = true);

    // GỌI ĐÚNG CÁCH: ApiService.updateProfile (không có dấu ngoặc đơn () sau ApiService)
    final success = await ApiService.updateProfile(
      userId,
      _firstNameController.text,
      _lastNameController.text,
    );

    setState(() => _isSaving = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Cập nhật thông tin thành công!')),
        );
        Navigator.pop(context); // Quay lại màn hình trước
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Lỗi: Không thể kết nối với server.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Profile',
            style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500)),
        centerTitle: true,
        actions: [
          _isSaving
              ? const Center(child: Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))))
              : TextButton(
            onPressed: _handleSave,
            child: const Text('SAVE',
                style: TextStyle(color: Color(0xFF00BFA5), fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildTextField('First Name', _firstNameController),
            const SizedBox(height: 24),
            _buildTextField('Last Name', _lastNameController),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text('Change Password',
                    style: TextStyle(color: Color(0xFF00BFA5), fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w500)),
        TextField(
          controller: controller,
          decoration: const InputDecoration(
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00BFA5))),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
          ),
        ),
      ],
    );
  }
}