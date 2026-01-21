import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../service/firebase_service.dart';
import '../service/auth_service.dart';

class PharmacistDashboardScreen extends StatefulWidget {
  const PharmacistDashboardScreen({super.key});

  @override
  State<PharmacistDashboardScreen> createState() =>
      _PharmacistDashboardScreenState();
}

class _PharmacistDashboardScreenState
    extends State<PharmacistDashboardScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkPharmacistRole();
  }

  Future<void> _checkPharmacistRole() async {
    String? role = await _authService.getCurrentUserRole();
    if (!mounted) return;

    if (role != 'pharmacist') {
      await _authService.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  void _logout() async {
    await _authService.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  // ================= ADD FULL MEDICINE =================
  void _showAddFullMedicineDialog() {
    final name = TextEditingController();
    final category = TextEditingController();
    final price = TextEditingController();
    final rating = TextEditingController();
    final reviews = TextEditingController();
    final stock = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('নতুন ঔষধ যোগ করুন'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'ঔষধের নাম')),
              TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
              TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price')),
              TextField(controller: rating, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rating')),
              TextField(controller: reviews, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Reviews')),
              TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              await _firebaseService.addFullMedicine(
                name: name.text.trim(),
                category: category.text.trim(),
                price: double.tryParse(price.text) ?? 0,
                rating: double.tryParse(rating.text) ?? 0,
                reviews: int.tryParse(reviews.text) ?? 0,
                stock: int.tryParse(stock.text) ?? 0,
              );
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacist Panel'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          GestureDetector(
            onTap: _showAddFullMedicineDialog,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[600],
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Add New Medicine',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firebaseService.getMedicines(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medicines = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
                    final data =
                        medicines[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading: const Icon(Icons.medication, color: Colors.teal),
                        title: Text(data['name'] ?? ''),
                        subtitle: Text(
                          '৳${data['price']} | Stock: ${data['stock']}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _firebaseService.deleteMedicine(medicines[index].id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
