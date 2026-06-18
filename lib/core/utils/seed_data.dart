import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/firestore_collections.dart';

class SeedData {
  SeedData._();

  static Future<void> seedFashionItems({
    required String ownerId,
    required FirebaseFirestore firestore,
  }) async {
    final items = [
      {
        'ownerId': ownerId,
        'name': 'Classic White T-Shirt',
        'category': 'T-Shirt',
        'brand': 'Uniqlo',
        'color': 'White',
        'size': 'M',
        'price': 199000.0,
        'description':
            'A timeless white t-shirt made from 100% premium cotton. Perfect for casual everyday wear and easy to pair with anything.',
        'imageUrl':
            'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Navy Slim Fit Shirt',
        'category': 'Shirt',
        'brand': 'H&M',
        'color': 'Navy Blue',
        'size': 'L',
        'price': 349000.0,
        'description':
            'A slim-fit navy shirt perfect for both casual and semi-formal occasions. Features a modern cut and breathable fabric.',
        'imageUrl':
            'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Black Leather Jacket',
        'category': 'Jacket',
        'brand': 'Zara',
        'color': 'Black',
        'size': 'M',
        'price': 1299000.0,
        'description':
            'A stylish black leather jacket that adds an edgy touch to any outfit. Made from high-quality faux leather with a smooth finish.',
        'imageUrl':
            'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Floral Midi Dress',
        'category': 'Dress',
        'brand': 'Cotton On',
        'color': 'Multicolor',
        'size': 'S',
        'price': 479000.0,
        'description':
            'A beautiful floral midi dress perfect for spring and summer. The lightweight fabric keeps you comfortable all day long.',
        'imageUrl':
            'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Slim Chino Pants',
        'category': 'Pants',
        'brand': 'Uniqlo',
        'color': 'Khaki',
        'size': 'M',
        'price': 499000.0,
        'description':
            'Classic slim-fit chino pants in a versatile khaki color. Great for both casual and smart-casual looks.',
        'imageUrl':
            'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'White Sneakers',
        'category': 'Shoes',
        'brand': 'Nike',
        'color': 'White',
        'size': 'L',
        'price': 1099000.0,
        'description':
            'Clean white sneakers that go with almost any outfit. Lightweight design with excellent cushioning for all-day comfort.',
        'imageUrl':
            'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Tote Canvas Bag',
        'category': 'Bag',
        'brand': 'Baggu',
        'color': 'Beige',
        'size': 'Free Size',
        'price': 329000.0,
        'description':
            'A spacious and durable canvas tote bag. Perfect for daily use, shopping, or a casual day out.',
        'imageUrl':
            'https://images.unsplash.com/photo-1591348278863-a8fb3887e2aa?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Silver Chain Necklace',
        'category': 'Accessories',
        'brand': 'Lovisa',
        'color': 'Silver',
        'size': 'Free Size',
        'price': 189000.0,
        'description':
            'A delicate silver chain necklace that adds a touch of elegance to any outfit. Suitable for everyday wear.',
        'imageUrl':
            'https://images.unsplash.com/photo-1599643478518-a784e5dc4c8f?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Denim Jacket',
        'category': 'Jacket',
        'brand': 'Levi\'s',
        'color': 'Light Blue',
        'size': 'L',
        'price': 899000.0,
        'description':
            'A classic denim jacket that never goes out of style. Versatile enough to layer over almost any outfit.',
        'imageUrl':
            'https://images.unsplash.com/photo-1495105787522-5334e3ffa0ef?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'ownerId': ownerId,
        'name': 'Black Jogger Pants',
        'category': 'Pants',
        'brand': 'Nike',
        'color': 'Black',
        'size': 'M',
        'price': 599000.0,
        'description':
            'Comfortable black jogger pants with a tapered fit. Made from soft fleece material, perfect for lounging or light workouts.',
        'imageUrl':
            'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=400',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    ];

    final batch = firestore.batch();
    for (final item in items) {
      final docRef = firestore
          .collection(FirestoreCollections.fashionItems)
          .doc();
      batch.set(docRef, {...item, 'id': docRef.id});
    }
    await batch.commit();
  }
}