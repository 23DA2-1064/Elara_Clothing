import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class WishlistManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _uid => _auth.currentUser?.uid;

  static CollectionReference get _wishlistCollection =>
      _firestore.collection('wishlist');

  static Stream<List<Product>> get wishlistStream {
    if (_uid == null) return const Stream.empty();
    return _wishlistCollection.where('userId', isEqualTo: _uid).snapshots().map(
      (snapshot) {
        return snapshot.docs
            .map((doc) => Product.fromMap(doc.data() as Map<String, dynamic>))
            .toList();
      },
    );
  }

  static Future<void> toggle(Product product) async {
    if (_uid == null) return;

    final String docId = '${_uid}_${product.id}';
    final doc = await _wishlistCollection.doc(docId).get();

    if (doc.exists) {
      await _wishlistCollection.doc(docId).delete();
    } else {
      Map<String, dynamic> data = product.toMap();
      data['userId'] = _uid;
      await _wishlistCollection.doc(docId).set(data);
    }
  }

  static Future<bool> isFavorite(String productId) async {
    if (_uid == null) return false;
    final String docId = '${_uid}_$productId';
    final doc = await _wishlistCollection.doc(docId).get();
    return doc.exists;
  }
}
