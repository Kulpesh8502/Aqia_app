import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/interview_feedback.dart';
import '../models/progress_data.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Save user data
  Future<void> saveUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }
  
  // Get user data
  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }
  
  // Update user data
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }
  
  // Save interview feedback
  Future<void> saveFeedback(String userId, InterviewFeedback feedback) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('feedbacks')
        .add(feedback.toMap());
  }
  
  // Get user feedbacks
  Stream<List<InterviewFeedback>> getFeedbacks(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('feedbacks')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => InterviewFeedback.fromMap(doc.data()))
          .toList();
    });
  }
  
  // Save progress data
  Future<void> saveProgress(String userId, ProgressData progress) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .add(progress.toMap());
  }
  
  // Get progress data
  Stream<List<ProgressData>> getProgress(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('progress')
        .orderBy('date', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProgressData.fromMap(doc.data()))
          .toList();
    });
  }
  
  // Get last 5 sessions
  Future<List<InterviewFeedback>> getLast5Sessions(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('feedbacks')
        .orderBy('timestamp', descending: true)
        .limit(5)
        .get();
    
    return snapshot.docs
        .map((doc) => InterviewFeedback.fromMap(doc.data()))
        .toList();
  }
}

