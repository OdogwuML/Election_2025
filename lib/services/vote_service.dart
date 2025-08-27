import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vote_model.dart';

class VoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _votesCollection => _firestore.collection('votes');
  CollectionReference get _voteResultsCollection => _firestore.collection('vote_results');

  // Submit a vote to Firestore
  Future<bool> submitVote(VoteModel vote) async {
    try {
      // Check if user has already voted in this category
      final existingVote = await _votesCollection
          .where('userId', isEqualTo: vote.userId)
          .where('categoryId', isEqualTo: vote.categoryId)
          .get();

      if (existingVote.docs.isNotEmpty) {
        throw 'You have already voted in this election category';
      }

      // Submit the vote
      await _votesCollection.doc(vote.id).set(vote.toFirestore());

      // Update vote results
      await _updateVoteResults(vote);

      return true;
    } catch (e) {
      print('Error submitting vote: $e');
      throw e.toString();
    }
  }

  // Update aggregated vote results
  Future<void> _updateVoteResults(VoteModel vote) async {
    try {
      final resultDoc = _voteResultsCollection.doc(vote.categoryId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(resultDoc);
        
        Map<String, dynamic> data;
        if (snapshot.exists) {
          data = snapshot.data() as Map<String, dynamic>;
        } else {
          data = {
            'categoryId': vote.categoryId,
            'candidateVotes': <String, int>{},
            'candidateNames': <String, String>{},
            'totalVotes': 0,
            'lastUpdated': FieldValue.serverTimestamp(),
          };
        }

        // Update vote count for this candidate
        Map<String, int> candidateVotes = Map<String, int>.from(data['candidateVotes'] ?? {});
        Map<String, String> candidateNames = Map<String, String>.from(data['candidateNames'] ?? {});
        
        candidateVotes[vote.candidateImage] = (candidateVotes[vote.candidateImage] ?? 0) + 1;
        candidateNames[vote.candidateImage] = vote.candidateName;
        
        data['candidateVotes'] = candidateVotes;
        data['candidateNames'] = candidateNames;
        data['totalVotes'] = (data['totalVotes'] ?? 0) + 1;
        data['lastUpdated'] = FieldValue.serverTimestamp();

        transaction.set(resultDoc, data);
      });
    } catch (e) {
      print('Error updating vote results: $e');
      throw e.toString();
    }
  }

  // Get real-time vote results stream
  Stream<VoteResults> getVoteResultsStream(String categoryId) {
    return _voteResultsCollection
        .doc(categoryId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return VoteResults(
          categoryId: categoryId,
          candidateVotes: {},
          candidateNames: {},
          totalVotes: 0,
          lastUpdated: DateTime.now(),
        );
      }

      final data = snapshot.data() as Map<String, dynamic>;
      return VoteResults(
        categoryId: categoryId,
        candidateVotes: Map<String, int>.from(data['candidateVotes'] ?? {}),
        candidateNames: Map<String, String>.from(data['candidateNames'] ?? {}),
        totalVotes: data['totalVotes'] ?? 0,
        lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    });
  }

  // Get all votes for a category
  Stream<List<VoteModel>> getVotesStream(String categoryId) {
    return _votesCollection
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return VoteModel.fromFirestore(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Check if user has voted in a category
  Future<bool> hasUserVoted(String userId, String categoryId) async {
    try {
      final query = await _votesCollection
          .where('userId', isEqualTo: userId)
          .where('categoryId', isEqualTo: categoryId)
          .get();
      
      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking user vote: $e');
      return false;
    }
  }

  // Get user's vote for a category
  Future<VoteModel?> getUserVote(String userId, String categoryId) async {
    try {
      final query = await _votesCollection
          .where('userId', isEqualTo: userId)
          .where('categoryId', isEqualTo: categoryId)
          .get();
      
      if (query.docs.isNotEmpty) {
        return VoteModel.fromFirestore(query.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user vote: $e');
      return null;
    }
  }

  // Get total vote count across all categories
  Future<int> getTotalVoteCount() async {
    try {
      final snapshot = await _votesCollection.get();
      return snapshot.docs.length;
    } catch (e) {
      print('Error getting total vote count: $e');
      return 0;
    }
  }

  // Get vote statistics
  Future<Map<String, dynamic>> getVoteStatistics() async {
    try {
      final presidentialResults = await _voteResultsCollection.doc('presidential').get();
      final gubernatorialResults = await _voteResultsCollection.doc('gubernatorial').get();
      
      int presidentialTotal = 0;
      int gubernatorialTotal = 0;
      
      if (presidentialResults.exists) {
        presidentialTotal = (presidentialResults.data() as Map<String, dynamic>)['totalVotes'] ?? 0;
      }
      
      if (gubernatorialResults.exists) {
        gubernatorialTotal = (gubernatorialResults.data() as Map<String, dynamic>)['totalVotes'] ?? 0;
      }
      
      return {
        'presidentialVotes': presidentialTotal,
        'gubernatorialVotes': gubernatorialTotal,
        'totalVotes': presidentialTotal + gubernatorialTotal,
      };
    } catch (e) {
      print('Error getting vote statistics: $e');
      return {
        'presidentialVotes': 0,
        'gubernatorialVotes': 0,
        'totalVotes': 0,
      };
    }
  }
}
