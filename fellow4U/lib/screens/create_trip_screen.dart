import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'trip_detail_screen.dart';

class CreateNewTripScreen extends StatefulWidget {
  const CreateNewTripScreen({super.key});
  @override
  State<CreateNewTripScreen> createState() => _CreateNewTripScreenState();
}

class _CreateNewTripScreenState extends State<CreateNewTripScreen> {
  final _locationController = TextEditingController();
  final _feeController = TextEditingController();
  int _travelers = 1; // Số lượng người, mặc định 1
  bool _isLoading = false;

  @override
  void dispose() {
    _locationController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  void _decreaseTravelers() {
    if (_travelers > 1) setState(() => _travelers--);
  }

  void _increaseTravelers() {
    if (_travelers < 20) setState(() => _travelers++); // Giới hạn tối đa 20
  }

  Future<void> _handleCreate() async {
    final location = _locationController.text.trim();
    final feeText = _feeController.text.trim();

    if (location.isEmpty || feeText.isEmpty) {
      _showSnack("Vui lòng nhập đầy đủ thông tin");
      return;
    }

    final fee = double.tryParse(feeText);
    if (fee == null || fee < 0) {
      _showSnack("Chi phí phải là số hợp lệ");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        "location": location,
        "fee": feeText,
        "date": "21/11",
        "travelers": _travelers, // ✅ Dùng số người đã chọn
        "fromTime": "08:00",
        "toTime": "17:00",
      };

      final success = await ApiService.createTrip(data);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TripDetailPage()),
        );
      } else {
        _showSnack("Lỗi: Không thể lưu chuyến đi");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnack("Đã xảy ra lỗi: $e");
      }
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Trip",
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Location ──────────────────────────────────────────────
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: "Location",
                hintText: "e.g. Danang, Vietnam",
                prefixIcon: Icon(Icons.location_on_outlined,
                    color: Color(0xFF00BFA5)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF00BFA5))),
              ),
            ),
            const SizedBox(height: 24),

            // ── Fee ───────────────────────────────────────────────────
            TextField(
              controller: _feeController,
              decoration: const InputDecoration(
                labelText: "Fee (\$)",
                prefixIcon:
                Icon(Icons.attach_money, color: Color(0xFF00BFA5)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF00BFA5))),
              ),
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 32),

            // ── Số lượng người ────────────────────────────────────────
            const Text(
              "Số lượng người",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.people_outline, color: Color(0xFF00BFA5)),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text("Travelers",
                        style: TextStyle(fontSize: 16, color: Colors.black87)),
                  ),
                  // Nút giảm
                  GestureDetector(
                    onTap: _decreaseTravelers,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _travelers > 1
                            ? const Color(0xFF00BFA5)
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.remove,
                        color: _travelers > 1 ? Colors.white : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                  // Số hiển thị
                  Container(
                    width: 48,
                    alignment: Alignment.center,
                    child: Text(
                      "$_travelers",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Nút tăng
                  GestureDetector(
                    onTap: _increaseTravelers,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _travelers < 20
                            ? const Color(0xFF00BFA5)
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.add,
                        color: _travelers < 20 ? Colors.white : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Gợi ý người dùng
            if (_travelers >= 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "💡 Nhóm ${_travelers} người — hãy đặt sớm để có giá tốt!",
                  style:
                  const TextStyle(color: Color(0xFF00BFA5), fontSize: 12),
                ),
              ),

            const SizedBox(height: 40),

            // ── Button DONE ───────────────────────────────────────────
            _isLoading
                ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF00BFA5)))
                : ElevatedButton(
              onPressed: _handleCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("DONE",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}