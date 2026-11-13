import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/category_models.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream Categories (backwards compatibility wrapper)
  Stream<List<CategoryModel>> streamCategories([String moduleType = 'sell']) {
    return streamCategoriesByModule(moduleType);
  }

  /// Stream Categories directly from root `categories` collection in Firebase Firestore (filtered by module: 'sell', 'buy', 'rental', 'services')
  Stream<List<CategoryModel>> streamCategoriesByModule(String moduleType) {
    Query query = _firestore.collection('categories');

    String targetModule = moduleType;
    if (targetModule == 'sell_buy') targetModule = 'sell';

    if (targetModule != 'all' && targetModule.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: targetModule);
    }

    return query.snapshots().map((snapshot) {
      final List<CategoryModel> list = [];

      // Add "All" Category Option
      list.add(CategoryModel(
        id: 'all',
        name: 'All',
        iconName: 'all',
        colorHex: '#2563EB',
        moduleType: targetModule,
        order: 0,
      ));

      if (snapshot.docs.isNotEmpty) {
        final fetched = snapshot.docs
            .map((doc) => CategoryModel.fromFirestore(doc))
            .where((cat) => cat.isActive)
            .toList();
        fetched.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        list.addAll(fetched);
      }

      return list;
    }).handleError((error) {
      debugPrint('Firestore category stream notice: $error');
      return [
        CategoryModel(id: 'all', name: 'All', iconName: 'all', colorHex: '#2563EB', moduleType: targetModule, order: 0),
      ];
    });
  }

  /// Stream ALL Categories for Admin (including deactivated categories)
  Stream<List<CategoryModel>> streamAllCategoriesForAdmin(String moduleType) {
    Query query = _firestore.collection('categories');

    String targetModule = moduleType;
    if (targetModule == 'sell_buy') targetModule = 'sell';

    if (targetModule != 'all' && targetModule.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: targetModule);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    }).handleError((error) {
      debugPrint('Firestore admin category stream notice: $error');
      return <CategoryModel>[];
    });
  }

  /// Stream Subcategories directly from root `subcategories` collection
  Stream<List<SubcategoryModel>> streamSubcategories(String categoryId, [String moduleType = 'all']) {
    Query query = _firestore.collection('subcategories');

    String targetModule = moduleType;
    if (targetModule == 'sell_buy') targetModule = 'sell';

    if (categoryId != 'all' && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    } else if (targetModule != 'all' && targetModule.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: targetModule);
    }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SubcategoryModel.fromFirestore(doc, categoryId))
          .where((sub) => sub.isActive)
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    }).handleError((error) {
      debugPrint('Firestore subcategories stream notice: $error');
      return <SubcategoryModel>[];
    });
  }

  /// Add or Update a Category in root `categories` collection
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

  /// Delete a Category from root `categories` and matching subcategories
  Future<void> deleteCategory(String categoryId) async {
    try {
      final subcatsSnap = await _firestore
          .collection('subcategories')
          .where('categoryId', isEqualTo: categoryId)
          .get();

      for (var doc in subcatsSnap.docs) {
        await doc.reference.delete();
      }

      await _firestore.collection('categories').doc(categoryId).delete();
    } catch (e) {
      debugPrint('Error deleting category from Firestore: $e');
      rethrow;
    }
  }

  /// Toggle Active Status of a Category
  Future<void> toggleCategoryActiveStatus(String categoryId, bool isActive) async {
    try {
      await _firestore.collection('categories').doc(categoryId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error toggling category status: $e');
      rethrow;
    }
  }

  /// Add or Update a Subcategory in root `subcategories` collection
  Future<void> addSubcategory(String categoryId, SubcategoryModel subcategory, [String moduleType = 'sell']) async {
    try {
      final subcatData = subcategory.toMap();
      subcatData['categoryId'] = categoryId;
      subcatData['parentId'] = categoryId;
      subcatData['moduleType'] = moduleType;

      final docRef = subcategory.id.isNotEmpty
          ? _firestore.collection('subcategories').doc(subcategory.id)
          : _firestore.collection('subcategories').doc();

      await docRef.set(subcatData, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding subcategory to Firestore: $e');
      rethrow;
    }
  }

  /// Delete a Subcategory from Firestore
  Future<void> deleteSubcategory(String categoryId, String subcategoryId) async {
    try {
      await _firestore.collection('subcategories').doc(subcategoryId).delete();
    } catch (e) {
      debugPrint('Error deleting subcategory from Firestore: $e');
      rethrow;
    }
  }

  // Backwards compatibility alias getters
  static List<CategoryModel> get defaultCategories => sellCategories;
  static List<SubcategoryModel> get defaultAllSubcategories => sellSubcategories;

  // ================= 1. SELL MODULE (25 Categories) =================
  static List<CategoryModel> get sellCategories => [
        CategoryModel(id: 'sell_vehicles_automobiles', name: 'Vehicles & Automobiles', iconName: 'car', colorHex: '#3B82F6', moduleType: 'sell', sortOrder: 1),
        CategoryModel(id: 'sell_property_real_estate', name: 'Property & Real Estate', iconName: 'home', colorHex: '#10B981', moduleType: 'sell', sortOrder: 2),
        CategoryModel(id: 'sell_furniture_home_decor', name: 'Furniture & Home Decor', iconName: 'furniture', colorHex: '#0D9488', moduleType: 'sell', sortOrder: 3),
        CategoryModel(id: 'sell_electronics_appliances', name: 'Electronics & Appliances', iconName: 'tv', colorHex: '#2563EB', moduleType: 'sell', sortOrder: 4),
        CategoryModel(id: 'sell_fashion_clothing', name: 'Fashion & Clothing', iconName: 'fashion', colorHex: '#EC4899', moduleType: 'sell', sortOrder: 5),
        CategoryModel(id: 'sell_jewellery_accessories', name: 'Jewellery & Accessories', iconName: 'jewellery_accessories', colorHex: '#8B5CF6', moduleType: 'sell', sortOrder: 6),
        CategoryModel(id: 'sell_home_kitchen', name: 'Home & Kitchen', iconName: 'home_kitchen', colorHex: '#F59E0B', moduleType: 'sell', sortOrder: 7),
        CategoryModel(id: 'sell_computers_accessories', name: 'Computers & Accessories', iconName: 'laptop', colorHex: '#3B82F6', moduleType: 'sell', sortOrder: 8),
        CategoryModel(id: 'sell_sports_fitness', name: 'Sports & Fitness', iconName: 'sports', colorHex: '#EF4444', moduleType: 'sell', sortOrder: 9),
        CategoryModel(id: 'sell_books_education', name: 'Books & Education', iconName: 'book', colorHex: '#84CC16', moduleType: 'sell', sortOrder: 10),
        CategoryModel(id: 'sell_baby_kids_products', name: 'Baby & Kids Products', iconName: 'baby_kids_products', colorHex: '#F472B6', moduleType: 'sell', sortOrder: 11),
        CategoryModel(id: 'sell_musical_instruments', name: 'Musical Instruments', iconName: 'musical_instruments', colorHex: '#A855F7', moduleType: 'sell', sortOrder: 12),
        CategoryModel(id: 'sell_pets_supplies', name: 'Pets & Pet Supplies', iconName: 'pets', colorHex: '#F97316', moduleType: 'sell', sortOrder: 13),
        CategoryModel(id: 'sell_tools_machinery', name: 'Tools & Machinery', iconName: 'tools', colorHex: '#64748B', moduleType: 'sell', sortOrder: 14),
        CategoryModel(id: 'sell_agriculture_farming', name: 'Agriculture & Farming', iconName: 'agriculture_farming', colorHex: '#16A34A', moduleType: 'sell', sortOrder: 15),
        CategoryModel(id: 'sell_office_business_equipment', name: 'Office & Business Equipment', iconName: 'business', colorHex: '#475569', moduleType: 'sell', sortOrder: 16),
        CategoryModel(id: 'sell_beauty_personal_care', name: 'Beauty & Personal Care', iconName: 'beauty_personal_care', colorHex: '#F43F5E', moduleType: 'sell', sortOrder: 17),
        CategoryModel(id: 'sell_toys_games', name: 'Toys & Games', iconName: 'toys_games', colorHex: '#EAB308', moduleType: 'sell', sortOrder: 18),
        CategoryModel(id: 'sell_art_craft_collectibles', name: 'Art, Craft & Collectibles', iconName: 'art_craft_collectibles', colorHex: '#D97706', moduleType: 'sell', sortOrder: 19),
        CategoryModel(id: 'sell_building_construction_materials', name: 'Building & Construction Materials', iconName: 'building_construction_materials', colorHex: '#78350F', moduleType: 'sell', sortOrder: 20),
        CategoryModel(id: 'sell_travel_luggage', name: 'Travel & Luggage', iconName: 'travel_luggage', colorHex: '#0EA5E9', moduleType: 'sell', sortOrder: 21),
        CategoryModel(id: 'sell_food_grocery', name: 'Food & Grocery', iconName: 'food_grocery', colorHex: '#22C55E', moduleType: 'sell', sortOrder: 22),
        CategoryModel(id: 'sell_mobile_accessories', name: 'Mobile Accessories', iconName: 'phone', colorHex: '#6366F1', moduleType: 'sell', sortOrder: 23),
        CategoryModel(id: 'sell_electrical_lighting', name: 'Electrical & Lighting', iconName: 'electrical_lighting', colorHex: '#EAB308', moduleType: 'sell', sortOrder: 24),
        CategoryModel(id: 'sell_other_items', name: 'Other Items', iconName: 'other_items', colorHex: '#94A3B8', moduleType: 'sell', sortOrder: 25),
      ];

  // Subcategories list for Sell module
  static List<SubcategoryModel> get sellSubcategories => [
        SubcategoryModel(id: 'sell_cars', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Cars', iconName: 'car', sortOrder: 1),
        SubcategoryModel(id: 'sell_bikes', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Bikes', iconName: 'bike', sortOrder: 2),
        SubcategoryModel(id: 'sell_scooters', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Scooters', iconName: 'bike', sortOrder: 3),
        SubcategoryModel(id: 'sell_electric_vehicles', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Electric Vehicles', iconName: 'car', sortOrder: 4),
        SubcategoryModel(id: 'sell_bicycles', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Bicycles', iconName: 'bike', sortOrder: 5),
        SubcategoryModel(id: 'sell_trucks', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Trucks', iconName: 'car', sortOrder: 6),
        SubcategoryModel(id: 'sell_buses', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Buses', iconName: 'car', sortOrder: 7),
        SubcategoryModel(id: 'sell_auto_rickshaws', categoryId: 'sell_vehicles_automobiles', moduleType: 'sell', name: 'Auto Rickshaws', iconName: 'car', sortOrder: 8),

        SubcategoryModel(id: 'sell_apartments_flats', categoryId: 'sell_property_real_estate', moduleType: 'sell', name: 'Apartments / Flats', iconName: 'house', sortOrder: 1),
        SubcategoryModel(id: 'sell_independent_houses', categoryId: 'sell_property_real_estate', moduleType: 'sell', name: 'Independent Houses', iconName: 'house', sortOrder: 2),
        SubcategoryModel(id: 'sell_villas', categoryId: 'sell_property_real_estate', moduleType: 'sell', name: 'Villas', iconName: 'house', sortOrder: 3),

        SubcategoryModel(id: 'sell_sofas', categoryId: 'sell_furniture_home_decor', moduleType: 'sell', name: 'Sofas', iconName: 'furniture', sortOrder: 1),
        SubcategoryModel(id: 'sell_beds', categoryId: 'sell_furniture_home_decor', moduleType: 'sell', name: 'Beds', iconName: 'furniture', sortOrder: 2),
        SubcategoryModel(id: 'sell_wardrobes', categoryId: 'sell_furniture_home_decor', moduleType: 'sell', name: 'Wardrobes', iconName: 'furniture', sortOrder: 3),

        SubcategoryModel(id: 'sell_mobile_phones', categoryId: 'sell_electronics_appliances', moduleType: 'sell', name: 'Mobile Phones', iconName: 'phone', sortOrder: 1),
        SubcategoryModel(id: 'sell_laptops', categoryId: 'sell_electronics_appliances', moduleType: 'sell', name: 'Laptops', iconName: 'laptop', sortOrder: 2),
        SubcategoryModel(id: 'sell_televisions', categoryId: 'sell_electronics_appliances', moduleType: 'sell', name: 'Televisions', iconName: 'tv', sortOrder: 3),
      ];

  // ================= 2. BUY MODULE (25 Categories) =================
  static List<CategoryModel> get buyCategories => [
        CategoryModel(id: 'buy_vehicles_automobiles', name: 'Vehicles & Automobiles', iconName: 'car', colorHex: '#3B82F6', moduleType: 'buy', sortOrder: 1),
        CategoryModel(id: 'buy_property_real_estate', name: 'Property & Real Estate', iconName: 'home', colorHex: '#10B981', moduleType: 'buy', sortOrder: 2),
        CategoryModel(id: 'buy_furniture_home_decor', name: 'Furniture & Home Decor', iconName: 'furniture', colorHex: '#0D9488', moduleType: 'buy', sortOrder: 3),
        CategoryModel(id: 'buy_electronics_appliances', name: 'Electronics & Appliances', iconName: 'tv', colorHex: '#2563EB', moduleType: 'buy', sortOrder: 4),
        CategoryModel(id: 'buy_fashion_clothing', name: 'Fashion & Clothing', iconName: 'fashion', colorHex: '#EC4899', moduleType: 'buy', sortOrder: 5),
        CategoryModel(id: 'buy_jewellery_accessories', name: 'Jewellery & Accessories', iconName: 'jewellery_accessories', colorHex: '#8B5CF6', moduleType: 'buy', sortOrder: 6),
        CategoryModel(id: 'buy_home_kitchen', name: 'Home & Kitchen', iconName: 'home_kitchen', colorHex: '#F59E0B', moduleType: 'buy', sortOrder: 7),
        CategoryModel(id: 'buy_computers_accessories', name: 'Computers & Accessories', iconName: 'laptop', colorHex: '#3B82F6', moduleType: 'buy', sortOrder: 8),
        CategoryModel(id: 'buy_sports_fitness', name: 'Sports & Fitness', iconName: 'sports', colorHex: '#EF4444', moduleType: 'buy', sortOrder: 9),
        CategoryModel(id: 'buy_books_education', name: 'Books & Education', iconName: 'book', colorHex: '#84CC16', moduleType: 'buy', sortOrder: 10),
        CategoryModel(id: 'buy_baby_kids_products', name: 'Baby & Kids Products', iconName: 'baby_kids_products', colorHex: '#F472B6', moduleType: 'buy', sortOrder: 11),
        CategoryModel(id: 'buy_musical_instruments', name: 'Musical Instruments', iconName: 'musical_instruments', colorHex: '#A855F7', moduleType: 'buy', sortOrder: 12),
        CategoryModel(id: 'buy_pets_supplies', name: 'Pets & Pet Supplies', iconName: 'pets', colorHex: '#F97316', moduleType: 'buy', sortOrder: 13),
        CategoryModel(id: 'buy_tools_machinery', name: 'Tools & Machinery', iconName: 'tools', colorHex: '#64748B', moduleType: 'buy', sortOrder: 14),
        CategoryModel(id: 'buy_agriculture_farming', name: 'Agriculture & Farming', iconName: 'agriculture_farming', colorHex: '#16A34A', moduleType: 'buy', sortOrder: 15),
        CategoryModel(id: 'buy_office_business_equipment', name: 'Office & Business Equipment', iconName: 'business', colorHex: '#475569', moduleType: 'buy', sortOrder: 16),
        CategoryModel(id: 'buy_beauty_personal_care', name: 'Beauty & Personal Care', iconName: 'beauty_personal_care', colorHex: '#F43F5E', moduleType: 'buy', sortOrder: 17),
        CategoryModel(id: 'buy_toys_games', name: 'Toys & Games', iconName: 'toys_games', colorHex: '#EAB308', moduleType: 'buy', sortOrder: 18),
        CategoryModel(id: 'buy_art_craft_collectibles', name: 'Art, Craft & Collectibles', iconName: 'art_craft_collectibles', colorHex: '#D97706', moduleType: 'buy', sortOrder: 19),
        CategoryModel(id: 'buy_building_construction_materials', name: 'Building & Construction Materials', iconName: 'building_construction_materials', colorHex: '#78350F', moduleType: 'buy', sortOrder: 20),
        CategoryModel(id: 'buy_travel_luggage', name: 'Travel & Luggage', iconName: 'travel_luggage', colorHex: '#0EA5E9', moduleType: 'buy', sortOrder: 21),
        CategoryModel(id: 'buy_food_grocery', name: 'Food & Grocery', iconName: 'food_grocery', colorHex: '#22C55E', moduleType: 'buy', sortOrder: 22),
        CategoryModel(id: 'buy_mobile_accessories', name: 'Mobile Accessories', iconName: 'phone', colorHex: '#6366F1', moduleType: 'buy', sortOrder: 23),
        CategoryModel(id: 'buy_electrical_lighting', name: 'Electrical & Lighting', iconName: 'electrical_lighting', colorHex: '#EAB308', moduleType: 'buy', sortOrder: 24),
        CategoryModel(id: 'buy_other_items', name: 'Other Items', iconName: 'other_items', colorHex: '#94A3B8', moduleType: 'buy', sortOrder: 25),
      ];

  // Subcategories list for Buy module
  static List<SubcategoryModel> get buySubcategories => [
        SubcategoryModel(id: 'buy_cars', categoryId: 'buy_vehicles_automobiles', moduleType: 'buy', name: 'Cars', iconName: 'car', sortOrder: 1),
        SubcategoryModel(id: 'buy_bikes', categoryId: 'buy_vehicles_automobiles', moduleType: 'buy', name: 'Bikes', iconName: 'bike', sortOrder: 2),
        SubcategoryModel(id: 'buy_scooters', categoryId: 'buy_vehicles_automobiles', moduleType: 'buy', name: 'Scooters', iconName: 'bike', sortOrder: 3),
        SubcategoryModel(id: 'buy_mobile_phones', categoryId: 'buy_electronics_appliances', moduleType: 'buy', name: 'Mobile Phones', iconName: 'phone', sortOrder: 1),
        SubcategoryModel(id: 'buy_laptops', categoryId: 'buy_electronics_appliances', moduleType: 'buy', name: 'Laptops', iconName: 'laptop', sortOrder: 2),
      ];

  // ================= 3. RENTAL MODULE (20 Categories) =================
  static List<CategoryModel> get rentalCategories => [
        CategoryModel(id: 'residential_property_rental', name: 'Residential Property', iconName: 'home', colorHex: '#10B981', moduleType: 'rental', sortOrder: 1),
        CategoryModel(id: 'commercial_property_rental', name: 'Commercial Property', iconName: 'business', colorHex: '#2563EB', moduleType: 'rental', sortOrder: 2),
        CategoryModel(id: 'vehicles_rental', name: 'Vehicles', iconName: 'car', colorHex: '#3B82F6', moduleType: 'rental', sortOrder: 3),
        CategoryModel(id: 'bikes_scooters_rental', name: 'Bikes & Scooters', iconName: 'bike', colorHex: '#F59E0B', moduleType: 'rental', sortOrder: 4),
        CategoryModel(id: 'cars_rental', name: 'Cars', iconName: 'car', colorHex: '#6366F1', moduleType: 'rental', sortOrder: 5),
        CategoryModel(id: 'furniture_rental', name: 'Furniture', iconName: 'furniture', colorHex: '#0D9488', moduleType: 'rental', sortOrder: 6),
        CategoryModel(id: 'electronics_appliances_rental', name: 'Electronics & Appliances', iconName: 'tv', colorHex: '#8B5CF6', moduleType: 'rental', sortOrder: 7),
        CategoryModel(id: 'computers_laptops_rental', name: 'Computers & Laptops', iconName: 'laptop', colorHex: '#0284C7', moduleType: 'rental', sortOrder: 8),
        CategoryModel(id: 'tools_machinery_rental', name: 'Tools & Machinery', iconName: 'tools', colorHex: '#64748B', moduleType: 'rental', sortOrder: 9),
        CategoryModel(id: 'construction_equipment_rental', name: 'Construction Equipment', iconName: 'building_construction_materials', colorHex: '#D97706', moduleType: 'rental', sortOrder: 10),
        CategoryModel(id: 'agricultural_equipment_rental', name: 'Agricultural Equipment', iconName: 'agriculture_farming', colorHex: '#16A34A', moduleType: 'rental', sortOrder: 11),
        CategoryModel(id: 'sports_equipment_rental', name: 'Sports Equipment', iconName: 'sports', colorHex: '#EF4444', moduleType: 'rental', sortOrder: 12),
        CategoryModel(id: 'musical_instruments_rental', name: 'Musical Instruments', iconName: 'musical_instruments', colorHex: '#A855F7', moduleType: 'rental', sortOrder: 13),
        CategoryModel(id: 'event_equipment_rental', name: 'Event Equipment', iconName: 'groups', colorHex: '#EC4899', moduleType: 'rental', sortOrder: 14),
        CategoryModel(id: 'office_equipment_rental', name: 'Office Equipment', iconName: 'business', colorHex: '#475569', moduleType: 'rental', sortOrder: 15),
        CategoryModel(id: 'photography_videography_rental', name: 'Photography & Videography Equipment', iconName: 'tv', colorHex: '#06B6D4', moduleType: 'rental', sortOrder: 16),
        CategoryModel(id: 'party_supplies_rental', name: 'Party Supplies', iconName: 'toys_games', colorHex: '#F43F5E', moduleType: 'rental', sortOrder: 17),
        CategoryModel(id: 'travel_camping_rental', name: 'Travel & Camping Equipment', iconName: 'travel_luggage', colorHex: '#84CC16', moduleType: 'rental', sortOrder: 18),
        CategoryModel(id: 'storage_warehousing_rental', name: 'Storage & Warehousing', iconName: 'home', colorHex: '#0F172A', moduleType: 'rental', sortOrder: 19),
        CategoryModel(id: 'other_rentals', name: 'Other Rentals', iconName: 'other_items', colorHex: '#94A3B8', moduleType: 'rental', sortOrder: 20),
      ];

  // ================= 4. SERVICES MODULE (28 Categories) =================
  static List<CategoryModel> get servicesCategories => [
        CategoryModel(id: 'home_services', name: 'Home Services', iconName: 'home', colorHex: '#3B82F6', moduleType: 'services', sortOrder: 1),
        CategoryModel(id: 'construction_renovation', name: 'Construction & Renovation', iconName: 'building_construction_materials', colorHex: '#D97706', moduleType: 'services', sortOrder: 2),
        CategoryModel(id: 'electrical_services', name: 'Electrical Services', iconName: 'electrical_lighting', colorHex: '#EAB308', moduleType: 'services', sortOrder: 3),
        CategoryModel(id: 'plumbing_services', name: 'Plumbing Services', iconName: 'tools', colorHex: '#0284C7', moduleType: 'services', sortOrder: 4),
        CategoryModel(id: 'cleaning_services', name: 'Cleaning Services', iconName: 'home', colorHex: '#06B6D4', moduleType: 'services', sortOrder: 5),
        CategoryModel(id: 'painting_services', name: 'Painting Services', iconName: 'art_craft_collectibles', colorHex: '#8B5CF6', moduleType: 'services', sortOrder: 6),
        CategoryModel(id: 'repair_maintenance', name: 'Repair & Maintenance', iconName: 'tools', colorHex: '#64748B', moduleType: 'services', sortOrder: 7),
        CategoryModel(id: 'vehicle_services', name: 'Vehicle Services', iconName: 'car', colorHex: '#2563EB', moduleType: 'services', sortOrder: 8),
        CategoryModel(id: 'beauty_personal_care_service', name: 'Beauty & Personal Care', iconName: 'beauty_personal_care', colorHex: '#EC4899', moduleType: 'services', sortOrder: 9),
        CategoryModel(id: 'health_wellness', name: 'Health & Wellness', iconName: 'groups', colorHex: '#10B981', moduleType: 'services', sortOrder: 10),
        CategoryModel(id: 'education_training', name: 'Education & Training', iconName: 'book', colorHex: '#84CC16', moduleType: 'services', sortOrder: 11),
        CategoryModel(id: 'it_technology', name: 'IT & Technology', iconName: 'laptop', colorHex: '#3B82F6', moduleType: 'services', sortOrder: 12),
        CategoryModel(id: 'web_app_development', name: 'Web & App Development', iconName: 'laptop', colorHex: '#6366F1', moduleType: 'services', sortOrder: 13),
        CategoryModel(id: 'design_creative_services', name: 'Design & Creative Services', iconName: 'art_craft_collectibles', colorHex: '#A855F7', moduleType: 'services', sortOrder: 14),
        CategoryModel(id: 'digital_marketing', name: 'Digital Marketing', iconName: 'business', colorHex: '#F59E0B', moduleType: 'services', sortOrder: 15),
        CategoryModel(id: 'photography_videography_service', name: 'Photography & Videography', iconName: 'tv', colorHex: '#0284C7', moduleType: 'services', sortOrder: 16),
        CategoryModel(id: 'event_management', name: 'Event Management', iconName: 'groups', colorHex: '#F43F5E', moduleType: 'services', sortOrder: 17),
        CategoryModel(id: 'transportation_logistics', name: 'Transportation & Logistics', iconName: 'commercial_vehicles', colorHex: '#1E293B', moduleType: 'services', sortOrder: 18),
        CategoryModel(id: 'professional_services', name: 'Professional Services', iconName: 'work', colorHex: '#475569', moduleType: 'services', sortOrder: 19),
        CategoryModel(id: 'business_services', name: 'Business Services', iconName: 'business', colorHex: '#2563EB', moduleType: 'services', sortOrder: 20),
        CategoryModel(id: 'legal_financial_services', name: 'Legal & Financial Services', iconName: 'business', colorHex: '#0F172A', moduleType: 'services', sortOrder: 21),
        CategoryModel(id: 'real_estate_services', name: 'Real Estate Services', iconName: 'home', colorHex: '#059669', moduleType: 'services', sortOrder: 22),
        CategoryModel(id: 'catering_food_services', name: 'Catering & Food Services', iconName: 'food_grocery', colorHex: '#EAB308', moduleType: 'services', sortOrder: 23),
        CategoryModel(id: 'pet_care_services', name: 'Pet Care Services', iconName: 'pets', colorHex: '#F97316', moduleType: 'services', sortOrder: 24),
        CategoryModel(id: 'gardening_landscaping', name: 'Gardening & Landscaping', iconName: 'agriculture_farming', colorHex: '#16A34A', moduleType: 'services', sortOrder: 25),
        CategoryModel(id: 'tailoring_fashion_services', name: 'Tailoring & Fashion Services', iconName: 'fashion', colorHex: '#F472B6', moduleType: 'services', sortOrder: 26),
        CategoryModel(id: 'domestic_personal_assistance', name: 'Domestic & Personal Assistance', iconName: 'groups', colorHex: '#38BDF8', moduleType: 'services', sortOrder: 27),
        CategoryModel(id: 'other_services', name: 'Other Services', iconName: 'other_items', colorHex: '#94A3B8', moduleType: 'services', sortOrder: 28),
      ];

  /// Idempotent Seed all 4 Modules (SELL, BUY, RENTAL, SERVICES) Taxonomy to Firebase Firestore
  Future<void> seedFourModulesTaxonomy() async {
    try {
      // 1. Seed SELL
      for (var cat in sellCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap(), SetOptions(merge: true));
      }
      for (var subcat in sellSubcategories) {
        await _firestore.collection('subcategories').doc(subcat.id).set(subcat.toMap(), SetOptions(merge: true));
      }

      // 2. Seed BUY
      for (var cat in buyCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap(), SetOptions(merge: true));
      }
      for (var subcat in buySubcategories) {
        await _firestore.collection('subcategories').doc(subcat.id).set(subcat.toMap(), SetOptions(merge: true));
      }

      // 3. Seed RENTAL
      for (var cat in rentalCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap(), SetOptions(merge: true));
      }

      // 4. Seed SERVICES
      for (var cat in servicesCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap(), SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Four modules taxonomy seed notice: $e');
      rethrow;
    }
  }

  /// Alias method
  Future<void> seedAllThreeModulesTaxonomy() => seedFourModulesTaxonomy();
}
