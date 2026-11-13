import 'package:cloud_firestore/cloud_firestore.dart';

class SellProductModel {
  final String id;
  final String title;
  final String description;
  final double price; // Purchase price or starting service/rental rate
  final String categoryId;
  final String categoryName;
  final String subcategoryId;
  final String subcategoryName;
  final String condition; // 'New', 'Used', 'Refurbished' (for Sell/Buy)
  final String location;
  final List<String> imageUrls;
  final Map<String, dynamic> customFields; // Dynamic category fields (Brand, Model, Year, Fuel, Specs, etc.)
  
  // Module Specific Attributes
  final String moduleType; // 'sell_buy', 'rental', 'services'
  
  // Rental Specific Fields
  final String rentalPeriod; // 'per_hour', 'per_day', 'per_week', 'per_month'
  final double securityDeposit;
  final String rentalDuration;
  final String rentalTerms;
  
  // Service Specific Fields
  final String providerName;
  final String pricingType; // 'fixed', 'hourly', 'negotiable'
  final String serviceMode; // 'home', 'online', 'provider_location'
  final String contactPhone;
  final String availabilityHours;

  // Seller / Poster Metadata
  final String sellerId;
  final String sellerName;
  final String sellerEmail;
  final String status; // 'active', 'sold', 'rented', 'inactive'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SellProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.categoryName,
    required this.subcategoryId,
    required this.subcategoryName,
    this.condition = 'Used',
    required this.location,
    required this.imageUrls,
    this.customFields = const {},
    this.moduleType = 'sell_buy',
    this.rentalPeriod = 'per_day',
    this.securityDeposit = 0.0,
    this.rentalDuration = '',
    this.rentalTerms = '',
    this.providerName = '',
    this.pricingType = 'fixed',
    this.serviceMode = 'home',
    this.contactPhone = '',
    this.availabilityHours = '',
    required this.sellerId,
    required this.sellerName,
    required this.sellerEmail,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  factory SellProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SellProductModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      categoryId: data['categoryId'] ?? '',
      categoryName: data['categoryName'] ?? '',
      subcategoryId: data['subcategoryId'] ?? '',
      subcategoryName: data['subcategoryName'] ?? '',
      condition: data['condition'] ?? 'Used',
      location: data['location'] ?? 'Bengaluru',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      customFields: Map<String, dynamic>.from(data['customFields'] ?? {}),
      moduleType: data['moduleType'] ?? 'sell_buy',
      rentalPeriod: data['rentalPeriod'] ?? 'per_day',
      securityDeposit: (data['securityDeposit'] as num?)?.toDouble() ?? 0.0,
      rentalDuration: data['rentalDuration'] ?? '',
      rentalTerms: data['rentalTerms'] ?? '',
      providerName: data['providerName'] ?? data['sellerName'] ?? '',
      pricingType: data['pricingType'] ?? 'fixed',
      serviceMode: data['serviceMode'] ?? 'home',
      contactPhone: data['contactPhone'] ?? '',
      availabilityHours: data['availabilityHours'] ?? '',
      sellerId: data['sellerId'] ?? '',
      sellerName: data['sellerName'] ?? 'User',
      sellerEmail: data['sellerEmail'] ?? '',
      status: data['status'] ?? 'active',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'subcategoryId': subcategoryId,
      'subcategoryName': subcategoryName,
      'condition': condition,
      'location': location,
      'imageUrls': imageUrls,
      'customFields': customFields,
      'moduleType': moduleType,
      'rentalPeriod': rentalPeriod,
      'securityDeposit': securityDeposit,
      'rentalDuration': rentalDuration,
      'rentalTerms': rentalTerms,
      'providerName': providerName,
      'pricingType': pricingType,
      'serviceMode': serviceMode,
      'contactPhone': contactPhone,
      'availabilityHours': availabilityHours,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerEmail': sellerEmail,
      'status': status,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
