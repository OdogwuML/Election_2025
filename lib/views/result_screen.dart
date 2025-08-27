import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const ResultScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$categoryName Results'),
      ),
      body: const Center(
        child: Text(
          'Result Screen - Coming Soon',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
