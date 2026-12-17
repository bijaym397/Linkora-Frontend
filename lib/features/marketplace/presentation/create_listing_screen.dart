import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/marketplace_repository.dart';
import '../domain/listing_model.dart';

class CreateListingScreen extends ConsumerStatefulWidget {
  final String initialCategory;

  const CreateListingScreen({super.key, required this.initialCategory});

  @override
  ConsumerState<CreateListingScreen> createState() =>
      _CreateListingScreenState();
}

class _CreateListingScreenState extends ConsumerState<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _category;
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final user = ref.read(authControllerProvider).value;
        if (user == null) throw Exception('User not authenticated');

        final listing = ListingModel(
          id: '',
          publisherId: user.id,
          publisherName: user.name,
          publisherAvatar: user.avatarUrl,
          category: _category,
          subcategory: '',
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.tryParse(_priceController.text.trim()),
          pricingType: '',
          condition: '',
          location: const {},
          images: const [],
          status: 'active',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await ref.read(marketplaceRepositoryProvider).createListing(listing);
        ref.invalidate(
          marketplaceListingsProvider((category: null, query: '')),
        );
        ref.invalidate(
          marketplaceListingsProvider((category: _category, query: '')),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Listing published successfully!')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Post $_category Listing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'The current server saves the category, title, description, and price. '
                'Photos, location, subcategories, and salary details are not supported yet.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Listing Title'),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (val) => val == null || val.isEmpty
                    ? 'Please enter description'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Price (\$)'),
                validator: (value) {
                  final price = double.tryParse(value?.trim() ?? '');
                  return price == null || price < 0
                      ? 'Enter a valid non-negative price'
                      : null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Publish Listing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
