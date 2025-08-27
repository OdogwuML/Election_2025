import 'package:flutter/material.dart';

class SelectedCandidateScreen extends StatelessWidget {
  final Map<String, dynamic>? candidate;
  final String categoryId;

  const SelectedCandidateScreen({
    super.key,
    required this.candidate,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Vote'),
      ),
      body: const Center(
        child: Text(
          'Selected Candidate Screen - Coming Soon',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
