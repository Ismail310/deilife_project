import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/colors.dart';
import '../profile/market_profile_view_screen.dart';

class MarketSettingsTab extends StatelessWidget {
  const MarketSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Market Info Card
          _buildSettingCard(
            context: context,
            icon: Icons.store,
            iconColor: AppColors.primary,
            title: 'معلومات المتجر',
            subtitle: 'تعديل بيانات المتجر',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MarketProfileViewScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // Opening Hours Card
          _buildSettingCard(
            context: context,
            icon: Icons.access_time,
            iconColor: AppColors.info,
            title: 'ساعات العمل',
            subtitle: 'تحديد أوقات الفتح والإغلاق',
            onTap: () {
              _showComingSoonDialog(context, 'ساعات العمل');
            },
          ),
          const SizedBox(height: 12),

          // Payment Info Card
          _buildSettingCard(
            context: context,
            icon: Icons.payment,
            iconColor: AppColors.accent,
            title: 'معلومات الدفع',
            subtitle: 'إضافة أو تحديث طرق الدفع',
            onTap: () {
              _showComingSoonDialog(context, 'معلومات الدفع');
            },
          ),
          const SizedBox(height: 12),

          // Support Card
          _buildSettingCard(
            context: context,
            icon: Icons.help_outline,
            iconColor: AppColors.success,
            title: 'الدعم الفني',
            subtitle: 'تواصل معنا',
            onTap: () {
              _showComingSoonDialog(context, 'الدعم الفني');
            },
          ),
          const SizedBox(height: 32),

          // Logout Button
          _buildLogoutButton(context),
        ],
      ),
    );
  }

  Widget _buildSettingCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 1,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 1,
      child: ListTile(
        onTap: () => _showLogoutDialog(context),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.logout,
            color: AppColors.error,
            size: 24,
          ),
        ),
        title: const Text(
          'تسجيل الخروج',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.error,
          ),
        ),
        subtitle: Text(
          'الخروج من حسابك',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text(feature),
            content: const Text('هذه الميزة ستكون متاحة قريباً'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ],
          ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('تسجيل الخروج'),
            content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/splash',
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
    );
  }
}
