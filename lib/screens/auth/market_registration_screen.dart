import 'dart:io';
import 'package:flutter/material.dart';
import 'package:feleife_app_project/core/constants/colors.dart';
import 'package:feleife_app_project/core/constants/firebase_constants.dart';
import 'package:feleife_app_project/services/auth_service.dart';
import 'package:feleife_app_project/services/firestore_service.dart';
import 'package:feleife_app_project/services/storage_service.dart';
import 'package:feleife_app_project/models/market_model.dart';
import 'package:feleife_app_project/screens/auth/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class MarketRegistrationScreen extends StatefulWidget {
  const MarketRegistrationScreen({super.key});

  @override
  State<MarketRegistrationScreen> createState() =>
      _MarketRegistrationScreenState();
}

class _MarketRegistrationScreenState extends State<MarketRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Personal Info
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Business Info
  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedCategory = FirebaseConstants.categoryRestaurant;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Images
  XFile? _logoImage;
  XFile? _coverImage;
  final ImagePicker _picker = ImagePicker();

  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  final List<MarketCategory> _categories = [
    MarketCategory(
      id: FirebaseConstants.categoryRestaurant,
      title: 'مطعم',
      icon: Icons.restaurant,
      description: 'لديك مطعم أو مقهى',
    ),
    MarketCategory(
      id: FirebaseConstants.categoryHomeCook,
      title: 'طباخ منزلي',
      icon: Icons.home,
      description: 'تطبخ من المنزل وتريد البيع',
    ),
    MarketCategory(
      id: FirebaseConstants.categoryStore,
      title: 'متجر',
      icon: Icons.store,
      description: 'لديك متجر أو محل تجاري',
    ),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageType type) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          if (type == ImageType.logo) {
            _logoImage = image;
          } else {
            _coverImage = image;
          }
        });
      }
    } catch (e) {
      _showError('فشل في اختيار الصورة: $e');
    }
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Create auth account
      final user = await _authService.signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: FirebaseConstants.roleMarket,
      );

      if (user == null) {
        throw Exception('فشل في إنشاء الحساب');
      }

      // Upload images if selected
      String? logoUrl;
      String? coverUrl;

      final marketId = const Uuid().v4();

      if (_logoImage != null) {
        logoUrl = await _storageService.uploadMarketLogo(
          marketId,
          File(_logoImage!.path),
        );
      }

      if (_coverImage != null) {
        coverUrl = await _storageService.uploadMarketCover(
          marketId,
          File(_coverImage!.path),
        );
      }

      // Create market profile
      final marketModel = MarketModel(
        uid: marketId,
        userId: user.uid,
        name: _businessNameController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        location: const GeoPoint(0, 0),
        // TODO: Add location picker
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        logoURL: logoUrl ?? '',
        coverURL: coverUrl ?? '',
        isVerified: false,
        // Needs verification
        isOpen: false,
        rating: 5.0,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createMarket(marketModel);

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء حسابك بنجاح!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate to login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>
              LoginScreen(role: FirebaseConstants.roleMarket),
        ),
      );
    } catch (e) {
      _showError('حدث خطأ: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل تاجر'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Info Section
              const Text(
                'البيانات الشخصية',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'مطلوب';
                  if (!v.contains('@')) return 'بريد غير صحيح';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'مطلوب';
                  if (v.length < 6) return '6 أحرف على الأقل';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'تأكيد كلمة المرور',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setState(
                                () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'مطلوب';
                  if (v != _passwordController.text) return 'غير متطابقة';
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Business Info Section
              const Text(
                'معلومات العمل',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _businessNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المتجر/المطعم',
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              // Category Selection
              const Text(
                'نوع العمل',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              ..._categories.map((cat) =>
                  RadioListTile<String>(
                    value: cat.id,
                    groupValue: _selectedCategory,
                    onChanged: (value) {
                      setState(() => _selectedCategory = value!);
                    },
                    title: Row(
                      children: [
                        Icon(cat.icon, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Text(cat.title),
                      ],
                    ),
                    subtitle: Text(cat.description),
                  )),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'وصف مختصر',
                  hintText: 'اكتب وصفاً قصيراً عن منتجاتك',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'العنوان',
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
              ),

              const SizedBox(height: 24),

              // Images Section
              const Text(
                'صور المتجر (اختياري)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              // Logo Image
              _buildImagePicker(
                'شعار المتجر (Logo)',
                _logoImage,
                    () => _pickImage(ImageType.logo),
                Icons.business_center,
              ),
              const SizedBox(height: 16),

              // Cover Image
              _buildImagePicker(
                'صورة الغلاف (Cover Photo)',
                _coverImage,
                    () => _pickImage(ImageType.cover),
                Icons.photo_library,
              ),

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitRegistration,
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('إنشاء الحساب'),
                ),
              ),

              const SizedBox(height: 16),

              // Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('لديك حساب بالفعل؟ '),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) =>
                              LoginScreen(role: FirebaseConstants.roleMarket),
                        ),
                      );
                    },
                    child: const Text('تسجيل الدخول'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(String label,
      XFile? image,
      VoidCallback onTap,
      IconData icon,) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.backgroundGrey,
        ),
        child: image == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            const Text(
              'اضغط لاختيار صورة',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
              ),
            ),
          ],
        )
            : Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(image.path),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.textWhite,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum ImageType { logo, cover }

class MarketCategory {
  final String id;
  final String title;
  final IconData icon;
  final String description;

  MarketCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
  });
}
