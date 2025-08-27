import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _user;
  UserModel? _userModel;
  bool _isLoading = true;
  String? _errorMessage;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        // Load user data from Firestore
        try {
          _userModel = await _firestoreService.getUserData(user.uid);
        } catch (e) {
          _errorMessage = 'Failed to load user data: $e';
        }
      } else {
        _userModel = null;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final user = await _authService.signInWithEmailAndPassword(email, password);
      if (user != null) {
        _userModel = await _firestoreService.getUserData(user.uid);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String nin,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final user = await _authService.createUserWithEmailAndPassword(email, password);
      if (user != null) {
        // Create user document in Firestore
        final userModel = UserModel(
          uid: user.uid,
          name: name,
          email: email,
          phone: phone,
          nin: nin,
          phoneVerified: false,
          createdAt: DateTime.now(),
        );

        await _firestoreService.createUser(userModel);
        _userModel = userModel;
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _user = null;
      _userModel = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<String?> verifyPhoneNumber(String phoneNumber) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final verificationId = await _authService.verifyPhoneNumber(phoneNumber);

      // Check for instant verification
      if (verificationId == 'INSTANT_VERIFICATION_COMPLETED') {
        // Phone was instantly verified! Update user model
        if (_userModel != null) {
          _userModel = _userModel!.copyWith(phoneVerified: true);
        }
        _isLoading = false;
        notifyListeners();
        return 'INSTANT_VERIFIED'; // Special code for instant verification
      }

      return verificationId;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final success = await _authService.verifyOTP(verificationId, otp);
      if (success && _user != null) {
        // Update phone verification status in Firestore
        await _firestoreService.updatePhoneVerificationStatus(_user!.uid, true);
        if (_userModel != null) {
          _userModel = _userModel!.copyWith(phoneVerified: true);
        }
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
