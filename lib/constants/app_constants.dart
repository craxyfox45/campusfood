class AppConstants {
  // App Info
  static const String appName = 'CampusFood';
  static const String appVersion = '1.0.0';
  static const String universityName = 'UKA TARSADIA UNIVERSITY';
  static const String instituteName = 'Asha M. Tarsadia Institute of Computer Science and Technology';

  // API Constants
  static const String baseUrl = 'https://api.campusfood.com';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String cartDataKey = 'cart_data';
  static const String themeKey = 'theme_mode';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const int otpLength = 6;
  static const int campusIdLength = 10;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Order Status Messages
  static const Map<String, String> orderStatusMessages = {
    'placed': 'Order placed successfully',
    'accepted': 'Order accepted by vendor',
    'preparing': 'Your order is being prepared',
    'ready': 'Your order is ready for pickup',
    'completed': 'Order completed',
    'cancelled': 'Order cancelled',
  };

  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred.';
  static const String invalidCredentials = 'Invalid email or password.';
  static const String userNotFound = 'User not found.';
  static const String emailAlreadyExists = 'Email already exists.';
  static const String weakPassword = 'Password is too weak.';
  static const String invalidEmail = 'Invalid email format.';
  static const String invalidOTP = 'Invalid OTP.';
  static const String otpExpired = 'OTP has expired.';
  static const String insufficientBalance = 'Insufficient wallet balance.';
  static const String orderNotFound = 'Order not found.';
  static const String vendorNotFound = 'Vendor not found.';
  static const String menuItemNotFound = 'Menu item not found.';
  static const String cartEmpty = 'Your cart is empty.';
  static const String vendorClosed = 'Vendor is currently closed.';
  static const String itemUnavailable = 'Item is currently unavailable.';

  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String registrationSuccess = 'Registration successful!';
  static const String otpSent = 'OTP sent to your email.';
  static const String orderPlaced = 'Order placed successfully!';
  static const String orderUpdated = 'Order updated successfully!';
  static const String profileUpdated = 'Profile updated successfully!';
  static const String walletToppedUp = 'Wallet topped up successfully!';
  static const String itemAddedToCart = 'Item added to cart!';
  static const String itemRemovedFromCart = 'Item removed from cart!';
  static const String cartCleared = 'Cart cleared!';

  // Default Values
  static const double defaultWalletBalance = 0.0;
  static const int defaultOrderQuantity = 1;
  static const int maxOrderQuantity = 10;
  static const double defaultDeliveryFee = 0.0;
  static const int defaultPrepTime = 30; // minutes
  static const double defaultRating = 0.0;
  static const int defaultReviewCount = 0;

  // Time Formats
  static const String timeFormat12 = 'h:mm a';
  static const String timeFormat24 = 'HH:mm';
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy h:mm a';

  // Image Placeholders
  static const String userPlaceholder = 'https://via.placeholder.com/150x150/1976D2/FFFFFF?text=U';
  static const String vendorPlaceholder = 'https://via.placeholder.com/300x200/1976D2/FFFFFF?text=V';
  static const String foodPlaceholder = 'https://via.placeholder.com/200x200/1976D2/FFFFFF?text=F';

  // Feature Flags
  static const bool enableNotifications = true;
  static const bool enableLocationServices = true;
  static const bool enablePushNotifications = true;
  static const bool enableBiometricAuth = false;
  static const bool enableDarkMode = true;
  static const bool enableOfflineMode = false;
}
