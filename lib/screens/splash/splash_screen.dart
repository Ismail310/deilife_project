import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:feleife_app_project/core/constants/colors.dart';
import 'package:feleife_app_project/core/constants/strings.dart';
import 'package:feleife_app_project/screens/onboarding/onboarding_screen.dart';
import 'package:feleife_app_project/screens/auth/role_selection_screen.dart';
import 'package:feleife_app_project/screens/driver/driver_home_screen.dart';
import 'package:feleife_app_project/screens/market/market_home_screen.dart';
import 'package:feleife_app_project/screens/customer/customer_main_screen.dart';
import 'package:feleife_app_project/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for 2 seconds to show splash screen
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Check if onboarding is completed
    final prefs = await SharedPreferences.getInstance();
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    if (!onboardingComplete) {
      // Show onboarding
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
      return;
    }

    // Check if user is signed in
    if (_authService.isSignedIn) {
      // Get user role and navigate to appropriate screen
      try {
        final userId = _authService.currentUser?.uid;
        if (userId != null) {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get();

          if (!mounted) return;

          final userRole = userDoc.data()?['role'] as String?;

          if (userRole == 'driver') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const DriverHomeScreen(),
              ),
            );
            return;
          } else if (userRole == 'customer') {
            // Navigate to Customer Home
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const CustomerMainScreen(),
              ),
            );
            return;
          } else if (userRole == 'market') {
            // Navigate to Market Home
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const MarketHomeScreen(),
              ),
            );
            return;
          }
        }
      } catch (e) {
        debugPrint('Error getting user role: $e');
      }
    }

    // Navigate to role selection screen (not signed in or error)
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Icon/Logo Placeholder
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.textWhite,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.delivery_dining,
                size: 80,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            // App Name
            Text(
              AppStrings.appName,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.textWhite,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            // App Tagline
            Text(
              AppStrings.appTagline,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textWhite,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 48),
            // Loading Indicator
            const CircularProgressIndicator(
              color: AppColors.textWhite,
            ),
          ],
        ),
      ),
    );
  }
}
