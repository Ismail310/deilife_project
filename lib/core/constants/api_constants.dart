/// API Keys and Configuration
/// 
/// ⚠️ IMPORTANT: Replace these placeholder values with actual API keys
/// when they are provided by the project owner.
class ApiConstants {
  ApiConstants._();

  // ========================================
  // 🗺️ GOOGLE MAPS API KEY
  // ========================================
  // To add the API key:
  // 1. Get your key from: https://console.cloud.google.com/
  // 2. Enable: Maps SDK for Android, Maps SDK for iOS, Places API, Directions API
  // 3. Replace 'YOUR_GOOGLE_MAPS_API_KEY_HERE' below
  // 4. Also add to:
  //    - android/app/src/main/AndroidManifest.xml
  //    - ios/Runner/AppDelegate.swift

  static const String googleMapsApiKey = 'AIzaSyACuHfZBSA6iAO9p8dqZFWirDgUozLUFnI';

  // Google Maps API Endpoints
  static const String googleMapsBaseUrl = 'https://maps.googleapis.com/maps/api';
  static const String directionsApi = '$googleMapsBaseUrl/directions/json';
  static const String placesApi = '$googleMapsBaseUrl/place';
  static const String geocodingApi = '$googleMapsBaseUrl/geocode/json';

  // ========================================
  // 💳 PAYPAL API CONFIGURATION
  // ========================================
  // To add PayPal credentials:
  // 1. Create app at: https://developer.paypal.com/
  // 2. Get your Client ID and Secret
  // 3. Replace values below
  // 4. For production, change mode to 'live'

  static const String paypalClientId = 'YOUR_PAYPAL_CLIENT_ID_HERE';
  static const String paypalSecret = 'YOUR_PAYPAL_SECRET_HERE';
  static const String paypalMode = 'sandbox'; // 'sandbox' or 'live'

  // PayPal URLs
  static const String paypalSandboxUrl = 'https://api.sandbox.paypal.com';
  static const String paypalLiveUrl = 'https://api.paypal.com';

  static String get paypalBaseUrl =>
      paypalMode == 'sandbox' ? paypalSandboxUrl : paypalLiveUrl;

  // ========================================
  // 🔔 FIREBASE CLOUD MESSAGING
  // ========================================
  // FCM Server Key (from Firebase Console)
  static const String fcmServerKey = 'YOUR_FCM_SERVER_KEY_HERE';

  // ========================================
  // ⚙️ API CONFIGURATION
  // ========================================
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // ========================================
  // ✅ VALIDATION HELPERS
  // ========================================

  /// Check if Google Maps API key is configured
  static bool get isGoogleMapsConfigured =>
      googleMapsApiKey != 'YOUR_GOOGLE_MAPS_API_KEY_HERE' &&
          googleMapsApiKey.isNotEmpty;

  /// Check if PayPal is configured
  static bool get isPayPalConfigured =>
      paypalClientId != 'YOUR_PAYPAL_CLIENT_ID_HERE' &&
          paypalClientId.isNotEmpty;

  /// Check if FCM is configured
  static bool get isFCMConfigured =>
      fcmServerKey != 'YOUR_FCM_SERVER_KEY_HERE' &&
          fcmServerKey.isNotEmpty;
}
