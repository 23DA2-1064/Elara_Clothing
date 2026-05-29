import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  Map<String, dynamic> toMap() {
    return {'product': product.toMap(), 'quantity': quantity};
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product.fromMap(map['product']),
      quantity: map['quantity'],
    );
  }
}

class CartManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _uid => _auth.currentUser?.uid;

  static CollectionReference get _cartCollection =>
      _firestore.collection('cart');

  static Stream<List<CartItem>> get cartStream {
    if (_uid == null) return const Stream.empty();
    return _cartCollection.where('userId', isEqualTo: _uid).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map((doc) => CartItem.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  static Future<void> addToCart(Product product) async {
    if (_uid == null) return;

    final String docId = '${_uid}_${product.id}';
    final doc = await _cartCollection.doc(docId).get();

    if (doc.exists) {
      final int currentQty = doc.get('quantity') as int;
      await _cartCollection.doc(docId).update({'quantity': currentQty + 1});
    } else {
      Map<String, dynamic> data = CartItem(product: product).toMap();
      data['userId'] = _uid;
      await _cartCollection.doc(docId).set(data);
    }
  }

  static Future<void> removeFromCart(String productId) async {
    if (_uid == null) return;
    final String docId = '${_uid}_$productId';
    await _cartCollection.doc(docId).delete();
  }

  static Future<void> updateQuantity(String productId, int delta) async {
    if (_uid == null) return;

    final String docId = '${_uid}_$productId';
    final doc = await _cartCollection.doc(docId).get();

    if (doc.exists) {
      final int currentQty = doc.get('quantity') as int;
      final int newQty = currentQty + delta;
      if (newQty <= 0) {
        await _cartCollection.doc(docId).delete();
      } else {
        await _cartCollection.doc(docId).update({'quantity': newQty});
      }
    }
  }

  static Future<void> clear() async {
    if (_uid == null) return;
    final snapshot = await _cartCollection
        .where('userId', isEqualTo: _uid)
        .get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
