import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'my_photos_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Map<String, dynamic>? userData;
  bool _isLoading = true;
  String? _userId; // ✅ Lấy từ AuthService thay vì hardcode

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    // ✅ Lấy userId từ session đã lưu lúc đăng nhập
    final userId = await AuthService.getUserId();
    if (userId == null || !mounted) {
      setState(() => _isLoading = false);
      return;
    }

    final data = await ApiService.getUser(userId);
    if (mounted) {
      setState(() {
        _userId = userId;
        userData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFF00BFA5)))
          : ListView(
        children: [
          // ── Profile card ──────────────────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF00BFA5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: ClipOval(
                    child: Image.network(
                      userData?['avatarUrl'] ?? '',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fullName(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18),
                      ),
                      const Text('View Profile',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  tooltip: 'Chỉnh sửa profile',
                  onPressed: () async {
                    if (_userId == null) return;
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditProfileScreen(userId: _userId!),
                      ),
                    );
                    _loadData();
                  },
                ),
              ],
            ),
          ),

          // ── Menu items ────────────────────────────────────────
          _menuTile(
            icon: Icons.photo_library_outlined,
            label: 'My Photos',
            subtitle: 'Xem, quản lý ảnh và đặt ảnh đại diện',
            onTap: () async {
              if (_userId == null) return;
              final avatarChanged = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MyPhotosScreen(userId: _userId!),
                ),
              );
              if (avatarChanged == true) _loadData();
            },
          ),

          _menuTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            onTap: () {},
          ),

          _menuTile(
            icon: Icons.language_outlined,
            label: 'Languages',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  String _fullName() {
    final first = userData?['firstName'] ?? '';
    final last = userData?['lastName'] ?? '';
    final full = '$first $last'.trim();
    return full.isEmpty ? 'Người dùng' : full;
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF00BFA5)),
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle,
          style: TextStyle(color: Colors.grey[500], fontSize: 12))
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}