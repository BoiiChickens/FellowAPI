import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _retypePasswordController = TextEditingController();
  bool _isLoading = false;

  final String userId = AppConstants.defaultUserId; // ✅ Dùng constant chung

  Future<void> _onSave() async {
    final current = _currentPasswordController.text;
    final newPass = _newPasswordController.text;
    final retype = _retypePasswordController.text;

    // 1. Kiểm tra rỗng
    if (current.isEmpty || newPass.isEmpty || retype.isEmpty) {
      _showMsg('Vui lòng nhập đầy đủ các trường mật khẩu', Colors.orange);
      return;
    }

    // ✅ FIX: Validate độ dài tối thiểu
    if (newPass.length < 6) {
      _showMsg('Mật khẩu mới phải có ít nhất 6 ký tự', Colors.orange);
      return;
    }

    // 2. Kiểm tra khớp
    if (newPass != retype) {
      _showMsg('Mật khẩu nhập lại không khớp', Colors.red);
      return;
    }

    // ✅ FIX: Không cho đổi sang mật khẩu giống cũ
    if (current == newPass) {
      _showMsg('Mật khẩu mới phải khác mật khẩu cũ', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    final success =
    await ApiService.changePassword(userId, current, newPass);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      _showMsg('✅ Đổi mật khẩu thành công!', const Color(0xFF00BFA5));
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } else {
      _showMsg('❌ Mật khẩu cũ sai hoặc lỗi máy chủ', Colors.red);
    }
  }

  void _showMsg(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _retypePasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Change Password',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          _isLoading
              ? const Center(
            child: Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Color(0xFF00BFA5)),
              ),
            ),
          )
              : TextButton(
            onPressed: _onSave,
            child: const Text('SAVE',
                style: TextStyle(
                    color: Color(0xFF00BFA5),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildField('Current Password', _currentPasswordController),
            const SizedBox(height: 20),
            _buildField('New Password', _newPasswordController),
            const SizedBox(height: 20),
            _buildField('Retype New Password', _retypePasswordController),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black54)),
        TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF00BFA5))),
          ),
        ),
      ],
    );
  }
}