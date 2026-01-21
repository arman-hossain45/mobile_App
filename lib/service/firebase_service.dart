import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'medicines';

  // ================= CREATE (OLD - NAME + PRICE) =================
  Future<void> addMedicine(String name, String price) async {
    try {
      await _firestore.collection(_collection).add({
        'name': name,
        'price': price,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // ================= CREATE (OLD - NAME + PRICE + STOCK) =================
  Future<void> addMedicineWithStock(
    String name,
    String price,
    int stock,
  ) async {
    try {
      await _firestore.collection(_collection).add({
        'name': name,
        'price': price,
        'stock': stock,
        'inStock': stock > 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // ================= CREATE (NEW - FULL MEDICINE) =================
  Future<void> addFullMedicine({
    required String name,
    required String category,
    required double price,
    required double rating,
    required int reviews,
    required int stock,
  }) async {
    try {
      await _firestore.collection(_collection).add({
        'name': name,
        'category': category,
        'price': price,
        'rating': rating,
        'reviews': reviews,
        'stock': stock,
        'inStock': stock > 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // ================= READ =================
  Stream<QuerySnapshot> getMedicines() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ================= UPDATE (OLD) =================
  Future<void> updateMedicine(
    String docId,
    String name,
    String price,
  ) async {
    try {
      await _firestore.collection(_collection).doc(docId).update({
        'name': name,
        'price': price,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ================= UPDATE (WITH STOCK) =================
  Future<void> updateMedicineWithStock(
    String docId,
    String name,
    String price,
    int stock,
  ) async {
    try {
      await _firestore.collection(_collection).doc(docId).update({
        'name': name,
        'price': price,
        'stock': stock,
        'inStock': stock > 0,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ================= DELETE =================
  Future<void> deleteMedicine(String docId) async {
    try {
      await _firestore.collection(_collection).doc(docId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
