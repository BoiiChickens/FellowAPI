import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Đảm bảo đường dẫn này đúng
import 'trip_detail_screen.dart';

class CreateNewTripScreen extends StatefulWidget {
  const CreateNewTripScreen({super.key});

  @override
  State<CreateNewTripScreen> createState() => _CreateNewTripScreenState();
}

class _CreateNewTripScreenState extends State<CreateNewTripScreen> {
  // Controller để lấy dữ liệu từ giao diện
  final _locationController = TextEditingController(text: 'Danang, Vietnam');
  final _dateController = TextEditingController();
  final _fromTimeController = TextEditingController();
  final _toTimeController = TextEditingController();
  final _feeController = TextEditingController();
  int numberOfTravelers = 1;
  bool _isLoading = false;

  static const Color primaryTeal = Color(0xFF00C4A0);

  // Hàm xử lý lưu dữ liệu lên MongoDB
  Future<void> _handleSaveTrip() async {
    setState(() => _isLoading = true);
    try {
      final tripData = {
        "location": _locationController.text,
        "date": _dateController.text,
        "fromTime": _fromTimeController.text,
        "toTime": _toTimeController.text,
        "fee": _feeController.text,
        "travelers": numberOfTravelers,
      };

      // Gọi API gửi lên Node.js
      await ApiService.createTrip(tripData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Chuyến đi đã được lưu!')),
        );
        Navigator.push(context, MaterialPageRoute(builder: (_) => const TripDetailPage()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Trip', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField("Location", _locationController),
            const SizedBox(height: 15),
            _buildTextField("Date", _dateController),
            const SizedBox(height: 15),
            _buildTravelersCounter(),
            const SizedBox(height: 30),

            // Nút DONE với trạng thái Loading
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSaveTrip,
                style: ElevatedButton.styleFrom(backgroundColor: primaryTeal),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('DONE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _buildTravelersCounter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Number of travelers", style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            IconButton(icon: const Icon(Icons.remove), onPressed: () => setState(() => numberOfTravelers > 1 ? numberOfTravelers-- : null)),
            Text('$numberOfTravelers'),
            IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => numberOfTravelers++)),
          ],
        )
      ],
    );
  }
}