import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String iconName;
  final String colorHex;
  final int order;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
    required this.order,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? data['title'] ?? 'Category',
      iconName: data['icon'] ?? 'tv',
      colorHex: data['color'] ?? '#3B82F6',
      order: data['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'icon': iconName,
      'color': colorHex,
      'order': order,
    };
  }

  /// Maps string icon names to Flutter IconData
  IconData get iconData {
    switch (iconName.toLowerCase()) {
      case 'all':
      case 'grid_view':
        return Icons.grid_view_rounded;
      case 'tv':
      case 'tv_rounded':
      case 'electronics':
        return Icons.tv_rounded;
      case 'car':
      case 'directions_car':
      case 'vehicles':
        return Icons.directions_car_filled_rounded;
      case 'work':
      case 'work_rounded':
      case 'jobs':
      case 'briefcase':
        return Icons.work_rounded;
      case 'groups':
      case 'services':
      case 'people':
        return Icons.groups_rounded;
      case 'shopping':
      case 'bag':
        return Icons.shopping_bag_rounded;
      case 'tools':
      case 'handyman':
        return Icons.handyman_rounded;
      case 'home':
        return Icons.home_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  /// Maps hex color string to Flutter Color
  Color get badgeColor {
    try {
      final hex = colorHex.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      } else if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {}
    return const Color(0xFF3B82F6);
  }
}

class SubcategoryModel {
  final String id;
  final String categoryId;
  final String name;
  final String iconName;
  final int order;

  SubcategoryModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.iconName,
    required this.order,
  });

  factory SubcategoryModel.fromFirestore(DocumentSnapshot doc, String categoryId) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SubcategoryModel(
      id: doc.id,
      categoryId: categoryId,
      name: data['name'] ?? 'Subcategory',
      iconName: data['icon'] ?? 'grid_view',
      order: data['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'icon': iconName,
      'order': order,
    };
  }

  IconData get iconData {
    switch (iconName.toLowerCase()) {
      case 'laptop':
      case 'laptops':
        return Icons.laptop_mac_rounded;
      case 'phone':
      case 'smartphones':
        return Icons.smartphone_rounded;
      case 'audio':
      case 'headphones':
        return Icons.headphones_rounded;
      case 'car':
        return Icons.directions_car_rounded;
      case 'bike':
        return Icons.two_wheeler_rounded;
      case 'code':
      case 'software':
        return Icons.code_rounded;
      case 'plumbing':
      case 'tools':
        return Icons.build_rounded;
      default:
        return Icons.subdirectory_arrow_right_rounded;
    }
  }
}

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream of Categories from Firestore (includes "All" as first item)
  Stream<List<CategoryModel>> streamCategories() {
    return _firestore
        .collection('categories')
        .snapshots()
        .map((snapshot) {
          final List<CategoryModel> list = [];
          
          // Add "All" Category
          list.add(CategoryModel(
            id: 'all',
            name: 'All',
            iconName: 'all',
            colorHex: '#2563EB',
            order: 0,
          ));

          if (snapshot.docs.isNotEmpty) {
            final fetched = snapshot.docs
                .map((doc) => CategoryModel.fromFirestore(doc))
                .toList();
            fetched.sort((a, b) => a.order.compareTo(b.order));
            list.addAll(fetched);
          } else {
            list.addAll(defaultCategories);
          }

          return list;
        })
        .handleError((error) {
          debugPrint('Firestore category stream notice: $error');
          return [
            CategoryModel(id: 'all', name: 'All', iconName: 'all', colorHex: '#2563EB', order: 0),
            ...defaultCategories,
          ];
        });
  }

  /// Stream of Subcategories for a given Category ("all" streams across all categories)
  Stream<List<SubcategoryModel>> streamSubcategories(String categoryId) {
    if (categoryId == 'all') {
      return _firestore
          .collectionGroup('subcategories')
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) {
              return defaultAllSubcategories;
            }
            final list = snapshot.docs
                .map((doc) => SubcategoryModel.fromFirestore(doc, doc.reference.parent.parent?.id ?? ''))
                .toList();
            list.sort((a, b) => a.order.compareTo(b.order));
            return list;
          })
          .handleError((error) {
            debugPrint('Firestore all subcategories stream notice: $error');
            return defaultAllSubcategories;
          });
    }

    return _firestore
        .collection('categories')
        .doc(categoryId)
        .collection('subcategories')
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) {
            final subList = defaultAllSubcategories.where((s) => s.categoryId == categoryId).toList();
            return subList.isNotEmpty ? subList : defaultAllSubcategories;
          }
          final list = snapshot.docs
              .map((doc) => SubcategoryModel.fromFirestore(doc, categoryId))
              .toList();
          list.sort((a, b) => a.order.compareTo(b.order));
          return list;
        })
        .handleError((error) {
          debugPrint('Firestore subcategory stream notice: $error');
          final subList = defaultAllSubcategories.where((s) => s.categoryId == categoryId).toList();
          return subList.isNotEmpty ? subList : defaultAllSubcategories;
        });
  }

  /// Add a new Category to Firestore
  Future<void> addCategory(CategoryModel category) async {
    try {
      final docRef = category.id.isNotEmpty
          ? _firestore.collection('categories').doc(category.id)
          : _firestore.collection('categories').doc();

      await docRef.set(category.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding category to Firestore: $e');
      rethrow;
    }
  }

  /// Delete a Category from Firestore
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
    } catch (e) {
      debugPrint('Error deleting category from Firestore: $e');
      rethrow;
    }
  }

  /// Add a Subcategory to Firestore
  Future<void> addSubcategory(String categoryId, SubcategoryModel subcategory) async {
    try {
      final docRef = subcategory.id.isNotEmpty
          ? _firestore
              .collection('categories')
              .doc(categoryId)
              .collection('subcategories')
              .doc(subcategory.id)
          : _firestore
              .collection('categories')
              .doc(categoryId)
              .collection('subcategories')
              .doc();

      await docRef.set(subcategory.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding subcategory to Firestore: $e');
      rethrow;
    }
  }

  /// Delete a Subcategory from Firestore
  Future<void> deleteSubcategory(String categoryId, String subcategoryId) async {
    try {
      await _firestore
          .collection('categories')
          .doc(categoryId)
          .collection('subcategories')
          .doc(subcategoryId)
          .delete();
    } catch (e) {
      debugPrint('Error deleting subcategory from Firestore: $e');
      rethrow;
    }
  }

  /// Default fallback categories
  static List<CategoryModel> get defaultCategories => [
        CategoryModel(
          id: 'electronics',
          name: 'Electronics',
          iconName: 'tv',
          colorHex: '#3B82F6',
          order: 1,
        ),
        CategoryModel(
          id: 'vehicles',
          name: 'Vehicles',
          iconName: 'car',
          colorHex: '#F59E0B',
          order: 2,
        ),
        CategoryModel(
          id: 'jobs',
          name: 'Jobs',
          iconName: 'work',
          colorHex: '#2563EB',
          order: 3,
        ),
        CategoryModel(
          id: 'services',
          name: 'Services',
          iconName: 'groups',
          colorHex: '#10B981',
          order: 4,
        ),
      ];

  static List<SubcategoryModel> get defaultAllSubcategories => [
        SubcategoryModel(id: 'laptops', categoryId: 'electronics', name: 'Laptops', iconName: 'laptop', order: 1),
        SubcategoryModel(id: 'smartphones', categoryId: 'electronics', name: 'Smartphones', iconName: 'phone', order: 2),
        SubcategoryModel(id: 'audio', categoryId: 'electronics', name: 'Audio', iconName: 'audio', order: 3),
        SubcategoryModel(id: 'cars', categoryId: 'vehicles', name: 'Used Cars', iconName: 'car', order: 4),
        SubcategoryModel(id: 'bikes', categoryId: 'vehicles', name: 'Bikes', iconName: 'bike', order: 5),
        SubcategoryModel(id: 'software', categoryId: 'jobs', name: 'IT Jobs', iconName: 'code', order: 6),
        SubcategoryModel(id: 'plumbing', categoryId: 'services', name: 'Services', iconName: 'tools', order: 7),
      ];

  /// Seed default Categories and Subcategories into Firestore
  Future<void> seedDefaultCategories() async {
    try {
      final snapshot = await _firestore.collection('categories').limit(1).get();
      if (snapshot.docs.isEmpty) {
        for (var cat in defaultCategories) {
          await _firestore.collection('categories').doc(cat.id).set(cat.toMap());

          // Seed default subcategories
          List<SubcategoryModel> subcats = [];
          if (cat.id == 'electronics') {
            subcats = [
              SubcategoryModel(id: 'laptops', categoryId: 'electronics', name: 'Laptops', iconName: 'laptop', order: 1),
              SubcategoryModel(id: 'smartphones', categoryId: 'electronics', name: 'Smartphones', iconName: 'phone', order: 2),
              SubcategoryModel(id: 'audio', categoryId: 'electronics', name: 'Audio & Headphones', iconName: 'audio', order: 3),
            ];
          } else if (cat.id == 'vehicles') {
            subcats = [
              SubcategoryModel(id: 'cars', categoryId: 'vehicles', name: 'Used Cars', iconName: 'car', order: 1),
              SubcategoryModel(id: 'bikes', categoryId: 'vehicles', name: 'Bikes & Scooters', iconName: 'bike', order: 2),
            ];
          } else if (cat.id == 'jobs') {
            subcats = [
              SubcategoryModel(id: 'software', categoryId: 'jobs', name: 'IT & Software', iconName: 'code', order: 1),
              SubcategoryModel(id: 'sales', categoryId: 'jobs', name: 'Sales & Marketing', iconName: 'work', order: 2),
            ];
          } else if (cat.id == 'services') {
            subcats = [
              SubcategoryModel(id: 'plumbing', categoryId: 'services', name: 'Plumbing & Repair', iconName: 'plumbing', order: 1),
            ];
          }

          for (var subcat in subcats) {
            await _firestore
                .collection('categories')
                .doc(cat.id)
                .collection('subcategories')
                .doc(subcat.id)
                .set(subcat.toMap());
          }
        }
      }
    } catch (e) {
      debugPrint('Category seed notice: $e');
    }
  }
}
