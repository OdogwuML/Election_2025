class VoteModel {
  final String id;
  final String userId;
  final String userEmail;
  final String userName;
  final String categoryId; // 'presidential' or 'gubernatorial'
  final String candidateImage;
  final String candidateName;
  final DateTime timestamp;
  final String userPhone;
  final String userNin;

  VoteModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.categoryId,
    required this.candidateImage,
    required this.candidateName,
    required this.timestamp,
    required this.userPhone,
    required this.userNin,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'categoryId': categoryId,
      'candidateImage': candidateImage,
      'candidateName': candidateName,
      'timestamp': timestamp.toIso8601String(),
      'userPhone': userPhone,
      'userNin': userNin,
    };
  }

  // Create from Firestore document
  factory VoteModel.fromFirestore(Map<String, dynamic> data) {
    return VoteModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userName: data['userName'] ?? '',
      categoryId: data['categoryId'] ?? '',
      candidateImage: data['candidateImage'] ?? '',
      candidateName: data['candidateName'] ?? '',
      timestamp: DateTime.parse(data['timestamp'] ?? DateTime.now().toIso8601String()),
      userPhone: data['userPhone'] ?? '',
      userNin: data['userNin'] ?? '',
    );
  }

  // Copy with method
  VoteModel copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? userName,
    String? categoryId,
    String? candidateImage,
    String? candidateName,
    DateTime? timestamp,
    String? userPhone,
    String? userNin,
  }) {
    return VoteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      categoryId: categoryId ?? this.categoryId,
      candidateImage: candidateImage ?? this.candidateImage,
      candidateName: candidateName ?? this.candidateName,
      timestamp: timestamp ?? this.timestamp,
      userPhone: userPhone ?? this.userPhone,
      userNin: userNin ?? this.userNin,
    );
  }
}

// Vote Results Model for aggregated data
class VoteResults {
  final String categoryId;
  final Map<String, int> candidateVotes; // candidateImage -> vote count
  final Map<String, String> candidateNames; // candidateImage -> candidate name
  final int totalVotes;
  final DateTime lastUpdated;

  VoteResults({
    required this.categoryId,
    required this.candidateVotes,
    required this.candidateNames,
    required this.totalVotes,
    required this.lastUpdated,
  });

  // Calculate percentage for a candidate
  double getPercentage(String candidateImage) {
    if (totalVotes == 0) return 0.0;
    final votes = candidateVotes[candidateImage] ?? 0;
    return (votes / totalVotes) * 100;
  }

  // Get sorted candidates by vote count
  List<MapEntry<String, int>> getSortedCandidates() {
    final entries = candidateVotes.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  // Get leading candidate
  MapEntry<String, int>? getLeadingCandidate() {
    if (candidateVotes.isEmpty) return null;
    return getSortedCandidates().first;
  }
}
