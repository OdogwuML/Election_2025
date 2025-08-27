import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../views/splash_screen.dart';
import '../../views/login_screen.dart';
import '../../views/register_screen.dart';
import '../../views/otp_verification_screen.dart';
import '../../views/election_category_screen.dart';
import '../../views/candidate_selection_screen.dart';
import '../../views/selected_candidate_screen.dart';
import '../../views/result_screen.dart';
import '../../views/results_screen.dart';
import '../../views/candidate_details_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String otpVerification = '/otp-verification';
  static const String electionCategory = '/election-category';
  static const String candidateSelection = '/candidate-selection';
  static const String selectedCandidate = '/selected-candidate';
  static const String result = '/result';
  static const String liveResults = '/live-results';
  static const String candidateDetails = '/candidate-details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case otpVerification:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            phoneNumber: args?['phoneNumber'] ?? '',
            verificationId: args?['verificationId'] ?? '',
          ),
        );
      case electionCategory:
        return MaterialPageRoute(builder: (_) => const ElectionCategoryScreen());
      case candidateSelection:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CandidateSelectionScreen(
            categoryId: args?['categoryId'] ?? '',
            categoryName: args?['categoryName'] ?? '',
          ),
        );
      case selectedCandidate:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => SelectedCandidateScreen(
            candidate: args?['candidate'],
            categoryId: args?['categoryId'] ?? '',
          ),
        );
      case result:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ResultScreen(
            categoryId: args?['categoryId'] ?? '',
            categoryName: args?['categoryName'] ?? '',
          ),
        );
      case liveResults:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ResultsScreen(
            categoryId: args?['categoryId'] ?? '',
            categoryName: args?['categoryName'] ?? '',
          ),
        );
      case candidateDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => CandidateDetailsScreen(
            candidateImage: args?['candidateImage'] ?? '',
            categoryId: args?['categoryId'] ?? '',
            categoryName: args?['categoryName'] ?? '',
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}

class AppRouterDelegate extends RouterDelegate<RouteInformation>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<RouteInformation> {
  @override
  final GlobalKey<NavigatorState> navigatorKey;

  AppRouterDelegate() : navigatorKey = GlobalKey<NavigatorState>();

  @override
  RouteInformation? get currentConfiguration {
    return const RouteInformation(location: '/');
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage(
          key: const ValueKey('SplashPage'),
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.isLoading) {
                return const SplashScreen();
              } else if (authProvider.user != null) {
                return const ElectionCategoryScreen();
              } else {
                return const LoginScreen();
              }
            },
          ),
        ),
      ],
      onPopPage: (route, result) {
        if (!route.didPop(result)) {
          return false;
        }
        notifyListeners();
        return true;
      },
    );
  }

  @override
  Future<void> setNewRoutePath(RouteInformation configuration) async {
    // Handle route changes if needed
    notifyListeners();
  }
}

class AppRouteInformationParser extends RouteInformationParser<RouteInformation> {
  @override
  Future<RouteInformation> parseRouteInformation(RouteInformation routeInformation) async {
    return routeInformation;
  }

  @override
  RouteInformation restoreRouteInformation(RouteInformation configuration) {
    return configuration;
  }
}
