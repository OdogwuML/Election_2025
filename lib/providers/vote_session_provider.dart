import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vote_model.dart';
import '../services/vote_service.dart';

class VoteSessionProvider extends ChangeNotifier {
  final Set<String> _votedCategories = <String>{};
  final Map<String, String> _userVotes = <String, String>{};
  final VoteService _voteService = VoteService();
  
  // Getters
  Set<String> get votedCategories => _votedCategories;
  Map<String, String> get userVotes => _userVotes;
  
  bool hasVotedIn(String categoryId) {
    return _votedCategories.contains(categoryId);
  }
  
  String? getVoteFor(String categoryId) {
    return _userVotes[categoryId];
  }
  
  // Initialize voting session for current user
  Future<void> initializeSession(String userId) async {
    await _loadVotingSession(userId);
  }
  
  // Record a vote
  Future<void> recordVote({
    required String userId,
    required String categoryId,
    required String candidateImage,
    required String userEmail,
    required String userName,
    required String userPhone,
    required String userNin,
  }) async {
    try {
      // Create vote model
      final vote = VoteModel(
        id: '${userId}_${categoryId}_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        userEmail: userEmail,
        userName: userName,
        categoryId: categoryId,
        candidateImage: candidateImage,
        candidateName: _getCandidateName(candidateImage),
        timestamp: DateTime.now(),
        userPhone: userPhone,
        userNin: userNin,
      );

      // Submit to Firebase
      await _voteService.submitVote(vote);

      // Update local session
      _votedCategories.add(categoryId);
      _userVotes[categoryId] = candidateImage;

      await _saveVotingSession(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error recording vote: $e');
      throw e.toString();
    }
  }

  // Get candidate name from image filename
  String _getCandidateName(String candidateImage) {
    // Extract name from filename (remove extension and format)
    String name = candidateImage.replaceAll('.jpg', '').replaceAll('.png', '').replaceAll('.webp', '').replaceAll('.jpeg', '');

    // Format the name (capitalize and replace hyphens/underscores with spaces)
    name = name.replaceAll('-', ' ').replaceAll('_', ' ');

    // Capitalize each word
    return name.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
  
  // Clear session (for testing or new elections)
  Future<void> clearSession(String userId) async {
    _votedCategories.clear();
    _userVotes.clear();
    
    await _clearStoredSession(userId);
    notifyListeners();
  }
  
  // Load voting session from local storage
  Future<void> _loadVotingSession(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final votedCategoriesKey = 'voted_categories_$userId';
      final userVotesKey = 'user_votes_$userId';
      
      // Load voted categories
      final votedCategoriesList = prefs.getStringList(votedCategoriesKey) ?? [];
      _votedCategories.clear();
      _votedCategories.addAll(votedCategoriesList);
      
      // Load user votes
      final userVotesJson = prefs.getStringList(userVotesKey) ?? [];
      _userVotes.clear();
      for (int i = 0; i < userVotesJson.length; i += 2) {
        if (i + 1 < userVotesJson.length) {
          _userVotes[userVotesJson[i]] = userVotesJson[i + 1];
        }
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading voting session: $e');
    }
  }
  
  // Save voting session to local storage
  Future<void> _saveVotingSession(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final votedCategoriesKey = 'voted_categories_$userId';
      final userVotesKey = 'user_votes_$userId';
      
      // Save voted categories
      await prefs.setStringList(votedCategoriesKey, _votedCategories.toList());
      
      // Save user votes (flatten map to list)
      final userVotesFlat = <String>[];
      _userVotes.forEach((key, value) {
        userVotesFlat.add(key);
        userVotesFlat.add(value);
      });
      await prefs.setStringList(userVotesKey, userVotesFlat);
      
    } catch (e) {
      debugPrint('Error saving voting session: $e');
    }
  }
  
  // Clear stored session
  Future<void> _clearStoredSession(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('voted_categories_$userId');
      await prefs.remove('user_votes_$userId');
    } catch (e) {
      debugPrint('Error clearing voting session: $e');
    }
  }
  
  // Get voting summary
  Map<String, dynamic> getVotingSummary() {
    return {
      'totalVotes': _votedCategories.length,
      'votedCategories': _votedCategories.toList(),
      'votes': Map<String, String>.from(_userVotes),
    };
  }
}
