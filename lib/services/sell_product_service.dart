import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/sell_product_model.dart';

class SellProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a new Listing in Firestore `products` collection
  Future<void> createListing(SellProductModel product) async {
    try {
      final docRef = product.id.isNotEmpty
          ? _firestore.collection('products').doc(product.id)
          : _firestore.collection('products').doc();

      final data = product.toMap();
      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error creating listing in Firestore: $e');
      rethrow;
    }
  }

  /// Stream Listings by Module Type ('sell_buy', 'rental', 'services')
  Stream<List<SellProductModel>> streamListingsByModule(String moduleType) {
    Query query = _firestore.collection('products');

    if (moduleType != 'all' && moduleType.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: moduleType);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SellProductModel.fromFirestore(doc))
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    }).handleError((error) {
      debugPrint('Firestore products stream notice: $error');
      return <SellProductModel>[];
    });
  }

  /// Stream Listings by Category & Module Type
  Stream<List<SellProductModel>> streamListingsByCategory(
      String moduleType, String categoryId) {
    Query query = _firestore.collection('products');

    if (moduleType != 'all' && moduleType.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: moduleType);
    }

    if (categoryId != 'all' && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SellProductModel.fromFirestore(doc))
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    }).handleError((error) {
      debugPrint('Firestore category products stream notice: $error');
      return <SellProductModel>[];
    });
  }

  /// Check if any active listings exist for a Category ID
  Future<bool> hasDependantListings(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('categoryId', isEqualTo: categoryId)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Product dependence check notice: $e');
      return false;
    }
  }
}
