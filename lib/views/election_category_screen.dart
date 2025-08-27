import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/vote_session_provider.dart';
import '../core/router/app_router.dart';
import '../widgets/app_header.dart';

class ElectionCategoryScreen extends StatefulWidget {
  const ElectionCategoryScreen({super.key});

  @override
  State<ElectionCategoryScreen> createState() => _ElectionCategoryScreenState();
}

class _ElectionCategoryScreenState extends State<ElectionCategoryScreen> {
  @override
  void initState() {
    super.initState();
    _initializeVotingSession();
  }

  void _initializeVotingSession() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final voteSessionProvider = Provider.of<VoteSessionProvider>(context, listen: false);

    if (authProvider.userModel?.uid != null) {
      await voteSessionProvider.initializeSession(authProvider.userModel!.uid);
    }
  }

  final List<ElectionCategory> _categories = [
    ElectionCategory(
      id: 'presidential',
      title: 'Presidential Election',
      description: 'Vote for the President and Vice President of Nigeria',
      icon: Icons.account_balance,
      color: const Color(0xFF2E7D32),
      isActive: true,
    ),
    ElectionCategory(
      id: 'gubernatorial',
      title: 'Gubernatorial Election',
      description: 'Vote for your State Governor and Deputy Governor',
      icon: Icons.location_city,
      color: const Color(0xFF388E3C),
      isActive: true,
    ),
  ];

  void _navigateToCategory(ElectionCategory category) {
    final voteSessionProvider = Provider.of<VoteSessionProvider>(context, listen: false);

    // Check if user has already voted in this category
    if (voteSessionProvider.hasVotedIn(category.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ You have already voted in ${category.title}'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: 'View Vote',
            textColor: Colors.white,
            onPressed: () {
              _showVoteDetails(category.id);
            },
          ),
        ),
      );
      return;
    }

    if (!category.isActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${category.title} is not currently active'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.of(context).pushNamed(
      AppRouter.candidateSelection,
      arguments: {
        'categoryId': category.id,
        'categoryName': category.title,
      },
    );
  }

  void _showVoteDetails(String categoryId) {
    final voteSessionProvider = Provider.of<VoteSessionProvider>(context, listen: false);
    final candidateImage = voteSessionProvider.getVoteFor(categoryId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your Vote'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (candidateImage != null)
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
              'You have already cast your vote in this election.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.signOut();

    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // App Header with Logout
          AppHeader(
            showBackButton: false,
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'logout') {
                    _logout();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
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
                    // User Welcome
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Color(0xFF2E7D32),
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Welcome back!',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  user?.name ?? 'Voter',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[400],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user?.phoneVerified == true ? 'Verified' : 'Pending',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Election Info
                    const Text(
                      'Choose Your Election',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Select the election you want to participate in',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Election Categories
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ListView.builder(
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildCategoryCard(category),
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
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue[600],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your vote is secret and secure. You can only vote once per election.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[700],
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

  Widget _buildCategoryCard(ElectionCategory category) {
    return Consumer<VoteSessionProvider>(
      builder: (context, voteSessionProvider, child) {
        final hasVoted = voteSessionProvider.hasVotedIn(category.id);

        return GestureDetector(
          onTap: () => _navigateToCategory(category),
          child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: category.isActive ? category.color.withValues(alpha: 0.3) : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: category.isActive ? category.color : Colors.grey[400],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                category.icon,
                color: Colors.white,
                size: 30,
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: category.isActive ? Colors.black87 : Colors.grey[600],
                          ),
                        ),
                      ),
                      if (hasVoted)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 12,
                                color: Colors.blue[700],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'VOTED',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (category.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'ACTIVE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Action Buttons
            Column(
              children: [
                if (hasVoted)
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRouter.liveResults,
                        arguments: {
                          'categoryId': category.id,
                          'categoryName': category.title,
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bar_chart,
                            size: 12,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'RESULTS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  color: category.isActive ? category.color : Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
      },
    );
  }
}

// Election Category Model
class ElectionCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isActive;

  ElectionCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isActive,
  });
}
