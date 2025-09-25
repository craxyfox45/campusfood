import 'package:flutter/foundation.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  // Auto-login for development/testing
  void autoLogin() {
    _currentUser = User(
      id: 'user1',
      name: 'John Doe',
      email: 'john.doe@campus.edu',
      campusId: 'STU2024001',
      phone: '+1-555-0123',
      userType: UserType.student,
      walletBalance: 250.75,
      profileImage: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
    );
    notifyListeners();
  }

  // Mock login with email/OTP
  Future<bool> loginWithEmail(String email, String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    // Mock successful login
    if (otp == '123456') {
      _currentUser = User(
        id: 'user1',
        name: 'John Doe',
        email: email,
        campusId: 'STU2024001',
        phone: '+1-555-0123',
        userType: UserType.student,
        walletBalance: 26.72,
        profileImage: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = 'Invalid OTP. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mock campus ID verification
  Future<bool> verifyCampusId(String campusId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Mock verification
    if (campusId.startsWith('STU') || campusId.startsWith('STAFF')) {
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = 'Invalid Campus ID. Please check and try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Send OTP
  Future<bool> sendOTP(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Mock OTP sent
    _isLoading = false;
    notifyListeners();
    return true;
  }

  // Verify OTP
  Future<bool> verifyOTP(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Mock OTP verification
    if (otp == '123456') {
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = 'Invalid OTP. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  void logout() {
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Update user profile
  void updateUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  // Update wallet balance
  void updateWalletBalance(double newBalance) {
    if (_currentUser != null) {
      _currentUser = User(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        campusId: _currentUser!.campusId,
        phone: _currentUser!.phone,
        userType: _currentUser!.userType,
        walletBalance: newBalance,
        profileImage: _currentUser!.profileImage,
      );
      notifyListeners();
    }
  }
}
