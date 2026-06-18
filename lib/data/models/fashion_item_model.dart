import 'package:cloud_firestore/cloud_firestore.dart';

class FashionItem {
  final String id;
  final String ownerId;
  final String name;
  final String category;
  final String brand;
  final String color;
  final String size;
  final double price;
  final String description;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FashionItem({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.category,
    required this.brand,
    required this.color,
    required this.size,
    required this.price,
    required this.description,
    this.imageUrl = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory FashionItem.fromMap(Map<String, dynamic> map, String docId) {
    return FashionItem(
      id: docId,
      ownerId: map['ownerId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      color: map['color'] as String? ?? '',
      size: map['size'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory FashionItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FashionItem.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'category': category,
      'brand': brand,
      'color': color,
      'size': size,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toMapForUpdate() {
    return {
      'name': name,
      'category': category,
      'brand': brand,
      'color': color,
      'size': size,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  FashionItem copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? category,
    String? brand,
    String? color,
    String? size,
    double? price,
    String? description,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FashionItem(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      color: color ?? this.color,
      size: size ?? this.size,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'FashionItem(id: $id, name: $name, category: $category)';
  }
}
