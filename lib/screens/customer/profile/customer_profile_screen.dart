import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/language_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/customer_service.dart';
import '../../../models/customer_model.dart';
import 'edit_profile_screen.dart';
import 'wallet_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final AuthService _authService = AuthService();
  final CustomerService _customerService = CustomerService();
  CustomerModel? _customer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomerData();
  }

  Future<void> _loadCustomerData() async {
    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        var customer = await _customerService.getCustomerProfile(user.uid);

        // Self-healing: Create profile if missing
        if (customer == null) {
          await _customerService.createCustomerProfile(
            userId: user.uid,
            fullName: user.displayName ?? 'User',
            email: user.email ?? '',
            phone: user.phoneNumber ?? '',
          );
          customer = await _customerService.getCustomerProfile(user.uid);
        }

        if (mounted) {
          setState(() {
            _customer = customer;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint('Error loading customer data: $e');
    }
  }

  void _showLanguageDialog() {
    final locale = AppLocalizations.of(context);
    final languageProvider = Provider.of<LanguageProvider>(
        context, listen: false);

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text(locale?.changeLanguage ?? 'Change Language'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
                  title: Text(locale?.english ?? 'English'),
                  trailing: languageProvider.isEnglish
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    languageProvider.changeLanguage('en');
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Text('🇸🇦', style: TextStyle(fontSize: 24)),
                  title: Text(locale?.arabic ?? 'العربية'),
                  trailing: languageProvider.isArabic
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    languageProvider.changeLanguage('ar');
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _showLogoutDialog() {
    final locale = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) =>
          AlertDialog(
            title: Text(locale?.logout ?? 'Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(locale?.cancel ?? 'Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await _authService.signOut();
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pushNamedAndRemoveUntil(
                    '/',
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: Text(locale?.logout ?? 'Logout'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: Text(locale?.myProfile ?? 'My Profile'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      _customer?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _customer?.fullName ?? 'User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _customer?.email ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _customer?.phone ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Stats
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(
                    locale?.orders ?? 'Orders',
                    _customer?.totalOrders.toString() ?? '0',
                    Icons.receipt_long,
                  ),
                  _buildStatItem(
                    locale?.loyaltyPoints ?? 'Points',
                    _customer?.loyaltyPoints.toString() ?? '0',
                    Icons.stars,
                  ),
                  _buildStatItem(
                    locale?.spent ?? 'Spent',
                    '${_customer?.totalSpent.toStringAsFixed(0) ?? '0'} ${locale
                        ?.sar ?? 'SAR'}',
                    Icons.payments,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Menu Items
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    title: locale?.editProfile ?? 'Edit Profile',
                    onTap: () async {
                      if (_customer != null) {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(customer: _customer!),
                          ),
                        );
                        if (result == true) {
                          _loadCustomerData();
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(locale?.error ?? 'Error loading profile data'),
                            action: SnackBarAction(
                              label: locale?.retry ?? 'Retry',
                              onPressed: _loadCustomerData,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.location_on_outlined,
                    title: locale?.myAddresses ?? 'My Addresses',
                    onTap: () {
                      // TODO: Navigate to addresses
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: locale?.myWallet ?? 'My Wallet',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WalletScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.language,
                    title: locale?.language ?? 'Language',
                    trailing: Consumer<LanguageProvider>(
                      builder: (context, provider, child) {
                        return Text(
                          provider.isEnglish
                              ? (locale?.english ?? 'English')
                              : (locale?.arabic ?? 'العربية'),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                    onTap: _showLanguageDialog,
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.notifications_outlined,
                    title: locale?.notifications ?? 'Notifications',
                    onTap: () {
                      // TODO: Navigate to notifications
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: locale?.helpSupport ?? 'Help & Support',
                    onTap: () {
                      // TODO: Navigate to help
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Logout
            Container(
              color: Colors.white,
              child: _buildMenuItem(
                icon: Icons.logout,
                title: locale?.logout ?? 'Logout',
                iconColor: AppColors.error,
                titleColor: AppColors.error,
                onTap: _showLogoutDialog,
              ),
            ),

            const SizedBox(height: 32),
          ],
              ),
            ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    Color? iconColor,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.textPrimary),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
