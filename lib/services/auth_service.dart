import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;

  User? get currentUser => _auth.currentUser;

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  Future<User?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  Future<String?> verifyPhoneNumber(String phoneNumber) async {
    try {
      // Format phone number to international format
      String formattedPhone = phoneNumber;
      if (phoneNumber.startsWith('0')) {
        formattedPhone = '+234${phoneNumber.substring(1)}';
      } else if (!phoneNumber.startsWith('+')) {
        formattedPhone = '+234$phoneNumber';
      }

      // Real Firebase Phone Authentication - Optimized for speed
      print('🚀 Sending OTP to: $formattedPhone (Optimized for fast delivery)');

      String? verificationId;

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification completed (Android only) - INSTANT!
          print('🚀 INSTANT AUTO-VERIFICATION COMPLETED!');
          try {
            if (_auth.currentUser != null) {
              await _auth.currentUser!.linkWithCredential(credential);
              print('✅ Phone instantly linked to existing user');
            } else {
              await _auth.signInWithCredential(credential);
              print('✅ Instantly signed in with phone');
            }
            // Set a flag to indicate instant verification
            _verificationId = 'INSTANT_VERIFICATION_COMPLETED';
          } catch (e) {
            print('Auto-verification failed: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          print('Phone verification failed: ${e.code} - ${e.message}');
          throw _handleAuthException(e);
        },
        codeSent: (String verId, int? resendToken) {
          verificationId = verId;
          _verificationId = verId;
          print('OTP sent to $formattedPhone. Verification ID: $verId');
        },
        codeAutoRetrievalTimeout: (String verId) {
          if (verificationId == null) {
            verificationId = verId;
            _verificationId = verId;
          }
        },
        timeout: const Duration(seconds: 30), // Reduced timeout for faster response
      );

      // Wait for the codeSent callback with a longer timeout
      int attempts = 0;
      while ((verificationId == null && _verificationId == null) && attempts < 10) {
        await Future.delayed(const Duration(milliseconds: 500));
        attempts++;
      }

      final finalVerificationId = verificationId ?? _verificationId;
      if (finalVerificationId != null) {
        print('Successfully got verification ID: ${finalVerificationId.substring(0, 20)}...');
        return finalVerificationId;
      } else {
        throw 'Failed to get verification ID from Firebase';
      }
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('General exception in verifyPhoneNumber: $e');
      throw 'Failed to send OTP: $e';
    }
  }

  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      print('Verifying OTP: $otp with verification ID: $verificationId');

      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      if (_auth.currentUser != null) {
        // Link phone credential to existing user
        await _auth.currentUser!.linkWithCredential(credential);
        print('Phone credential linked to existing user');
      } else {
        // Sign in with phone credential
        await _auth.signInWithCredential(credential);
        print('Signed in with phone credential');
      }
      return true;
    } on FirebaseAuthException catch (e) {
      print('OTP verification failed: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('OTP verification error: $e');
      throw 'An unexpected error occurred: $e';
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Failed to sign out: $e';
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'invalid-verification-code':
        return 'The verification code is invalid or has expired.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'missing-phone-number':
        return 'Phone number is required.';
      case 'missing-verification-code':
        return 'Verification code is required.';
      case 'session-expired':
        return 'The verification session has expired. Please request a new code.';
      case 'credential-already-in-use':
        return 'This phone number is already associated with another account.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }

  String? get verificationId => _verificationId;
}
