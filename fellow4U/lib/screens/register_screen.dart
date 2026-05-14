import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../main.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    // Validate
    if (firstName.isEmpty || lastName.isEmpty ||
        email.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showSnack('Vui lòng điền đầy đủ thông tin', isError: true);
      return;
    }
    if (!RegExp(r'^[\w.-]+@[\w.-]+\.\w+$').hasMatch(email)) {
      _showSnack('Email không hợp lệ', isError: true);
      return;
    }
    if (password.length < 6) {
      _showSnack('Mật khẩu phải có ít nhất 6 ký tự', isError: true);
      return;
    }
    if (password != confirm) {
      _showSnack('Mật khẩu xác nhận không khớp', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null || result.containsKey('error')) {
      _showSnack(result?['error'] ?? 'Đăng ký thất bại', isError: true);
      return;
    }

    // Lưu session và vào thẳng app
    await AuthService.saveSession(
      userId: result['user']['_id'],
      token: result['token'],
      firstName: result['user']['firstName'],
      lastName: result['user']['lastName'],
    );

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
    );
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : const Color(0xFF00BFA5),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Tạo tài khoản',
            style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tên
            Row(
              children: [
                Expanded(
                  child: _buildField('Họ', _firstNameController,
                      hint: 'Nguyễn'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildField('Tên', _lastNameController,
                      hint: 'Văn A'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Email
            _buildField('Email', _emailController,
                hint: 'example@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 20),

            // Password
            _buildField('Mật khẩu', _passwordController,
                hint: 'Ít nhất 6 ký tự',
                icon: Icons.lock_outline,
                obscure: true,
                obscureToggle: _obscurePassword,
                onToggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword)),
            const SizedBox(height: 20),

            // Confirm password
            _buildField(
                'Xác nhận mật khẩu', _confirmPasswordController,
                hint: 'Nhập lại mật khẩu',
                icon: Icons.lock_outline,
                obscure: true,
                obscureToggle: _obscureConfirm,
                onToggleObscure: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm)),
            const SizedBox(height: 36),

            // Nút đăng ký
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _onRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isLoading
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
                    : const Text('ĐĂNG KÝ',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
              ),
            ),

            const SizedBox(height: 20),

            // Link đăng nhập
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Đã có tài khoản? ',
                    style: TextStyle(color: Colors.grey[600])),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text('Đăng nhập',
                      style: TextStyle(
                          color: Color(0xFF00BFA5),
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
      String label,
      TextEditingController controller, {
        String hint = '',
        IconData? icon,
        TextInputType keyboardType = TextInputType.text,
        bool obscure = false,
        bool obscureToggle = false,
        VoidCallback? onToggleObscure,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure ? obscureToggle : false,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: icon != null
                ? Icon(icon, color: const Color(0xFF00BFA5), size: 20)
                : null,
            suffixIcon: obscure
                ? IconButton(
              icon: Icon(
                obscureToggle
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.grey,
                size: 20,
              ),
              onPressed: onToggleObscure,
            )
                : null,
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFF00BFA5), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}