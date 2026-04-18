import 'dart:io';
import 'package:flutter/material.dart';
import 'package:feleife_app_project/core/constants/colors.dart';
import 'package:feleife_app_project/core/constants/firebase_constants.dart';
import 'package:feleife_app_project/services/auth_service.dart';
import 'package:feleife_app_project/services/firestore_service.dart';
import 'package:feleife_app_project/services/storage_service.dart';
import 'package:feleife_app_project/models/driver_model.dart';
import 'package:image_picker/image_picker.dart';

class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;

  // Form Keys
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  // Step 1: Personal Info Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 2: Vehicle & Documents
  final _carModelController = TextEditingController();
  final _carColorController = TextEditingController();
  final _plateNumberController = TextEditingController();
  final _licenseNumberController = TextEditingController();

  // Images
  XFile? _licenseFrontImage;
  XFile? _licenseBackImage;
  XFile? _carImage;

  final ImagePicker _picker = ImagePicker();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _carModelController.dispose();
    _carColorController.dispose();
    _plateNumberController.dispose();
    _licenseNumberController.dispose();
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
          switch (type) {
            case ImageType.licenseFront:
              _licenseFrontImage = image;
              break;
            case ImageType.licenseBack:
              _licenseBackImage = image;
              break;
            case ImageType.car:
              _carImage = image;
              break;
          }
        });
      }
    } catch (e) {
      _showError('فشل في اختيار الصورة: $e');
    }
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_step1FormKey.currentState!.validate()) {
        setState(() => _currentStep = 1);
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else if (_currentStep == 1) {
      if (_validateStep2()) {
        _submitRegistration();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateStep2() {
    if (!_step2FormKey.currentState!.validate()) return false;

    if (_licenseFrontImage == null) {
      _showError('يرجى رفع صورة الرخصة (الوجه الأمامي)');
      return false;
    }

    if (_licenseBackImage == null) {
      _showError('يرجى رفع صورة الرخصة (الوجه الخلفي)');
      return false;
    }

    if (_carImage == null) {
      _showError('يرجى رفع صورة السيارة');
      return false;
    }

    return true;
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);

    try {
      // Step 1: Create auth account
      final user = await _authService.signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: FirebaseConstants.roleDriver,
      );

      if (user == null) {
        throw Exception('فشل في إنشاء الحساب');
      }

      // Step 2: Upload documents to Firebase Storage
      String? licenseFrontUrl;
      String? licenseBackUrl;
      String? carPhotoUrl;

      if (_licenseFrontImage != null) {
        licenseFrontUrl = await _storageService.uploadDriverLicense(
          user.uid,
          File(_licenseFrontImage!.path),
          'front',
        );
      }

      if (_licenseBackImage != null) {
        licenseBackUrl = await _storageService.uploadDriverLicense(
          user.uid,
          File(_licenseBackImage!.path),
          'back',
        );
      }

      if (_carImage != null) {
        carPhotoUrl = await _storageService.uploadDriverCarPhoto(
          user.uid,
          File(_carImage!.path),
        );
      }

      // Step 3: Create driver profile (NOT VERIFIED)
      final driverModel = DriverModel(
        uid: user.uid,
        userId: user.uid,
        carModel: _carModelController.text.trim(),
        carColor: _carColorController.text.trim(),
        plateNumber: _plateNumberController.text.trim(),
        licenseNumber: _licenseNumberController.text.trim(),
        licenseFrontURL: licenseFrontUrl,
        licenseBackURL: licenseBackUrl,
        carPhotoURL: carPhotoUrl,
        isVerified: false,
        // Needs admin approval
        isAvailable: false,
        rating: 5.0,
        totalDeliveries: 0,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createDriver(driverModel);

      if (!mounted) return;

      // Navigate to pending approval screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const DriverPendingApprovalScreen(),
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
        title: const Text('تسجيل سائق'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(),

          // Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1PersonalInfo(),
                _buildStep2Documents(),
              ],
            ),
          ),

          // Navigation Buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStepCircle(1, _currentStep >= 0),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 1 ? AppColors.primary : AppColors.divider,
            ),
          ),
          _buildStepCircle(2, _currentStep >= 1),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, bool isActive) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.backgroundGrey,
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '$step',
          style: TextStyle(
            color: isActive ? AppColors.textWhite : AppColors.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStep1PersonalInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المرحلة 1: البيانات الشخصية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                if (!value.contains('@')) return 'بريد إلكتروني غير صحيح';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Password
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'كلمة المرور',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                if (value.length < 6) return 'يجب أن تكون 6 أحرف على الأقل';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Confirm Password
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              decoration: InputDecoration(
                labelText: 'تأكيد كلمة المرور',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword ? Icons.visibility : Icons
                        .visibility_off,
                  ),
                  onPressed: () {
                    setState(() =>
                    _obscureConfirmPassword = !_obscureConfirmPassword);
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                if (value != _passwordController.text) {
                  return 'كلمات المرور غير متطابقة';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2Documents() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _step2FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المرحلة 2: معلومات السيارة والوثائق',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Car Model
            TextFormField(
              controller: _carModelController,
              decoration: const InputDecoration(
                labelText: 'نوع السيارة',
                prefixIcon: Icon(Icons.directions_car),
                hintText: 'مثال: تويوتا كورولا 2020',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Car Color
            TextFormField(
              controller: _carColorController,
              decoration: const InputDecoration(
                labelText: 'لون السيارة',
                prefixIcon: Icon(Icons.color_lens),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Plate Number
            TextFormField(
              controller: _plateNumberController,
              decoration: const InputDecoration(
                labelText: 'رقم اللوحة',
                prefixIcon: Icon(Icons.confirmation_number),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // License Number
            TextFormField(
              controller: _licenseNumberController,
              decoration: const InputDecoration(
                labelText: 'رقم رخصة القيادة',
                prefixIcon: Icon(Icons.badge),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Documents Section
            const Text(
              'الوثائق المطلوبة:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // License Front
            _buildImagePicker(
              'رخصة القيادة (الوجه الأمامي)',
              _licenseFrontImage,
                  () => _pickImage(ImageType.licenseFront),
            ),
            const SizedBox(height: 16),

            // License Back
            _buildImagePicker(
              'رخصة القيادة (الوجه الخلفي)',
              _licenseBackImage,
                  () => _pickImage(ImageType.licenseBack),
            ),
            const SizedBox(height: 16),

            // Car Image
            _buildImagePicker(
              'صورة السيارة',
              _carImage,
                  () => _pickImage(ImageType.car),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(String label, XFile? image, VoidCallback onTap) {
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
            const Icon(Icons.add_photo_alternate, size: 40,
                color: AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: AppColors.textSecondary)),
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
                    Icons.check, color: AppColors.textWhite, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: const Text('السابق'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : _nextStep,
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : Text(_currentStep == 0 ? 'التالي' : 'إرسال الطلب'),
            ),
          ),
        ],
      ),
    );
  }
}

enum ImageType {
  licenseFront,
  licenseBack,
  car,
}

// Pending Approval Screen
class DriverPendingApprovalScreen extends StatelessWidget {
  const DriverPendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pending_actions,
                  size: 60,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'طلبك قيد المراجعة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'شكراً لتسجيلك! يتم حالياً مراجعة وثائقك من قبل فريقنا.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'سنقوم بإعلامك عبر البريد الإلكتروني عند الموافقة على حسابك.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  // Sign out and go back to login
                  AuthService().signOut();
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/',
                        (route) => false,
                  );
                },
                child: const Text('العودة للصفحة الرئيسية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
