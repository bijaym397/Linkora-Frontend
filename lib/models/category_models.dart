import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Configuration for dynamic category-specific form fields
class CategoryFieldConfig {
  final String key;
  final String label;
  final String type; // 'text', 'number', 'dropdown'
  final bool isRequired;
  final List<String> options;

  CategoryFieldConfig({
    required this.key,
    required this.label,
    this.type = 'text',
    this.isRequired = false,
    this.options = const [],
  });

  Map<String, dynamic> toMap() => {
        'key': key,
        'label': label,
        'type': type,
        'isRequired': isRequired,
        'options': options,
      };

  factory CategoryFieldConfig.fromMap(Map<String, dynamic> map) =>
      CategoryFieldConfig(
        key: map['key'] ?? '',
        label: map['label'] ?? '',
        type: map['type'] ?? 'text',
        isRequired: map['isRequired'] ?? false,
        options: List<String>.from(map['options'] ?? []),
      );
}

/// Category Model supporting 4 Independent Modules: 'sell', 'buy', 'rental', 'services'
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String iconName;
  final String colorHex;
  final String imageUrl;
  final String? parentId;
  final String moduleType; // 'sell', 'buy', 'rental', 'services'
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CategoryFieldConfig> fields;

  CategoryModel({
    required this.id,
    required this.name,
    String? slug,
    this.description = '',
    required this.iconName,
    required this.colorHex,
    this.imageUrl = '',
    this.parentId,
    this.moduleType = 'sell',
    this.isActive = true,
    int? sortOrder,
    int? order,
    this.createdAt,
    this.updatedAt,
    this.fields = const [],
  })  : slug = slug ?? id.toLowerCase().replaceAll(' ', '_'),
        sortOrder = sortOrder ?? order ?? 0;

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawFields = data['fields'] as List<dynamic>? ?? [];

    String rawModule = data['moduleType'] ?? 'sell';
    if (rawModule == 'sell_buy') rawModule = 'sell';

    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? data['title'] ?? 'Category',
      slug: data['slug'] ?? doc.id,
      description: data['description'] ?? '',
      iconName: data['icon'] ?? data['iconName'] ?? 'category',
      colorHex: data['color'] ?? data['colorHex'] ?? '#3B82F6',
      imageUrl: data['image'] ?? data['imageUrl'] ?? '',
      parentId: data['parentId'],
      moduleType: rawModule,
      isActive: data['isActive'] ?? true,
      sortOrder: data['sortOrder'] ?? data['order'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      fields: rawFields
          .map((f) => CategoryFieldConfig.fromMap(Map<String, dynamic>.from(f)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'icon': iconName,
      'color': colorHex,
      'image': imageUrl,
      'parentId': parentId,
      'moduleType': moduleType,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'order': sortOrder,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'fields': fields.map((f) => f.toMap()).toList(),
    };
  }

  /// Maps string icon names to Flutter IconData
  IconData get iconData {
    final lc = iconName.toLowerCase();
    if (lc == 'all' || lc == 'grid_view') return Icons.grid_view_rounded;
    if (lc.contains('car') || lc.contains('vehicle') || lc.contains('automobile')) return Icons.directions_car_rounded;
    if (lc.contains('bike') || lc.contains('scooter')) return Icons.two_wheeler_rounded;
    if (lc.contains('prop') || lc.contains('house') || lc.contains('real_estate') || lc.contains('residen') || lc.contains('commer')) return Icons.home_work_rounded;
    if (lc.contains('furnit') || lc.contains('chair') || lc.contains('table') || lc.contains('sofa')) return Icons.chair_rounded;
    if (lc.contains('tv') || lc.contains('electron') || lc.contains('appliance')) return Icons.tv_rounded;
    if (lc.contains('fashion') || lc.contains('cloth') || lc.contains('wear') || lc.contains('saree')) return Icons.checkroom_rounded;
    if (lc.contains('jewel') || lc.contains('gold') || lc.contains('diamond') || lc.contains('silver')) return Icons.diamond_rounded;
    if (lc.contains('kitchen') || lc.contains('cook') || lc.contains('utensil')) return Icons.kitchen_rounded;
    if (lc.contains('comput') || lc.contains('laptop') || lc.contains('desktop')) return Icons.laptop_mac_rounded;
    if (lc.contains('sport') || lc.contains('fit') || lc.contains('gym')) return Icons.sports_basketball_rounded;
    if (lc.contains('book') || lc.contains('educat') || lc.contains('exam')) return Icons.menu_book_rounded;
    if (lc.contains('baby') || lc.contains('kid') || lc.contains('child') || lc.contains('toy')) return Icons.child_care_rounded;
    if (lc.contains('music') || lc.contains('instrument') || lc.contains('piano') || lc.contains('guitar')) return Icons.music_note_rounded;
    if (lc.contains('pet') || lc.contains('dog') || lc.contains('cat') || lc.contains('bird') || lc.contains('fish')) return Icons.pets_rounded;
    if (lc.contains('tool') || lc.contains('machin') || lc.contains('repair') || lc.contains('power')) return Icons.build_rounded;
    if (lc.contains('agri') || lc.contains('farm') || lc.contains('seed') || lc.contains('tractor')) return Icons.agriculture_rounded;
    if (lc.contains('office') || lc.contains('busin') || lc.contains('equipment')) return Icons.business_center_rounded;
    if (lc.contains('beaut') || lc.contains('care') || lc.contains('makeup') || lc.contains('salon')) return Icons.brush_rounded;
    if (lc.contains('toy') || lc.contains('game') || lc.contains('board')) return Icons.sports_esports_rounded;
    if (lc.contains('art') || lc.contains('craft') || lc.contains('collect') || lc.contains('paint')) return Icons.palette_rounded;
    if (lc.contains('build') || lc.contains('construct') || lc.contains('cement') || lc.contains('brick')) return Icons.handyman_rounded;
    if (lc.contains('travel') || lc.contains('luggage') || lc.contains('bag') || lc.contains('suitcase')) return Icons.luggage_rounded;
    if (lc.contains('food') || lc.contains('grocer') || lc.contains('cater') || lc.contains('spice')) return Icons.shopping_cart_rounded;
    if (lc.contains('mobile') || lc.contains('phone') || lc.contains('charger') || lc.contains('accessori')) return Icons.smartphone_rounded;
    if (lc.contains('light') || lc.contains('electr') || lc.contains('fan') || lc.contains('inverter')) return Icons.lightbulb_rounded;
    if (lc.contains('rent') || lc.contains('lease')) return Icons.key_rounded;
    if (lc.contains('clean')) return Icons.cleaning_services_rounded;
    if (lc.contains('paint')) return Icons.format_paint_rounded;
    if (lc.contains('plumb')) return Icons.plumbing_rounded;
    if (lc.contains('health') || lc.contains('well')) return Icons.health_and_safety_rounded;
    if (lc.contains('it') || lc.contains('code') || lc.contains('web') || lc.contains('software')) return Icons.code_rounded;
    if (lc.contains('photo') || lc.contains('video') || lc.contains('camera')) return Icons.photo_camera_rounded;
    if (lc.contains('event') || lc.contains('party') || lc.contains('wedding')) return Icons.event_rounded;
    if (lc.contains('transport') || lc.contains('logist') || lc.contains('mover')) return Icons.local_shipping_rounded;
    if (lc.contains('legal') || lc.contains('finan') || lc.contains('tax')) return Icons.account_balance_rounded;
    if (lc.contains('garden') || lc.contains('landsc')) return Icons.park_rounded;
    return Icons.category_rounded;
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

/// Subcategory Model referencing parent category via parentId/categoryId and moduleType
class SubcategoryModel {
  final String id;
  final String categoryId;
  final String moduleType; // 'sell', 'buy', 'rental', 'services'
  final String name;
  final String slug;
  final String description;
  final String iconName;
  final String imageUrl;
  final bool isActive;
  final int sortOrder;

  SubcategoryModel({
    required this.id,
    required this.categoryId,
    this.moduleType = 'sell',
    required this.name,
    String? slug,
    this.description = '',
    required this.iconName,
    this.imageUrl = '',
    this.isActive = true,
    int? sortOrder,
    int? order,
  })  : slug = slug ?? id.toLowerCase().replaceAll(' ', '_'),
        sortOrder = sortOrder ?? order ?? 0;

  factory SubcategoryModel.fromFirestore(
      DocumentSnapshot doc, [
      String? fallbackCategoryId,
    ]) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    String rawModule = data['moduleType'] ?? 'sell';
    if (rawModule == 'sell_buy') rawModule = 'sell';

    return SubcategoryModel(
      id: doc.id,
      categoryId: data['categoryId'] ?? data['parentId'] ?? fallbackCategoryId ?? '',
      moduleType: rawModule,
      name: data['name'] ?? 'Subcategory',
      slug: data['slug'] ?? doc.id,
      description: data['description'] ?? '',
      iconName: data['icon'] ?? data['iconName'] ?? 'grid_view',
      imageUrl: data['image'] ?? data['imageUrl'] ?? '',
      isActive: data['isActive'] ?? true,
      sortOrder: data['sortOrder'] ?? data['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'parentId': categoryId,
      'moduleType': moduleType,
      'name': name,
      'slug': slug,
      'description': description,
      'icon': iconName,
      'image': imageUrl,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'order': sortOrder,
    };
  }

  IconData get iconData {
    final lc = (iconName.isEmpty ? name : iconName).toLowerCase();
    if (lc.contains('laptop') || lc.contains('computer') || lc.contains('desktop')) return Icons.laptop_mac_rounded;
    if (lc.contains('phone') || lc.contains('mobile') || lc.contains('iphone') || lc.contains('tablet')) return Icons.smartphone_rounded;
    if (lc.contains('audio') || lc.contains('headphone') || lc.contains('speaker')) return Icons.headphones_rounded;
    if (lc.contains('car') || lc.contains('vehicle') || lc.contains('hatchback') || lc.contains('sedan') || lc.contains('suv')) return Icons.directions_car_rounded;
    if (lc.contains('bike') || lc.contains('scooter') || lc.contains('cycle')) return Icons.two_wheeler_rounded;
    if (lc.contains('flat') || lc.contains('house') || lc.contains('apartment') || lc.contains('villa') || lc.contains('plot') || lc.contains('room')) return Icons.house_rounded;
    if (lc.contains('job') || lc.contains('software') || lc.contains('work') || lc.contains('tutor')) return Icons.work_rounded;
    if (lc.contains('tool') || lc.contains('machinery') || lc.contains('repair') || lc.contains('plumb')) return Icons.build_rounded;
    if (lc.contains('shirt') || lc.contains('cloth') || lc.contains('fashion') || lc.contains('shoe') || lc.contains('saree')) return Icons.checkroom_rounded;
    if (lc.contains('jewel') || lc.contains('gold') || lc.contains('ring') || lc.contains('diamond')) return Icons.diamond_rounded;
    if (lc.contains('furniture') || lc.contains('sofa') || lc.contains('bed') || lc.contains('table')) return Icons.chair_rounded;
    if (lc.contains('pet') || lc.contains('dog') || lc.contains('cat') || lc.contains('bird') || lc.contains('fish')) return Icons.pets_rounded;
    if (lc.contains('book') || lc.contains('sport') || lc.contains('toy') || lc.contains('game')) return Icons.sports_basketball_rounded;
    if (lc.contains('food') || lc.contains('grocery') || lc.contains('spice')) return Icons.shopping_cart_rounded;
    if (lc.contains('beauty') || lc.contains('care') || lc.contains('makeup')) return Icons.brush_rounded;
    if (lc.contains('baby') || lc.contains('kid')) return Icons.child_care_rounded;
    return Icons.subdirectory_arrow_right_rounded;
  }
}
