import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users collection
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      throw 'Failed to create user: $e';
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'Failed to get user data: $e';
    }
  }

  Future<void> updatePhoneVerificationStatus(String uid, bool verified) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'phoneVerified': verified,
      });
    } catch (e) {
      throw 'Failed to update phone verification status: $e';
    }
  }

  // Categories collection
  Future<List<Map<String, dynamic>>> getElectionCategories() async {
    try {
      final querySnapshot = await _firestore.collection('categories').get();
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      throw 'Failed to get election categories: $e';
    }
  }

  // Candidates collection
  Future<List<Map<String, dynamic>>> getCandidatesByCategory(String categoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('candidates')
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      throw 'Failed to get candidates: $e';
    }
  }

  // Votes collection
  Future<bool> hasUserVotedInCategory(String userId, String categoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('votes')
          .where('userId', isEqualTo: userId)
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Failed to check voting status: $e';
    }
  }

  Future<void> submitVote({
    required String userId,
    required String categoryId,
    required String candidateId,
    required String candidateName,
  }) async {
    try {
      // Check if user has already voted in this category
      final hasVoted = await hasUserVotedInCategory(userId, categoryId);
      if (hasVoted) {
        throw 'You have already voted in this category.';
      }

      // Submit the vote
      await _firestore.collection('votes').add({
        'userId': userId,
        'categoryId': categoryId,
        'candidateId': candidateId,
        'candidateName': candidateName,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Failed to submit vote: $e';
    }
  }

  // Results
  Stream<List<Map<String, dynamic>>> getVoteResults(String categoryId) {
    return _firestore
        .collection('votes')
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
      // Group votes by candidate
      final Map<String, Map<String, dynamic>> results = {};
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final candidateId = data['candidateId'] as String;
        final candidateName = data['candidateName'] as String;
        
        if (results.containsKey(candidateId)) {
          results[candidateId]!['votes'] = (results[candidateId]!['votes'] as int) + 1;
        } else {
          results[candidateId] = {
            'candidateId': candidateId,
            'candidateName': candidateName,
            'votes': 1,
          };
        }
      }
      
      // Convert to list and sort by votes
      final resultsList = results.values.toList();
      resultsList.sort((a, b) => (b['votes'] as int).compareTo(a['votes'] as int));
      
      return resultsList;
    });
  }

  Future<int> getTotalVotesInCategory(String categoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('votes')
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw 'Failed to get total votes: $e';
    }
  }
}
