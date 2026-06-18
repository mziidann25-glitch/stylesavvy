import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';
import '../models/fashion_item_model.dart';
import '../../core/constants/firestore_collections.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService(this._firestore);

  // ── User ──────────────────────────────────────────────

  Future<void> createUser(AppUser user) async {
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .set(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .update(data);
  }

  Stream<AppUser?> userStream(String uid) {
    return _firestore
        .collection(FirestoreCollections.users)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }

  // ── Fashion Items ─────────────────────────────────────

  Future<void> createFashionItem(FashionItem item) async {
    final docRef = _firestore
        .collection(FirestoreCollections.fashionItems)
        .doc();
    final itemWithId = item.copyWith(id: docRef.id);
    await docRef.set({
      ...itemWithId.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<FashionItem?> getFashionItem(String itemId) async {
    final doc = await _firestore
        .collection(FirestoreCollections.fashionItems)
        .doc(itemId)
        .get();
    if (!doc.exists) return null;
    return FashionItem.fromFirestore(doc);
  }

  Stream<List<FashionItem>> fashionItemsStream(String ownerId) {
    return _firestore
        .collection(FirestoreCollections.fashionItems)
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FashionItem.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<FashionItem>> getFashionItems(String ownerId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.fashionItems)
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => FashionItem.fromFirestore(doc)).toList();
  }

  Future<void> updateFashionItem(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection(FirestoreCollections.fashionItems)
        .doc(itemId)
        .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> deleteFashionItem(String itemId) async {
    await _firestore
        .collection(FirestoreCollections.fashionItems)
        .doc(itemId)
        .delete();
  }

  Future<int> getFashionItemCount(String ownerId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.fashionItems)
        .where('ownerId', isEqualTo: ownerId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}
