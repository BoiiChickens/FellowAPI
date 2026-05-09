import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'payment_checkout_screen.dart';

class NextTripPage extends StatefulWidget {
  const NextTripPage({super.key});
  @override
  State<NextTripPage> createState() => _NextTripPageState();
}

class _NextTripPageState extends State<NextTripPage> {
  Map<String, dynamic>? _lastTrip;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrip();
  }

  Future<void> _loadTrip() async {
    try {
      final trips = await ApiService.getTrips();
      if (mounted) {
        setState(() {
          if (trips.isNotEmpty) _lastTrip = trips.last;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF00BFA5))));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _lastTrip == null
                  ? const Center(child: Text("No upcoming trips found."))
                  : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildImageSection(),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _row('Date', _lastTrip?['date'] ?? 'N/A'),
                          _row('Time', '${_lastTrip?['fromTime'] ?? '00:00'} - ${_lastTrip?['toTime'] ?? '00:00'}'),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentScreen())),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00BFA5),
                              minimumSize: const Size(double.infinity, 55),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('CHECKOUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          const Text('Next Trip', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity, height: 220,
      decoration: const BoxDecoration(
          image: DecorationImage(
              image: NetworkImage('https://images.pexels.com/photos/1127119/pexels-photo-1127119.jpeg'),
              fit: BoxFit.cover
          )
      ),
      child: Container(
        color: Colors.black26,
        child: Center(
          child: Text(_lastTrip?['location'] ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}