import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mitra/features/auth/data/models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _usersCollection = 'users';

  /// Save or update user in Firestore
  Future<void> saveUser(UserModel user) async {
    try {
      final userRef = _firestore.collection(_usersCollection).doc(user.uid);

      // Check if user already exists
      final docSnapshot = await userRef.get();

      if (docSnapshot.exists) {
        // Update existing user with new login timestamp
        final existingUser = UserModel.fromMap(docSnapshot.data()!);
        final updatedUser = existingUser.copyWithNewLogin();
        await userRef.update(updatedUser.toMap());
      } else {
        // Create new user
        await userRef.set(user.toMap());
      }
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  /// Get user from Firestore by UID
  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(uid).get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Delete user from Firestore
  Future<void> deleteUser(String uid) async {
    try {
      await _firestore.collection(_usersCollection).doc(uid).delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  /// Update user profile data
  Future<void> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['displayName'] = displayName;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty) {
        await _firestore.collection(_usersCollection).doc(uid).update(updates);
      }
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }
}
