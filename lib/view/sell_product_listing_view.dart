import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/sp_helper.dart';
import '../models/category_models.dart';
import '../models/sell_product_model.dart';
import '../services/category_service.dart';
import '../services/sell_product_service.dart';

class SellProductListingView extends StatefulWidget {
  final String initialModuleType; // 'sell_buy', 'rental', 'services'

  const SellProductListingView({
    super.key,
    this.initialModuleType = 'sell_buy',
  });

  @override
  State<SellProductListingView> createState() => _SellProductListingViewState();
}

class _SellProductListingViewState extends State<SellProductListingView> {
  final _formKey = GlobalKey<FormState>();
  final CategoryService _categoryService = CategoryService();
  final SellProductService _productService = SellProductService();

  late String _selectedModuleType;
  CategoryModel? _selectedCategory;
  SubcategoryModel? _selectedSubcategory;

  // Common Fields
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController(text: 'Bengaluru, Karnataka');

  // Sell/Buy Specific
  String _selectedCondition = 'Used';

  // Rental Specific
  String _rentalPeriod = 'per_day';
  final _securityDepositController = TextEditingController(text: '0');
  final _rentalDurationController = TextEditingController(text: 'Minimum 1 day');
  final _rentalTermsController = TextEditingController(text: 'Valid ID proof required');

  // Services Specific
  final _providerNameController = TextEditingController(text: SPHelper.getFullName());
  String _pricingType = 'fixed';
  String _serviceMode = 'home';
  final _contactPhoneController = TextEditingController(text: '9876543210');
  final _availabilityHoursController = TextEditingController(text: '9:00 AM - 7:00 PM');

  // Category Specific Custom Fields
  final Map<String, String> _customFieldValues = {};

