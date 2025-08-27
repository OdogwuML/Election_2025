import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/vote_session_provider.dart';
import '../widgets/app_header.dart';

class CandidateSelectionScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const CandidateSelectionScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CandidateSelectionScreen> createState() => _CandidateSelectionScreenState();
}

class _CandidateSelectionScreenState extends State<CandidateSelectionScreen> {
  final List<String> presidentialCandidates = [
    'Dino-Melaye.jpg',
    'Nwifuru.png',
    'PeterObi.png',
    'Tinubu.webp',
    'Wike.jpg',
    'alex otti.jpg',
    'kwankwasor.png',
    'peter mbah.jpg',
    'soludo.jpeg',
    'uzodinma.jpeg',
  ];

  final List<String> gubernatorialCandidates = [
    // Using same images as presidential for now
    'Dino-Melaye.jpg',
    'Nwifuru.png',
    'PeterObi.png',
    'Tinubu.webp',
    'Wike.jpg',
    'alex otti.jpg',
    'kwankwasor.png',
    'peter mbah.jpg',
    'soludo.jpeg',
    'uzodinma.jpeg',
  ];

  List<String> get currentCandidates {
    return widget.categoryId == 'presidential'
        ? presidentialCandidates
        : gubernatorialCandidates;
  }

  void _selectCandidate(String candidateImage) {
    // For now, show a simple confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vote Confirmation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/candidates/presidential/$candidateImage',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[300],
                    child: const Icon(Icons.person, size: 50),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'You have selected this candidate for ${widget.categoryName}.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _submitVote(candidateImage);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Vote'),
          ),
        ],
      ),
    );
  }

  void _submitVote(String candidateImage) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final voteSessionProvider = Provider.of<VoteSessionProvider>(context, listen: false);

    if (authProvider.userModel?.uid != null) {
      // Record the vote in session and Firebase
      await voteSessionProvider.recordVote(
        userId: authProvider.userModel!.uid,
        categoryId: widget.categoryId,
        candidateImage: candidateImage,
        userEmail: authProvider.userModel!.email,
        userName: authProvider.userModel!.name,
        userPhone: authProvider.userModel!.phone,
        userNin: authProvider.userModel!.nin,
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🗳️ Vote submitted for ${widget.categoryName}!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back to election categories
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // App Header
          SimpleAppHeader(
            title: '${widget.categoryName} Candidates',
            showBackButton: true,
          ),

          // Main Content
          Expanded(
            child: SafeArea(
              top: false,
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  children: [
                    const Icon(
                      Icons.how_to_vote,
                      color: Colors.white,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Choose Your Candidate',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap on a candidate to cast your vote for ${widget.categoryName}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Candidates List
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  itemCount: currentCandidates.length,
                  itemBuilder: (context, index) {
                    final candidateImage = currentCandidates[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildCandidateListItem(candidateImage, index),
                    );
                  },
                ),
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber,
                      color: Colors.orange[600],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'You can only vote once. Choose carefully!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
            ),
          ),
      )],
      ),
    );
  }

  Widget _buildCandidateListItem(String candidateImage, int index) {
    // Extract candidate name from image filename
    String candidateName = candidateImage
        .replaceAll('.jpg', '')
        .replaceAll('.png', '')
        .replaceAll('.webp', '')
        .replaceAll('.jpeg', '')
        .replaceAll('-', ' ')
        .replaceAll('_', ' ');

    // Capitalize each word
    candidateName = candidateName.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');

    return GestureDetector(
      onTap: () => _selectCandidate(candidateImage),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Candidate Image (Left side)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/candidates/presidential/$candidateImage',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Candidate Details (Center)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidateName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.categoryName} Candidate',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Tap to Vote',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Vote Button (Right side)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.how_to_vote,
                color: Colors.white,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
