import 'package:flutter/material.dart';
import 'package:feleife_app_project/core/constants/colors.dart';
import 'package:feleife_app_project/core/constants/strings.dart';
import 'package:feleife_app_project/core/constants/firebase_constants.dart';
import 'package:feleife_app_project/screens/auth/login_screen.dart';
import 'package:feleife_app_project/screens/auth/driver_registration_screen.dart';
import 'package:feleife_app_project/screens/auth/market_registration_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo and Title
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.delivery_dining,
                  size: 60,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.appName,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.selectRole,
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 48),

              // Customer Role
              _RoleCard(
                icon: Icons.shopping_bag,
                title: AppStrings.customer,
                subtitle: 'Order food and products',
                color: AppColors.primary,
                onTap: () {
                  _navigateToAuth(context, FirebaseConstants.roleCustomer);
                },
              ),
              const SizedBox(height: 16),

              // Driver Role - Special Navigation
              _RoleCard(
                icon: Icons.directions_car,
                title: AppStrings.driver,
                subtitle: 'Deliver orders and earn',
                color: AppColors.secondary,
                onTap: () {
                  _showDriverOptions(context);
                },
              ),
              const SizedBox(height: 16),

              // Market Partner Role - Special Navigation
              _RoleCard(
                icon: Icons.store,
                title: AppStrings.market,
                subtitle: 'Sell your products',
                color: AppColors.info,
                onTap: () {
                  _showMarketOptions(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDriverOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'كسائق',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.login, color: AppColors.textWhite),
                ),
                title: const Text('لدي حساب بالفعل'),
                subtitle: const Text('تسجيل الدخول'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          LoginScreen(
                            role: FirebaseConstants.roleDriver,
                          ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.person_add, color: AppColors.textWhite),
                ),
                title: const Text('حساب جديد'),
                subtitle: const Text('التسجيل كسائق'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DriverRegistrationScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMarketOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'كتاجر',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.login, color: AppColors.textWhite),
                ),
                title: const Text('لدي حساب بالفعل'),
                subtitle: const Text('تسجيل الدخول'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          LoginScreen(
                            role: FirebaseConstants.roleMarket,
                          ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.info,
                  child: Icon(
                      Icons.store_mall_directory, color: AppColors.textWhite),
                ),
                title: const Text('حساب جديد'),
                subtitle: const Text('التسجيل كتاجر'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MarketRegistrationScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToAuth(BuildContext context, String role) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LoginScreen(role: role),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