  // Image Placeholders
  final List<String> _sampleImageUrls = [
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=600&q=80',
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=600&q=80',
    'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=600&q=80',
  ];
  final List<String> _selectedImageUrls = [];

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedModuleType = widget.initialModuleType;
    if (_providerNameController.text.isEmpty) {
      _providerNameController.text = SPHelper.getFullName().isNotEmpty ? SPHelper.getFullName() : 'Linkora User';
    }
    _selectedImageUrls.add(_sampleImageUrls[0]);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _securityDepositController.dispose();
    _rentalDurationController.dispose();
    _rentalTermsController.dispose();
    _providerNameController.dispose();
    _contactPhoneController.dispose();
    _availabilityHoursController.dispose();
    super.dispose();
  }

  void _submitListing() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Main Category')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final double priceVal = double.tryParse(_priceController.text.trim()) ?? 0.0;
      final double depositVal = double.tryParse(_securityDepositController.text.trim()) ?? 0.0;

      final newListing = SellProductModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: priceVal,
        categoryId: _selectedCategory!.id,
        categoryName: _selectedCategory!.name,
        subcategoryId: _selectedSubcategory?.id ?? '',
        subcategoryName: _selectedSubcategory?.name ?? 'General',
        condition: _selectedCondition,
        location: _locationController.text.trim(),
        imageUrls: _selectedImageUrls.isNotEmpty ? _selectedImageUrls : [_sampleImageUrls[0]],
        customFields: _customFieldValues,
        moduleType: _selectedModuleType,
        rentalPeriod: _rentalPeriod,
        securityDeposit: depositVal,
        rentalDuration: _rentalDurationController.text.trim(),
        rentalTerms: _rentalTermsController.text.trim(),
        providerName: _providerNameController.text.trim(),
        pricingType: _pricingType,
        serviceMode: _serviceMode,
        contactPhone: _contactPhoneController.text.trim(),
        availabilityHours: _availabilityHoursController.text.trim(),
        sellerId: SPHelper.getUserID().isNotEmpty ? SPHelper.getUserID() : 'guest',
        sellerName: SPHelper.getFullName().isNotEmpty ? SPHelper.getFullName() : 'Linkora User',
        sellerEmail: SPHelper.getEmailID().isNotEmpty ? SPHelper.getEmailID() : 'user@linkora.com',
      );

      await _productService.createListing(newListing);

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF16A34A),
          content: Text('Listing "${_titleController.text.trim()}" published successfully!'),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating listing: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(_selectedModuleType),
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Module Selector
              _buildSectionHeader('1. Select Module'),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildModuleChip('sell_buy', 'Sell / Buy', Icons.shopping_bag_rounded),
                  const SizedBox(width: 8),
                  _buildModuleChip('rental', 'Rental', Icons.key_rounded),
                  const SizedBox(width: 8),
                  _buildModuleChip('services', 'Services', Icons.handyman_rounded),
                ],
              ),
              const SizedBox(height: 24),

              // 2. Select Main Category
              _buildSectionHeader('2. Select Category'),
              const SizedBox(height: 10),
              StreamBuilder<List<CategoryModel>>(
                stream: _categoryService.streamCategoriesByModule(_selectedModuleType),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final categories = snapshot.data!
                      .where((c) => c.id != 'all')
                      .toList();

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CategoryModel>(
                        isExpanded: true,
                        hint: const Text('Choose a Main Category', style: TextStyle(color: Color(0xFF94A3B8))),
                        value: _selectedCategory,
                        items: categories.map((cat) {
                          return DropdownMenuItem<CategoryModel>(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(cat.iconData, color: cat.badgeColor, size: 20),
                                const SizedBox(width: 12),
                                Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (cat) {
                          setState(() {
                            _selectedCategory = cat;
                            _selectedSubcategory = null;
                            _customFieldValues.clear();
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // 3. Select Subcategory
              if (_selectedCategory != null) ...[
                _buildSectionHeader('3. Select Subcategory'),
                const SizedBox(height: 10),
                StreamBuilder<List<SubcategoryModel>>(
                  stream: _categoryService.streamSubcategories(_selectedCategory!.id, _selectedModuleType),
                  builder: (context, subSnapshot) {
                    if (!subSnapshot.hasData || subSnapshot.data!.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('No specific subcategory available. You can continue below.', style: TextStyle(color: Color(0xFF64748B))),
                      );
                    }

                    final subcategories = subSnapshot.data!;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: subcategories.map((subcat) {
                        final isSel = _selectedSubcategory?.id == subcat.id;
                        return ChoiceChip(
                          label: Text(subcat.name),
                          avatar: Icon(subcat.iconData, size: 18, color: isSel ? Colors.white : AppColors.primaryBlue),
                          selected: isSel,
                          selectedColor: AppColors.primaryBlue,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : const Color(0xFF0F172A),
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedSubcategory = val ? subcat : null;
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],

              // 4. Module Specific Fields
              _buildSectionHeader('4. Listing Details'),
              const SizedBox(height: 14),

              // Common Title
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Color(0xFF0F172A)),
                decoration: _inputDecoration('Listing Title', 'e.g. Sony WH-1000XM4 / 2BHK Apartment'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 14),

              // Common Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                style: const TextStyle(color: Color(0xFF0F172A)),
                decoration: _inputDecoration('Description', 'Provide details, features, specifications...'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter description' : null,
              ),
              const SizedBox(height: 14),

              // Module Specific Fields (Sell/Buy vs Rental vs Services)
              if (_selectedModuleType == 'sell_buy') ...[
                // Price & Condition
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Price (₹)', 'e.g. 12000'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter price' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCondition,
                        decoration: _inputDecoration('Condition', ''),
                        items: ['New', 'Used', 'Refurbished'].map((cond) {
                          return DropdownMenuItem(value: cond, child: Text(cond));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCondition = val);
                        },
                      ),
                    ),
                  ],
                ),
              ] else if (_selectedModuleType == 'rental') ...[
                // Rental Price & Billing Period
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Rental Rate (₹)', 'e.g. 1500'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter rate' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _rentalPeriod,
                        decoration: _inputDecoration('Billing Period', ''),
                        items: const [
                          DropdownMenuItem(value: 'per_hour', child: Text('Per Hour')),
                          DropdownMenuItem(value: 'per_day', child: Text('Per Day')),
                          DropdownMenuItem(value: 'per_week', child: Text('Per Week')),
                          DropdownMenuItem(value: 'per_month', child: Text('Per Month')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _rentalPeriod = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _securityDepositController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Security Deposit (₹)', 'e.g. 5000'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _rentalDurationController,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Min Duration', 'e.g. Min 2 days'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _rentalTermsController,
                  style: const TextStyle(color: Color(0xFF0F172A)),
                  decoration: _inputDecoration('Rental Terms', 'e.g. Valid Govt ID, Deposit mandatory'),
                ),
              ] else if (_selectedModuleType == 'services') ...[
                // Service Provider & Pricing Type
                TextFormField(
                  controller: _providerNameController,
                  style: const TextStyle(color: Color(0xFF0F172A)),
                  decoration: _inputDecoration('Business / Provider Name', 'e.g. Fast Fix Plumbing'),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter provider name' : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Starting Price (₹)', 'e.g. 499'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter price' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _pricingType,
                        decoration: _inputDecoration('Pricing Type', ''),
                        items: const [
                          DropdownMenuItem(value: 'fixed', child: Text('Fixed Rate')),
                          DropdownMenuItem(value: 'hourly', child: Text('Hourly Rate')),
                          DropdownMenuItem(value: 'negotiable', child: Text('Negotiable')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _pricingType = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _serviceMode,
                        decoration: _inputDecoration('Service Mode', ''),
                        items: const [
                          DropdownMenuItem(value: 'home', child: Text('Home Service')),
                          DropdownMenuItem(value: 'online', child: Text('Online / Remote')),
                          DropdownMenuItem(value: 'provider_location', child: Text('At Provider Hub')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _serviceMode = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _contactPhoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Color(0xFF0F172A)),
                        decoration: _inputDecoration('Contact Phone', '9876543210'),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),

              // Location
              TextFormField(
                controller: _locationController,
                style: const TextStyle(color: Color(0xFF0F172A)),
                decoration: _inputDecoration('Location', 'City / Locality'),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter location' : null,
              ),
              const SizedBox(height: 24),

              // 5. Upload Product Images
              _buildSectionHeader('5. Upload Images'),
              const SizedBox(height: 10),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Add Image Button
                    GestureDetector(
                      onTap: () {
                        if (_selectedImageUrls.length < _sampleImageUrls.length) {
                          setState(() {
                            _selectedImageUrls.add(_sampleImageUrls[_selectedImageUrls.length]);
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sample image limit reached.')),
                          );
                        }
                      },
                      child: Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primaryBlue, width: 1.5),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_rounded, color: AppColors.primaryBlue, size: 28),
                            SizedBox(height: 4),
                            Text('Add Photo', style: TextStyle(color: AppColors.primaryBlue, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),

                    // Image Cards
                    ..._selectedImageUrls.map((url) {
                      return Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: 4,
                              top: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedImageUrls.remove(url);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isSubmitting ? null : _submitListing,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Publish ${_getAppBarTitle(_selectedModuleType)}',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Widget _buildModuleChip(String moduleType, String label, IconData icon) {
    final isSelected = _selectedModuleType == moduleType;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedModuleType = moduleType;
            _selectedCategory = null;
            _selectedSubcategory = null;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? AppColors.primaryBlue : const Color(0xFFCBD5E1)),
            boxShadow: isSelected
                ? [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
                : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : const Color(0xFF64748B), size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2)),
    );
  }

  String _getAppBarTitle(String module) {
    if (module == 'rental') return 'Post Rental Listing';
    if (module == 'services') return 'Post Service Offering';
    return 'Sell an Item';
  }
}
