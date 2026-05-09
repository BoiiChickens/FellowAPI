import 'package:flutter/material.dart';
import 'payment_preview_screen.dart';
import '../services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Map<String, dynamic>? _currentTrip;
  bool _isLoading = true;
  final _nameController = TextEditingController(text: "QUANG THANG");
  // ✅ FIX: Thêm controller cho Card Number — trước đây data bị mất hoàn toàn
  final _cardNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTripInfo();
  }

  @override
  void dispose() {
    // ✅ FIX: Dispose tất cả controller tránh memory leak
    _nameController.dispose();
    _cardNumberController.dispose();
    super.dispose();
  }

  Future<void> _loadTripInfo() async {
    final trips = await ApiService.getTrips();
    if (mounted) {
      setState(() {
        if (trips.isNotEmpty) _currentTrip = trips.last;
        _isLoading = false;
      });
    }
  }

  void _onNext() {
    // ✅ FIX: Validate trước khi chuyển màn hình
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng nhập tên chủ thẻ")),
      );
      return;
    }
    if (_cardNumberController.text.trim().length < 16) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Số thẻ không hợp lệ")),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPreviewScreen(tripData: _currentTrip!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: Color(0xFF00BFA5))));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Credit Card Info",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Card Holder Name",
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF00BFA5))),
              ),
            ),
            const SizedBox(height: 15),
            // ✅ FIX: Gắn controller vào Card Number field
            TextField(
              controller: _cardNumberController,
              decoration: const InputDecoration(
                labelText: "Card Number",
                hintText: "16 chữ số",
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF00BFA5))),
              ),
              keyboardType: TextInputType.number,
              maxLength: 16,
            ),
            const Spacer(),
            ElevatedButton(
              // ✅ FIX: Disable khi không có trip data
              onPressed: _currentTrip == null ? null : _onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("NEXT STEP",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}