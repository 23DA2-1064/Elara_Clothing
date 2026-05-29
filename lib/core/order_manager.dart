import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import 'cart_manager.dart';

class OrderManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _uid => _auth.currentUser?.uid;

  static CollectionReference get _ordersCollection =>
      _firestore.collection('orders');

  static Future<void> createOrder(
    List<CartItem> items,
    double totalAmount,
    String contactNumber,
  ) async {
    if (_uid == null) return;

    final docRef = _ordersCollection.doc();
    final order = OrderModel(
      id: docRef.id,
      userId: _uid!,
      items: items,
      totalAmount: totalAmount,
      createdAt: DateTime.now(),
      status: 'Processing',
      contactNumber: contactNumber,
    );

    await docRef.set(order.toMap());
    await CartManager.clear(); // Clear cart after order is placed
  }

  static Stream<List<OrderModel>> get orderHistoryStream {
    if (_uid == null) return const Stream.empty();
    return _ordersCollection
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      // Sort in memory to avoid needing a composite index in Firestore console
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  static Future<void> cancelOrder(String orderId) async {
    await _ordersCollection.doc(orderId).update({'status': 'Canceled'});
  }
}
