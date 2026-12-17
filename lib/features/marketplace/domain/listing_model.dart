class ListingModel {
  final String id;
  final String publisherId;
  final String publisherName;
  final String publisherAvatar;
  final String category; // 'Buy & Sell', 'Services', 'Jobs', 'Rental'
  final String subcategory;
  final String title;
  final String description;
  final double? price;
  final String? salaryRange;
  final String pricingType; // 'Fixed', 'Hourly', 'Daily', 'Monthly', etc.
  final String condition; // 'New', 'Used', 'Full-time', etc.
  final Map<String, String> location; // country, state, city, locality
  final List<String> images;
  final String status; // 'active', 'sold', 'rented', 'unavailable'
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>
  attributes; // extra fields like experience, security deposit, company
  final bool isFeatured;

  ListingModel({
    required this.id,
    required this.publisherId,
    required this.publisherName,
    required this.publisherAvatar,
    required this.category,
    required this.subcategory,
    required this.title,
    required this.description,
    this.price,
    this.salaryRange,
    required this.pricingType,
    required this.condition,
    required this.location,
    required this.images,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.attributes = const {},
    this.isFeatured = false,
  });

  factory ListingModel.fromApiMap(Map<String, dynamic> map) {
    final creator = map['creator'] is Map<String, dynamic>
        ? map['creator'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final priceCents = map['price_cents'];
    return ListingModel(
      id: _stringValue(map['id']),
      publisherId: _stringValue(creator['id']),
      publisherName: _stringValue(creator['name']),
      publisherAvatar: _stringValue(creator['avatar_url']),
      category: _stringValue(map['category']),
      subcategory: '',
      title: _stringValue(map['title']),
      description: _stringValue(map['description']),
      price: priceCents is num ? priceCents.toDouble() / 100 : null,
      pricingType: '',
      condition: '',
      location: const {},
      images: const [],
      status: map['status'] == 'available'
          ? 'active'
          : _stringValue(map['status'], fallback: 'active'),
      createdAt: _dateValue(map['created_at']),
      updatedAt: _dateValue(map['updated_at']),
    );
  }

  ListingModel copyWith({
    String? title,
    String? description,
    double? price,
    String? salaryRange,
    String? pricingType,
    String? condition,
    Map<String, String>? location,
    List<String>? images,
    String? status,
    Map<String, dynamic>? attributes,
    bool? isFeatured,
  }) {
    return ListingModel(
      id: id,
      publisherId: publisherId,
      publisherName: publisherName,
      publisherAvatar: publisherAvatar,
      category: category,
      subcategory: subcategory,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      salaryRange: salaryRange ?? this.salaryRange,
      pricingType: pricingType ?? this.pricingType,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      images: images ?? this.images,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      attributes: attributes ?? this.attributes,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  static String _stringValue(Object? value, {String fallback = ''}) =>
      value is String ? value : fallback;

  static DateTime _dateValue(Object? value) => value is String
      ? DateTime.tryParse(value) ?? DateTime.now()
      : DateTime.now();
}
