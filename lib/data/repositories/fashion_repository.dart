import 'dart:io';
import '../models/fashion_item_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../../core/utils/error_handler.dart';

class FashionRepository {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  FashionRepository(this._firestoreService, this._storageService);

  Stream<List<FashionItem>> watchFashionItems(String ownerId) {
    return _firestoreService.fashionItemsStream(ownerId);
  }

  Future<List<FashionItem>> getFashionItems(String ownerId) async {
    try {
      return await _firestoreService.getFashionItems(ownerId);
    } catch (e) {
      throw ErrorHandler.handleFirestoreError(e as Exception);
    }
  }

  Future<FashionItem?> getFashionItem(String itemId) async {
    try {
      return await _firestoreService.getFashionItem(itemId);
    } catch (e) {
      throw ErrorHandler.handleFirestoreError(e as Exception);
    }
  }

  Future<void> addFashionItem({
    required String ownerId,
    required String name,
    required String category,
    required String brand,
    required String color,
    required String size,
    required double price,
    required String description,
    String imageUrl = '',
    File? imageFile,
  }) async {
    try {
      String finalImageUrl = imageUrl;

      if (imageFile != null) {
        finalImageUrl = await _storageService.uploadFashionImage(
          userId: ownerId,
          imageFile: imageFile,
        );
      }

      final item = FashionItem(
        id: '',
        ownerId: ownerId,
        name: name,
        category: category,
        brand: brand,
        color: color,
        size: size,
        price: price,
        description: description,
        imageUrl: finalImageUrl,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestoreService.createFashionItem(item);
    } catch (e) {
      throw 'Failed to add item. Please try again.';
    }
  }

  Future<void> updateFashionItem({
    required String itemId,
    required String ownerId,
    required String name,
    required String category,
    required String brand,
    required String color,
    required String size,
    required double price,
    required String description,
    String imageUrl = '',
    File? imageFile,
    String? oldImageUrl,
  }) async {
    try {
      String finalImageUrl = imageUrl;

      if (imageFile != null) {
        finalImageUrl = await _storageService.uploadFashionImage(
          userId: ownerId,
          imageFile: imageFile,
        );
        if (oldImageUrl != null && oldImageUrl.isNotEmpty) {
          await _storageService.deleteImage(oldImageUrl);
        }
      }

      await _firestoreService.updateFashionItem(itemId, {
        'name': name,
        'category': category,
        'brand': brand,
        'color': color,
        'size': size,
        'price': price,
        'description': description,
        'imageUrl': finalImageUrl,
      });
    } catch (e) {
      throw 'Failed to update item. Please try again.';
    }
  }

  Future<void> deleteFashionItem(String itemId, {String? imageUrl}) async {
    try {
      await _firestoreService.deleteFashionItem(itemId);
      if (imageUrl != null && imageUrl.isNotEmpty) {
        await _storageService.deleteImage(imageUrl);
      }
    } catch (e) {
      throw 'Failed to delete item. Please try again.';
    }
  }

  Future<int> getFashionItemCount(String ownerId) async {
    try {
      return await _firestoreService.getFashionItemCount(ownerId);
    } catch (e) {
      return 0;
    }
  }
}