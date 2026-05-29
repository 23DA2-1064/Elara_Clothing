import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_data_models.dart';

class UserDataManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String get _uid => _auth.currentUser?.uid ?? '';

  // --- Profile Management ---

  static Stream<DocumentSnapshot> get userStream =>
      _firestore.collection('users').doc(_uid).snapshots();

  static Future<void> updateUserName(String newName) async {
    if (_uid.isEmpty) return;
    await _firestore.collection('users').doc(_uid).update({'name': newName});
  }

  static Future<void> updatePassword(String newPassword) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    }
  }

  // --- Address Management ---

  static Stream<List<AddressModel>> get addressesStream => _firestore
      .collection('users')
      .doc(_uid)
      .collection('addresses')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => AddressModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList());

  static Future<void> addAddress(AddressModel address) async {
    if (_uid.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .add(address.toMap());
  }

  static Future<void> deleteAddress(String addressId) async {
    if (_uid.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  // --- Payment Method Management ---

  static Stream<List<PaymentCardModel>> get cardsStream => _firestore
      .collection('users')
      .doc(_uid)
      .collection('payment_methods')
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => PaymentCardModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList());

  static Future<void> addCard(PaymentCardModel card) async {
    if (_uid.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('payment_methods')
        .add(card.toMap());
  }

  static Future<void> deleteCard(String cardId) async {
    if (_uid.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('payment_methods')
        .doc(cardId)
        .delete();
  }

  // --- Settings ---
  
  static Future<void> updateNotificationSetting(String key, bool value) async {
     if (_uid.isEmpty) return;
    await _firestore.collection('users').doc(_uid).set({
      'settings': {key: value}
    }, SetOptions(merge: true));
  }
}
