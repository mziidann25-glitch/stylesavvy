class AppConstants {
  AppConstants._();

  static const String appName = 'StyleSavvy';
  static const String appTagline = 'Your Digital Wardrobe';

  // Image placeholder
  static const String placeholderImageUrl =
      'https://via.placeholder.com/400x400/F3E5F5/4A148C?text=StyleSavvy';

  // Fashion categories
  static const List<String> fashionCategories = [
    'All',
    'T-Shirt',
    'Shirt',
    'Jacket',
    'Dress',
    'Pants',
    'Shoes',
    'Bag',
    'Accessories',
  ];

  static const List<String> fashionCategoriesWithoutAll = [
    'T-Shirt',
    'Shirt',
    'Jacket',
    'Dress',
    'Pants',
    'Shoes',
    'Bag',
    'Accessories',
  ];

  // Fashion sizes
  static const List<String> fashionSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    'Free Size',
  ];
}