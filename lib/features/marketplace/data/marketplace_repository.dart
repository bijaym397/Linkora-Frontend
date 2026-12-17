import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/listing_model.dart';

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepository(apiClient: ref.watch(apiClientProvider));
});

final marketplaceListingsProvider =
    FutureProvider.family<
      List<ListingModel>,
      ({String? category, String query})
    >((ref, filter) {
      return ref
          .watch(marketplaceRepositoryProvider)
          .getListings(category: filter.category, query: filter.query);
    });

class MarketplaceRepository {
  final ApiClient apiClient;

  MarketplaceRepository({required this.apiClient});

  Future<String> createListing(ListingModel listing) async {
    final price = listing.price;
    if (price == null || price < 0) {
      throw ArgumentError.value(
        price,
        'listing.price',
        'A non-negative price is required.',
      );
    }

    final data = _asMap(
      await apiClient.post(
        'items',
        body: {
          'title': listing.title,
          'description': listing.description,
          'category': listing.category,
          'price_cents': (price * 100).round(),
          'status': _apiStatus(listing.status),
        },
      ),
      'created listing',
    );
    final id = _stringValue(data['id']);
    if (id.isEmpty) {
      throw const FormatException(
        'The API response is missing the listing ID.',
      );
    }
    return id;
  }

  Future<ListingModel> updateListing(ListingModel listing) async {
    final updates = <String, Object?>{
      'title': listing.title,
      'description': listing.description,
      'category': listing.category,
      'status': _apiStatus(listing.status),
    };
    if (listing.price != null) {
      updates['price_cents'] = (listing.price! * 100).round();
    }
    final data = await apiClient.put(
      'items/${Uri.encodeComponent(listing.id)}',
      body: updates,
    );
    return ListingModel.fromApiMap(_asMap(data, 'updated listing'));
  }

  Future<void> deleteListing(String listingId) async {
    await apiClient.delete('items/${Uri.encodeComponent(listingId)}');
  }

  Future<List<ListingModel>> getListings({
    String? category,
    String query = '',
    int page = 1,
    int limit = 20,
  }) async {
    final filters = <String, String>{
      'status': 'available',
      'sort': 'newest',
      'page': '$page',
      'limit': '$limit',
    };
    if (category != null && category.isNotEmpty) filters['category'] = category;
    if (query.trim().isNotEmpty) filters['q'] = query.trim();

    final data = await apiClient.get(
      'items',
      query: filters,
      authenticated: false,
    );
    if (data is! List<Object?>) {
      throw const FormatException(
        'The API returned an invalid listings response.',
      );
    }
    return data
        .map((item) => ListingModel.fromApiMap(_asMap(item, 'listing')))
        .toList();
  }

  Future<ListingModel?> getListingById(String id) async {
    final data = await apiClient.get(
      'items/${Uri.encodeComponent(id)}',
      authenticated: false,
    );
    return ListingModel.fromApiMap(_asMap(data, 'listing'));
  }

  static String _apiStatus(String status) =>
      status == 'active' ? 'available' : status;

  static String _stringValue(Object? value) => value is String ? value : '';

  static Map<String, dynamic> _asMap(Object? value, String field) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('The API returned an invalid $field.');
  }
}
