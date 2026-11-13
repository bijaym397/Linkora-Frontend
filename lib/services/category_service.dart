import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/category_models.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream Categories (backwards compatibility wrapper)
  Stream<List<CategoryModel>> streamCategories([String moduleType = 'all']) {
    return streamCategoriesByModule(moduleType);
  }

  /// Stream Categories directly from root `categories` collection in Firebase Firestore (100% Firestore data, NO local fallback)
  Stream<List<CategoryModel>> streamCategoriesByModule(String moduleType) {
    Query query = _firestore.collection('categories');

    if (moduleType != 'all' && moduleType.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: moduleType);
    }

    return query.snapshots().map((snapshot) {
      final List<CategoryModel> list = [];

      // Add "All" Category Option
      list.add(CategoryModel(
        id: 'all',
        name: 'All',
        iconName: 'all',
        colorHex: '#2563EB',
        moduleType: moduleType,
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
        CategoryModel(id: 'all', name: 'All', iconName: 'all', colorHex: '#2563EB', moduleType: moduleType, order: 0),
      ];
    });
  }

  /// Stream ALL Categories for Admin directly from Firebase Firestore (100% Firestore data, NO local fallback)
  Stream<List<CategoryModel>> streamAllCategoriesForAdmin(String moduleType) {
    Query query = _firestore.collection('categories');

    if (moduleType != 'all' && moduleType.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: moduleType);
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

  /// Stream Subcategories directly from root `subcategories` collection in Firebase Firestore (100% Firestore data, NO local fallback)
  Stream<List<SubcategoryModel>> streamSubcategories(String categoryId, [String moduleType = 'all']) {
    Query query = _firestore.collection('subcategories');

    if (categoryId != 'all' && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    } else if (moduleType != 'all' && moduleType.isNotEmpty) {
      query = query.where('moduleType', isEqualTo: moduleType);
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

  /// Add or Update a Category in root `categories` collection in Firebase Firestore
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

  /// Delete a Category from root `categories` and matching subcategories from Firebase Firestore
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

  /// Toggle Active Status of a Category in Firebase Firestore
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

  /// Add or Update a Subcategory in root `subcategories` collection in Firebase Firestore
  Future<void> addSubcategory(String categoryId, SubcategoryModel subcategory, [String moduleType = 'sell_buy']) async {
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

  /// Delete a Subcategory from Firebase Firestore
  Future<void> deleteSubcategory(String categoryId, String subcategoryId) async {
    try {
      await _firestore.collection('subcategories').doc(subcategoryId).delete();
    } catch (e) {
      debugPrint('Error deleting subcategory from Firestore: $e');
      rethrow;
    }
  }

  /// Backwards compatibility alias getters
  static List<CategoryModel> get defaultCategories => sellBuyCategories;
  static List<SubcategoryModel> get defaultAllSubcategories => sellBuySubcategories;

  // ================= A. SELL / BUY (25 Categories) =================
  static List<CategoryModel> get sellBuyCategories => [
        CategoryModel(id: 'vehicles_automobiles', name: 'Vehicles & Automobiles', iconName: 'car', colorHex: '#3B82F6', moduleType: 'sell_buy', sortOrder: 1),
        CategoryModel(id: 'property_real_estate', name: 'Property & Real Estate', iconName: 'home', colorHex: '#10B981', moduleType: 'sell_buy', sortOrder: 2),
        CategoryModel(id: 'furniture_home_decor', name: 'Furniture & Home Decor', iconName: 'furniture', colorHex: '#0D9488', moduleType: 'sell_buy', sortOrder: 3),
        CategoryModel(id: 'electronics_appliances', name: 'Electronics & Appliances', iconName: 'tv', colorHex: '#2563EB', moduleType: 'sell_buy', sortOrder: 4),
        CategoryModel(id: 'fashion_clothing', name: 'Fashion & Clothing', iconName: 'fashion', colorHex: '#EC4899', moduleType: 'sell_buy', sortOrder: 5),
        CategoryModel(id: 'jewellery_accessories', name: 'Jewellery & Accessories', iconName: 'jewellery_accessories', colorHex: '#8B5CF6', moduleType: 'sell_buy', sortOrder: 6),
        CategoryModel(id: 'home_kitchen', name: 'Home & Kitchen', iconName: 'home_kitchen', colorHex: '#F59E0B', moduleType: 'sell_buy', sortOrder: 7),
        CategoryModel(id: 'computers_accessories', name: 'Computers & Accessories', iconName: 'laptop', colorHex: '#3B82F6', moduleType: 'sell_buy', sortOrder: 8),
        CategoryModel(id: 'sports_fitness', name: 'Sports & Fitness', iconName: 'sports', colorHex: '#EF4444', moduleType: 'sell_buy', sortOrder: 9),
        CategoryModel(id: 'books_education', name: 'Books & Education', iconName: 'book', colorHex: '#84CC16', moduleType: 'sell_buy', sortOrder: 10),
        CategoryModel(id: 'baby_kids_products', name: 'Baby & Kids Products', iconName: 'baby_kids_products', colorHex: '#F472B6', moduleType: 'sell_buy', sortOrder: 11),
        CategoryModel(id: 'musical_instruments', name: 'Musical Instruments', iconName: 'musical_instruments', colorHex: '#A855F7', moduleType: 'sell_buy', sortOrder: 12),
        CategoryModel(id: 'pets_supplies', name: 'Pets & Pet Supplies', iconName: 'pets', colorHex: '#F97316', moduleType: 'sell_buy', sortOrder: 13),
        CategoryModel(id: 'tools_machinery', name: 'Tools & Machinery', iconName: 'tools', colorHex: '#64748B', moduleType: 'sell_buy', sortOrder: 14),
        CategoryModel(id: 'agriculture_farming', name: 'Agriculture & Farming', iconName: 'agriculture_farming', colorHex: '#16A34A', moduleType: 'sell_buy', sortOrder: 15),
        CategoryModel(id: 'office_business_equipment', name: 'Office & Business Equipment', iconName: 'business', colorHex: '#475569', moduleType: 'sell_buy', sortOrder: 16),
        CategoryModel(id: 'beauty_personal_care', name: 'Beauty & Personal Care', iconName: 'beauty_personal_care', colorHex: '#F43F5E', moduleType: 'sell_buy', sortOrder: 17),
        CategoryModel(id: 'toys_games', name: 'Toys & Games', iconName: 'toys_games', colorHex: '#EAB308', moduleType: 'sell_buy', sortOrder: 18),
        CategoryModel(id: 'art_craft_collectibles', name: 'Art, Craft & Collectibles', iconName: 'art_craft_collectibles', colorHex: '#D97706', moduleType: 'sell_buy', sortOrder: 19),
        CategoryModel(id: 'building_construction_materials', name: 'Building & Construction Materials', iconName: 'building_construction_materials', colorHex: '#78350F', moduleType: 'sell_buy', sortOrder: 20),
        CategoryModel(id: 'travel_luggage', name: 'Travel & Luggage', iconName: 'travel_luggage', colorHex: '#0EA5E9', moduleType: 'sell_buy', sortOrder: 21),
        CategoryModel(id: 'food_grocery', name: 'Food & Grocery', iconName: 'food_grocery', colorHex: '#22C55E', moduleType: 'sell_buy', sortOrder: 22),
        CategoryModel(id: 'mobile_accessories', name: 'Mobile Accessories', iconName: 'phone', colorHex: '#6366F1', moduleType: 'sell_buy', sortOrder: 23),
        CategoryModel(id: 'electrical_lighting', name: 'Electrical & Lighting', iconName: 'electrical_lighting', colorHex: '#EAB308', moduleType: 'sell_buy', sortOrder: 24),
        CategoryModel(id: 'other_items', name: 'Other Items', iconName: 'other_items', colorHex: '#94A3B8', moduleType: 'sell_buy', sortOrder: 25),
      ];

  // ================= B. RENTAL (20 Categories) =================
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

  // ================= C. SERVICES (28 Categories) =================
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

  /// Subcategories list for Sell/Buy module
  static List<SubcategoryModel> get sellBuySubcategories => [
        // Vehicles & Automobiles
        SubcategoryModel(id: 'cars', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Cars', iconName: 'car', sortOrder: 1),
        SubcategoryModel(id: 'bikes', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Bikes', iconName: 'bike', sortOrder: 2),
        SubcategoryModel(id: 'scooters', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Scooters', iconName: 'bike', sortOrder: 3),
        SubcategoryModel(id: 'electric_vehicles', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Electric Vehicles', iconName: 'car', sortOrder: 4),
        SubcategoryModel(id: 'bicycles', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Bicycles', iconName: 'bike', sortOrder: 5),
        SubcategoryModel(id: 'trucks', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Trucks', iconName: 'car', sortOrder: 6),
        SubcategoryModel(id: 'buses', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Buses', iconName: 'car', sortOrder: 7),
        SubcategoryModel(id: 'auto_rickshaws', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Auto Rickshaws', iconName: 'car', sortOrder: 8),
        SubcategoryModel(id: 'commercial_vehicles', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Commercial Vehicles', iconName: 'car', sortOrder: 9),
        SubcategoryModel(id: 'tractors', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Tractors', iconName: 'car', sortOrder: 10),
        SubcategoryModel(id: 'car_accessories', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Car Accessories', iconName: 'tools', sortOrder: 11),
        SubcategoryModel(id: 'bike_accessories', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Bike Accessories', iconName: 'tools', sortOrder: 12),
        SubcategoryModel(id: 'vehicle_spare_parts', categoryId: 'vehicles_automobiles', moduleType: 'sell_buy', name: 'Vehicle Spare Parts', iconName: 'tools', sortOrder: 13),

        // Property & Real Estate
        SubcategoryModel(id: 'apartments_flats', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Apartments / Flats', iconName: 'house', sortOrder: 1),
        SubcategoryModel(id: 'independent_houses', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Independent Houses', iconName: 'house', sortOrder: 2),
        SubcategoryModel(id: 'villas', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Villas', iconName: 'house', sortOrder: 3),
        SubcategoryModel(id: 'residential_plots', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Residential Plots', iconName: 'house', sortOrder: 4),
        SubcategoryModel(id: 'commercial_properties', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Commercial Properties', iconName: 'house', sortOrder: 5),
        SubcategoryModel(id: 'office_spaces', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Office Spaces', iconName: 'house', sortOrder: 6),
        SubcategoryModel(id: 'shops', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Shops', iconName: 'house', sortOrder: 7),
        SubcategoryModel(id: 'agricultural_land', categoryId: 'property_real_estate', moduleType: 'sell_buy', name: 'Agricultural Land', iconName: 'house', sortOrder: 8),

        // Furniture & Home Decor
        SubcategoryModel(id: 'sofas', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Sofas', iconName: 'furniture', sortOrder: 1),
        SubcategoryModel(id: 'beds', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Beds', iconName: 'furniture', sortOrder: 2),
        SubcategoryModel(id: 'wardrobes', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Wardrobes', iconName: 'furniture', sortOrder: 3),
        SubcategoryModel(id: 'tables', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Tables', iconName: 'furniture', sortOrder: 4),
        SubcategoryModel(id: 'chairs', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Chairs', iconName: 'furniture', sortOrder: 5),
        SubcategoryModel(id: 'dining_sets', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Dining Sets', iconName: 'furniture', sortOrder: 6),
        SubcategoryModel(id: 'home_decor', categoryId: 'furniture_home_decor', moduleType: 'sell_buy', name: 'Home Decor', iconName: 'furniture', sortOrder: 7),

        // Electronics & Appliances
        SubcategoryModel(id: 'mobile_phones', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Mobile Phones', iconName: 'phone', sortOrder: 1),
        SubcategoryModel(id: 'tablets', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Tablets', iconName: 'phone', sortOrder: 2),
        SubcategoryModel(id: 'laptops', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Laptops', iconName: 'laptop', sortOrder: 3),
        SubcategoryModel(id: 'desktop_computers', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Desktop Computers', iconName: 'laptop', sortOrder: 4),
        SubcategoryModel(id: 'televisions', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Televisions', iconName: 'tv', sortOrder: 5),
        SubcategoryModel(id: 'refrigerators', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Refrigerators', iconName: 'tv', sortOrder: 6),
        SubcategoryModel(id: 'washing_machines', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Washing Machines', iconName: 'tv', sortOrder: 7),
        SubcategoryModel(id: 'air_conditioners', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Air Conditioners', iconName: 'tv', sortOrder: 8),
        SubcategoryModel(id: 'speakers_headphones', categoryId: 'electronics_appliances', moduleType: 'sell_buy', name: 'Speakers & Headphones', iconName: 'audio', sortOrder: 9),

        // Jobs
        SubcategoryModel(id: 'it_jobs', categoryId: 'jobs', moduleType: 'sell_buy', name: 'IT Jobs', iconName: 'job', sortOrder: 1),
        SubcategoryModel(id: 'sales_jobs', categoryId: 'jobs', moduleType: 'sell_buy', name: 'Sales Jobs', iconName: 'job', sortOrder: 2),
        SubcategoryModel(id: 'marketing_jobs', categoryId: 'jobs', moduleType: 'sell_buy', name: 'Marketing Jobs', iconName: 'job', sortOrder: 3),
        SubcategoryModel(id: 'work_from_home', categoryId: 'jobs', moduleType: 'sell_buy', name: 'Work From Home', iconName: 'job', sortOrder: 4),
      ];

  /// Seed all 3 Modules (Sell/Buy, Rental, Services) Taxonomy to Firebase Firestore
  Future<void> seedAllThreeModulesTaxonomy() async {
    try {
      // 1. Seed Sell/Buy to Firestore
      for (var cat in sellBuyCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap());
      }
      for (var subcat in sellBuySubcategories) {
        await _firestore.collection('subcategories').doc(subcat.id).set(subcat.toMap());
      }

      // 2. Seed Rental to Firestore
      for (var cat in rentalCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap());
      }

      // 3. Seed Services to Firestore
      for (var cat in servicesCategories) {
        await _firestore.collection('categories').doc(cat.id).set(cat.toMap());
      }
    } catch (e) {
      debugPrint('Three modules taxonomy seed notice: $e');
      rethrow;
    }
  }
}
