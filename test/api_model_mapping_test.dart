import 'package:flutter_test/flutter_test.dart';

import 'package:Linkora/features/auth/domain/user_model.dart';
import 'package:Linkora/features/marketplace/domain/listing_model.dart';

void main() {
  test('maps a server profile response to the mobile user model', () {
    final user = UserModel.fromApiMap({
      'id': 'user-id',
      'email': 'seller@example.com',
      'name': 'Seller',
      'bio': 'Local seller',
      'avatar_url': 'https://example.com/avatar.png',
      'created_at': '2026-01-02T03:04:05Z',
    });

    expect(user.id, 'user-id');
    expect(user.email, 'seller@example.com');
    expect(user.bio, 'Local seller');
    expect(user.avatarUrl, 'https://example.com/avatar.png');
    expect(user.phone, isEmpty);
    expect(user.createdAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
  });

  test('maps server item cents, availability, and creator fields', () {
    final listing = ListingModel.fromApiMap({
      'id': 'item-id',
      'title': 'Desk',
      'description': 'Wooden desk',
      'category': 'Home',
      'price_cents': 12550,
      'status': 'available',
      'created_at': '2026-01-02T03:04:05Z',
      'updated_at': '2026-01-02T03:04:05Z',
      'creator': {
        'id': 'seller-id',
        'name': 'Seller',
        'avatar_url': 'https://example.com/avatar.png',
      },
    });

    expect(listing.id, 'item-id');
    expect(listing.price, 125.5);
    expect(listing.status, 'active');
    expect(listing.publisherId, 'seller-id');
    expect(listing.publisherName, 'Seller');
    expect(listing.images, isEmpty);
    expect(listing.location, isEmpty);
  });
}
