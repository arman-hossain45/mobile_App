import 'package:flutter/material.dart';

class PersonalCareScreen extends StatelessWidget {
  const PersonalCareScreen({super.key});

  Widget _careCard(
      IconData icon, String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.teal, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(desc,
                    style: TextStyle(
                        color: Colors.grey.shade700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF9),
      appBar: AppBar(
        title: const Text('Personal Care'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1AB89D), Color(0xFF0E9481)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: const [
                Icon(Icons.spa,
                    color: Colors.white, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Care yourself for a better life',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _careCard(
            Icons.face,
            'Skin Care',
            'Wash face twice daily and use moisturizer.',
          ),
          _careCard(
            Icons.clean_hands,
            'Hand Hygiene',
            'Wash hands frequently to prevent infection.',
          ),
          _careCard(
            Icons.brush,
            'Oral Care',
            'Brush teeth twice daily for dental health.',
          ),
          _careCard(
            Icons.water_drop,
            'Hydration',
            'Drink enough water to stay hydrated.',
          ),
        ],
      ),
    );
  }
}
