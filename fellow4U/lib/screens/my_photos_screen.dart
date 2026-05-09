import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

/// MyPhotosScreen — thư viện ảnh của user
/// - Hiển thị grid ảnh từ MongoDB Atlas
/// - Tap ảnh → menu: Xem phóng to / Thay ảnh / Xóa
/// - Ô [+] → chọn ảnh mới từ máy và upload lên server
/// - Toàn bộ hoạt động trên Flutter Web (Chrome)
class MyPhotosScreen extends StatefulWidget {
  const MyPhotosScreen({super.key});

  @override
  State<MyPhotosScreen> createState() => _MyPhotosScreenState();
}

class _MyPhotosScreenState extends State<MyPhotosScreen> {
  List<Map<String, dynamic>> _photos = [];
  bool _isLoading = true;
  bool _isUploading = false; // trạng thái đang upload (dùng cho overlay)

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  // ── Tải danh sách ảnh từ MongoDB Atlas ──────────────────────────────────

  Future<void> _loadPhotos() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final raw = await ApiService.getPhotos();
    if (mounted) {
      setState(() {
        _photos = raw
            .whereType<Map<String, dynamic>>()
            .toList();
        _isLoading = false;
      });
    }
  }

  // ── Chọn ảnh mới từ thư viện máy và upload ──────────────────────────────

  Future<void> _pickAndUpload({String? replaceId}) async {
    // Trên Web: image_picker dùng HTML file input, không cần ImageSource.gallery
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    setState(() => _isUploading = true);

    // Upload lên server → lưu vào MongoDB Atlas
    final newPhoto = await ApiService.uploadPhoto(
        file, AppConstants.defaultUserId);

    if (!mounted) return;

    if (newPhoto != null) {
      // Nếu là thay ảnh: xóa ảnh cũ khỏi DB và disk
      if (replaceId != null && replaceId.isNotEmpty) {
        await ApiService.deletePhoto(replaceId);
      }
      // Reload grid từ server
      await _loadPhotos();
      setState(() => _isUploading = false);
      _showSnack('✅ ${replaceId != null ? "Thay ảnh" : "Upload"} thành công!',
          success: true);
    } else {
      setState(() => _isUploading = false);
      _showSnack('❌ Upload thất bại, vui lòng thử lại', success: false);
    }
  }

  // ── Xóa ảnh ─────────────────────────────────────────────────────────────

  Future<void> _deletePhoto(Map<String, dynamic> photo) async {
    final id = photo['_id']?.toString() ?? '';
    if (id.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xóa ảnh',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Bạn có chắc muốn xóa ảnh này không?\nHành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isUploading = true);
    final ok = await ApiService.deletePhoto(id);
    if (!mounted) return;
    setState(() => _isUploading = false);

    if (ok) {
      await _loadPhotos();
      _showSnack('✅ Đã xóa ảnh', success: true);
    } else {
      _showSnack('❌ Xóa thất bại', success: false);
    }
  }

  // ── Bottom sheet khi tap vào ảnh ─────────────────────────────────────────

  void _showPhotoOptions(Map<String, dynamic> photo) {
    final url = photo['url'] as String? ?? '';
    final id = photo['_id']?.toString() ?? '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),

            // Preview ảnh trong bottom sheet
            if (url.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    url,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, prog) => prog == null
                        ? child
                        : const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF00BFA5)),
                      ),
                    ),
                    errorBuilder: (_, __, ___) => Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.broken_image,
                          color: Colors.grey, size: 48),
                    ),
                  ),
                ),
              ),

            const Divider(height: 1),

            // ✅ Đặt làm ảnh đại diện
            _sheetTile(
              icon: Icons.account_circle,
              label: 'Đặt làm ảnh đại diện',
              color: const Color(0xFF00BFA5),
              onTap: () {
                Navigator.pop(sheetCtx);
                _setAsAvatar(url);
              },
            ),

            // Xem phóng to toàn màn hình
            _sheetTile(
              icon: Icons.fullscreen,
              label: 'Xem phóng to',
              color: const Color(0xFF00BFA5),
              onTap: () {
                Navigator.pop(sheetCtx);
                _openFullScreen(url);
              },
            ),

            // Thay bằng ảnh khác
            _sheetTile(
              icon: Icons.swap_horiz,
              label: 'Thay bằng ảnh khác',
              color: const Color(0xFF00BFA5),
              onTap: () {
                Navigator.pop(sheetCtx);
                _pickAndUpload(replaceId: id);
              },
            ),

            // Thêm ảnh mới (không thay)
            _sheetTile(
              icon: Icons.add_photo_alternate_outlined,
              label: 'Thêm ảnh mới',
              color: const Color(0xFF00BFA5),
              onTap: () {
                Navigator.pop(sheetCtx);
                _pickAndUpload();
              },
            ),

            // Xóa ảnh này
            _sheetTile(
              icon: Icons.delete_outline,
              label: 'Xóa ảnh này',
              color: Colors.red,
              onTap: () {
                Navigator.pop(sheetCtx);
                _deletePhoto(photo);
              },
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ✅ Đặt ảnh đã upload làm avatar — cập nhật lên MongoDB Atlas
  Future<void> _setAsAvatar(String url) async {
    if (url.isEmpty) return;

    setState(() => _isUploading = true);
    final ok = await ApiService.updateAvatar(AppConstants.defaultUserId, url);
    if (!mounted) return;
    setState(() => _isUploading = false);

    if (ok) {
      _showSnack('✅ Đã đặt làm ảnh đại diện!', success: true);
      // Trả về true để SettingsScreen biết cần reload avatar
      Navigator.pop(context, true);
    } else {
      _showSnack('❌ Cập nhật thất bại, thử lại', success: false);
    }
  }

  // ── Xem ảnh phóng to toàn màn hình với pinch-to-zoom ───────────────────

  void _openFullScreen(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: const Text('Xem ảnh',
                style: TextStyle(color: Colors.white)),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5.0,
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, prog) => prog == null
                    ? child
                    : const CircularProgressIndicator(
                    color: Color(0xFF00BFA5)),
                errorBuilder: (_, __, ___) => const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, color: Colors.grey, size: 64),
                    SizedBox(height: 12),
                    Text('Không tải được ảnh',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _sheetTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label,
          style: TextStyle(fontWeight: FontWeight.w500, color: color)),
      onTap: onTap,
    );
  }

  void _showSnack(String msg, {required bool success}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? const Color(0xFF00BFA5) : Colors.red,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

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
        title: const Text('My Photos',
            style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadPhotos,
            tooltip: 'Tải lại',
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Nội dung chính ───────────────────────────────────────────
          _isLoading
              ? const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF00BFA5)))
              : Padding(
            padding: const EdgeInsets.all(12),
            child: _photos.isEmpty
            // Trạng thái rỗng
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined,
                      size: 80, color: Colors.grey[350]),
                  const SizedBox(height: 16),
                  Text('Chưa có ảnh nào',
                      style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 16)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _isUploading
                        ? null
                        : () => _pickAndUpload(),
                    icon: const Icon(Icons.add,
                        color: Colors.white),
                    label: const Text('Thêm ảnh đầu tiên',
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      const Color(0xFF00BFA5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            )
            // Grid ảnh
                : GridView.builder(
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _photos.length + 1,
              itemBuilder: (ctx, index) {
                // Ô [+] đầu tiên
                if (index == 0) {
                  return GestureDetector(
                    onTap: _isUploading
                        ? null
                        : () => _pickAndUpload(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: const Color(0xFF00BFA5),
                            width: 1.5),
                      ),
                      child: const Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate,
                              color: Color(0xFF00BFA5),
                              size: 32),
                          SizedBox(height: 6),
                          Text('Thêm ảnh',
                              style: TextStyle(
                                  color: Color(0xFF00BFA5),
                                  fontSize: 12,
                                  fontWeight:
                                  FontWeight.w500)),
                        ],
                      ),
                    ),
                  );
                }

                final photo = _photos[index - 1];
                final url = photo['url'] as String? ?? '';

                if (url.isEmpty) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.broken_image,
                        color: Colors.grey),
                  );
                }

                // Ô ảnh — tap để xem options
                return GestureDetector(
                  onTap: () => _showPhotoOptions(photo),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey),
                              ),
                        ),
                        // Gradient hint
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding:
                            const EdgeInsets.symmetric(
                                vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black
                                      .withOpacity(0.45),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: const Icon(
                                Icons.more_horiz,
                                color: Colors.white,
                                size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Upload overlay ────────────────────────────────────────────
          if (_isUploading)
            Container(
              color: Colors.black.withOpacity(0.45),
              child: const Center(
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16))),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 32, vertical: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                            color: Color(0xFF00BFA5)),
                        SizedBox(height: 16),
                        Text('Đang xử lý...',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
