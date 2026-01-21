import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../service/firebase_service.dart';
import '../service/auth_service.dart';

import 'cart_screen.dart';
import 'telemedicine_screen.dart';
import 'medicine_reminder_screen.dart';

// info screens
import 'healthcare_screen.dart';
import 'medications_info_screen.dart';
import 'personal_care_screen.dart';

// UI widgets
import 'home_ui_widgets.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _checkCustomerRole();
  }

  Future<void> _checkCustomerRole() async {
    String? role = await _authService.getCurrentUserRole();
    if (!mounted) return;

    if (role != 'customer') {
      await _authService.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  // ================= ADD TO CART =================
  Future<void> _addToCart(String name, String id, double price) async {
    if (currentUser == null) return;

    final cartRef =
        FirebaseFirestore.instance.collection('carts').doc(currentUser!.uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(cartRef);

      if (!snapshot.exists) {
        transaction.set(cartRef, {
          'items': [
            {
              'medicineId': id,
              'name': name,
              'price': price,
              'quantity': 1,
            }
          ],
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        List items = snapshot['items'];
        bool found = false;

        for (var item in items) {
          if (item['medicineId'] == id) {
            item['quantity']++;
            found = true;
            break;
          }
        }

        if (!found) {
          items.add({
            'medicineId': id,
            'name': name,
            'price': price,
            'quantity': 1,
          });
        }

        transaction.update(cartRef, {
          'items': items,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name added to cart')),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Home'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        child: const Icon(Icons.shopping_cart),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          );
        },
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HealthcareBanner(),
              const SizedBox(height: 20),

              // QUICK ACTIONS
              Row(
                children: [
                  QuickActionCard(
                    icon: Icons.alarm,
                    title: 'Medicine\nReminder',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MedicineReminderScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  QuickActionCard(
                    icon: Icons.calendar_month,
                    title: 'Book\nAppointment',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TelemedicineScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  QuickActionCard(
                    icon: Icons.call,
                    title: 'Emergency\nCall',
                    color: Colors.red,
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                'Browse Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CategoryChip(
                    icon: Icons.favorite,
                    title: 'Health Care',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HealthCareScreen(),
                        ),
                      );
                    },
                  ),
                  CategoryChip(
                    icon: Icons.medication,
                    title: 'Medications',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MedicationsInfoScreen(),
                        ),
                      );
                    },
                  ),
                  CategoryChip(
                    icon: Icons.spa,
                    title: 'Personal Care',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PersonalCareScreen(),
                        ),
                      );
                    },
                  ),
                  CategoryChip(
                    icon: Icons.devices,
                    title: 'Devices',
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TelemedicineBanner(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TelemedicineScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Popular Medicines',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: _firebaseService.getMedicines(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final medicines = snapshot.data!.docs;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: medicines.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.95,
                    ),
                    itemBuilder: (context, index) {
                      final doc = medicines[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final name = data['name'] ?? '';
                      final price =
                          double.tryParse(data['price'].toString()) ?? 0;
                      final stock = data['stock'] ?? 0;
                      final rating = data['rating'] ?? 4.5;
                      final reviews = data['reviews'] ?? 0;
                      final category = data['category'] ?? 'General';

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: stock > 0
                                        ? Colors.green[50]
                                        : Colors.red[50],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    stock > 0 ? 'In Stock' : 'Out',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: stock > 0
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(category,
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 13)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    size: 14, color: Colors.orange),
                                const SizedBox(width: 4),
                                Text('$rating | $reviews+'),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              '৳$price',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: stock > 0
                                    ? () =>
                                        _addToCart(name, doc.id, price)
                                    : null,
                                child: const Text('Add to Cart'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
