import 'package:flutter/material.dart';

class PaymentPreviewScreen extends StatefulWidget {
  final Map<String, dynamic> tripData;
  const PaymentPreviewScreen({super.key, required this.tripData});

  @override
  State<PaymentPreviewScreen> createState() => _PaymentPreviewScreenState();
}

class _PaymentPreviewScreenState extends State<PaymentPreviewScreen> {
  bool _isPaying = false;

  Future<void> _onConfirmPay() async {
    setState(() => _isPaying = true);

    // Giả lập delay xử lý thanh toán (sau này thay bằng API thật)
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _isPaying = false);

    // Hiện thông báo thành công
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Thanh toán thành công!',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: Color(0xFF00BFA5),
        duration: Duration(seconds: 2),
      ),
    );

    // ✅ Sau 1.5s mới navigate để user thấy snackbar
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    // ✅ Quay về tab Create Trip (index 0) và xóa toàn bộ stack
    // popUntil(isFirst) về MainScreen, sau đó MainScreen tự hiển thị tab 0
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        // Ẩn nút back để user không back sau khi đang thanh toán
        automaticallyImplyLeading: !_isPaying,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header icon ───────────────────────────────────────────
            Center(
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(35),
                ),
                child: const Icon(Icons.flight_takeoff,
                    color: Color(0xFF00BFA5), size: 36),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text("Trip Summary",
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 25),

            // ── Thông tin chuyến đi ───────────────────────────────────
            _buildRow("Destination",
                widget.tripData['location'] ?? 'N/A',
                icon: Icons.location_on_outlined),
            _buildRow("Date",
                widget.tripData['date'] ?? 'N/A',
                icon: Icons.calendar_today_outlined),
            _buildRow(
              "Time",
              "${widget.tripData['fromTime'] ?? '00:00'} - ${widget.tripData['toTime'] ?? '00:00'}",
              icon: Icons.access_time,
            ),
            _buildRow(
              "Total Travelers",
              "${widget.tripData['travelers'] ?? 1} người",
              icon: Icons.people_outline,
            ),

            const Divider(height: 50),

            // ── Tổng tiền ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Amount",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  "\$${widget.tripData['fee'] ?? '0'}",
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00BFA5)),
                ),
              ],
            ),

            const Spacer(),

            // ── Nút thanh toán ────────────────────────────────────────
            ElevatedButton(
              onPressed: _isPaying ? null : _onConfirmPay,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                disabledBackgroundColor: Colors.grey[300],
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: _isPaying
                  ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text("Đang xử lý...",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ],
              )
                  : const Text("CONFIRM & PAY",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 12),

            // Nút hủy
            Center(
              child: TextButton(
                onPressed: _isPaying
                    ? null
                    : () => Navigator.pop(context),
                child: const Text("Hủy và quay lại",
                    style: TextStyle(color: Colors.grey)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: const Color(0xFF00BFA5)),
            const SizedBox(width: 8),
          ],
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 15)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}