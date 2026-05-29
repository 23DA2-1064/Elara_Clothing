import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/review_model.dart';

class ReviewManager {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference get _reviewsCollection => _firestore.collection('reviews');

  static Future<void> addReview(ReviewModel review) async {
    await _reviewsCollection.doc(review.id).set(review.toMap());
  }

  static Future<void> deleteReview(String reviewId) async {
    await _reviewsCollection.doc(reviewId).delete();
  }

  static Stream<List<ReviewModel>> get reviewsStream {
    return _reviewsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  static Stream<List<ReviewModel>> userReviewsStream(String userId) {
    return _reviewsCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final reviews = snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      // Sort in memory to avoid composite index requirement
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    });
  }

  static Future<String> getUserName() async {
    final user = _auth.currentUser;
    if (user == null) return 'Anonymous';
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return doc.data()?['name'] ?? 'Anonymous';
    }
    return 'Anonymous';
  }
}
