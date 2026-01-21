import 'package:flutter/material.dart';

class MedicationsInfoScreen extends StatelessWidget {
  const MedicationsInfoScreen({super.key});

  Widget _ruleCard(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.teal, size: 30),
              const SizedBox(width: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          Text(desc,
              style:
                  TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF9),
      appBar: AppBar(
        title: const Text('Medication Guidelines'),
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
                Icon(Icons.medication,
                    color: Colors.white, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Use medicines safely & correctly',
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

          _ruleCard(
            Icons.check_circle,
            'Correct Dosage',
            'Always follow doctor prescribed dosage.',
          ),
          _ruleCard(
            Icons.schedule,
            'Right Time',
            'Take medicine at proper time daily.',
          ),
          _ruleCard(
            Icons.warning,
            'Avoid Overdose',
            'Never take extra medicine without advice.',
          ),
          _ruleCard(
            Icons.no_food,
            'Food Instruction',
            'Some medicines require food or empty stomach.',
          ),
        ],
      ),
    );
  }
}
