class AppConstants {
  static const List<String> mainCategories = [
    'Buy & Sell',
    'Services',
    'Jobs',
    'Rental',
  ];

  static const Map<String, List<String>> subCategories = {
    'Buy & Sell': [
      'Mobile Phones',
      'Electronics',
      'Furniture',
      'Vehicles',
      'Clothing',
      'Home Appliances',
      'Books',
      'Other',
    ],
    'Services': [
      'Electrician',
      'Plumber',
      'Home Cleaning',
      'Photography',
      'Graphic Design',
      'Web Development',
      'Delivery',
      'Other Service',
    ],
    'Jobs': [
      'Full-time',
      'Part-time',
      'Contract',
      'Freelance',
      'Remote',
    ],
    'Rental': [
      'Houses & Apartments',
      'Rooms & PG',
      'Cars & Bikes',
      'Furniture',
      'Electronics',
      'Cameras',
      'Tools & Equipment',
      'Event Equipment',
    ],
  };

  static const List<String> conditions = [
    'New',
    'Used - Like New',
    'Used - Good',
    'Used - Fair',
  ];

  static const List<String> pricingTypes = [
    'Fixed Price',
    'Hourly',
    'Daily',
    'Weekly',
    'Monthly',
    'Negotiable',
  ];

  static const List<String> jobTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Freelance',
  ];

  static const List<String> countries = [
    'United States',
    'India',
    'Canada',
    'United Kingdom',
    'Australia',
  ];
}
