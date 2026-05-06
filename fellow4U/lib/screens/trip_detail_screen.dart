import 'package:flutter/material.dart';
import 'next_trip_screen.dart';

class TripDetailPage extends StatelessWidget {
  const TripDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              Expanded(child: SingleChildScrollView(child: _buildCard(context))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.close),
        ),
        const Spacer(),
        const Text('Trip Detail',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Spacer(),
        const SizedBox(width: 24),
      ],
    );
  }

  Widget _buildCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSection(),
          _buildDetailSection(context),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Image.network(
            'https://th.bing.com/th/id/R.5b42240afe8f03f8a1baddd46444dc5e?rik=l7mqebDY0ZD8EQ&pid=ImgRaw&r=0',
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const Positioned(
          bottom: 16,
          left: 16,
          child: Row(
            children: [
              Icon(Icons.location_on, color: Colors.white, size: 18),
              SizedBox(width: 4),
              Text('Danang, Vietnam',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 10,
          child: CircleAvatar(
            radius: 38,
            backgroundColor: Colors.teal,
            child: const CircleAvatar(
              radius: 34,
              backgroundImage: NetworkImage(
                'https://tse4.mm.bing.net/th/id/OIP.OnzlYU8LwcfzXSrzV3ne0QHaE8?rs=1&pid=ImgDetMain&o=7&rm=3',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Date', 'Feb 2, 2020'),
          _buildInfoRow('Time', '8:00AM - 10:00AM'),
          _buildInfoRow('Guide', 'Emmy', highlight: true),
          _buildInfoRow('Number of Travelers', '2'),
          const SizedBox(height: 12),
          const Text('Attractions', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildAttractionChip('Ho Guom'),
              _buildAttractionChip('Ho Hoan Kiem'),
              _buildAttractionChip('Pho 12 Pho Kim Ma'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Fee', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('\$20.00',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const NextTripPage()));
            },
            icon: const Icon(Icons.check, color: Colors.black87, size: 18),
            label: const Text('Mark Finished', style: TextStyle(color: Colors.black87)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              side: const BorderSide(color: Colors.black26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttractionChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.teal.shade200),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: Colors.teal, size: 14),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(value,
              style: TextStyle(
                color: highlight ? Colors.teal : Colors.black87,
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
