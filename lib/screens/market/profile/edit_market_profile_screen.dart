import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/colors.dart';
import '../../../models/market_model.dart';
import '../../../services/market_service.dart';
import '../../../services/storage_service.dart';

class EditMarketProfileScreen extends StatefulWidget {
  const EditMarketProfileScreen({super.key});

  @override
  State<EditMarketProfileScreen> createState() =>
      _EditMarketProfileScreenState();
}

class _EditMarketProfileScreenState extends State<EditMarketProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _marketService = MarketService();
  final _storageService = StorageService();
  final _picker = ImagePicker();

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;

  // State
  MarketModel? _market;
  XFile? _newLogoFile;
  XFile? _newCoverFile;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();
    _loadMarketData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadMarketData() async {
    try {
      final market = await _marketService.getCurrentMarket();
      if (market != null && mounted) {
        setState(() {
          _market = market;
          _nameController.text = market.name;
          _descriptionController.text = market.description;
          _addressController.text = market.address;
          _phoneController.text = market.phone;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('فشل تحميل البيانات: $e');
      }
    }
  }

  Future<void> _pickImage(bool isLogo) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: isLogo ? 500 : 1920,
        maxHeight: isLogo ? 500 : 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          if (isLogo) {
            _newLogoFile = image;
          } else {
            _newCoverFile = image;
          }
        });
      }
    } catch (e) {
      _showError('فشل اختيار الصورة: $e');
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    if (_market == null) return;

    setState(() => _isSaving = true);

    try {
      String? newLogoUrl = _market!.logoURL;
      String? newCoverUrl = _market!.coverURL;

      // Upload logo if changed
      if (_newLogoFile != null) {
        newLogoUrl = await _storageService.uploadMarketLogo(
          _market!.uid,
          File(_newLogoFile!.path),
        );
      }

      // Upload cover if changed
      if (_newCoverFile != null) {
        newCoverUrl = await _storageService.uploadMarketCover(
          _market!.uid,
          File(_newCoverFile!.path),
        );
      }

      // Update market data
      await _marketService.updateMarketProfile({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        if (newLogoUrl != null) 'logoURL': newLogoUrl,
        if (newCoverUrl != null) 'coverURL': newCoverUrl,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ التغييرات بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      _showError('فشل حفظ التغييرات: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_market == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تعديل المعلومات')),
        body: const Center(
          child: Text('فشل تحميل بيانات المتجر'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('تعديل المعلومات'),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Cover Image Section
            _buildImageSection(
              title: 'صورة الغلاف',
              currentUrl: _market!.coverURL,
              newFile: _newCoverFile,
              onTap: () => _pickImage(false),
              height: 180,
            ),
            const SizedBox(height: 24),

            // Logo Section
            _buildLogoSection(),
            const SizedBox(height: 24),

            // Name Field
            _buildTextField(
              controller: _nameController,
              label: 'اسم المتجر *',
              hint: 'مثال: مطعم الفيصلية',
              icon: Icons.store,
              validator: (v) => v == null || v.isEmpty ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 16),

            // Description Field
            _buildTextField(
              controller: _descriptionController,
              label: 'الوصف *',
              hint: 'وصف المتجر...',
              icon: Icons.description,
              maxLines: 4,
              validator: (v) => v == null || v.isEmpty ? 'الوصف مطلوب' : null,
            ),
            const SizedBox(height: 16),

            // Address Field
            _buildTextField(
              controller: _addressController,
              label: 'العنوان *',
              hint: 'شارع الملك فهد، الرياض',
              icon: Icons.location_on,
              maxLines: 2,
              validator: (v) => v == null || v.isEmpty ? 'العنوان مطلوب' : null,
            ),
            const SizedBox(height: 16),

            // Phone Field
            _buildTextField(
              controller: _phoneController,
              label: 'رقم الهاتف *',
              hint: '+966 xxx xxxx',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: (v) =>
              v == null || v.isEmpty
                  ? 'رقم الهاتف مطلوب'
                  : null,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isSaving ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                'حفظ التغييرات',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection({
    required String title,
    required String? currentUrl,
    required XFile? newFile,
    required VoidCallback onTap,
    required double height,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: newFile != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(newFile.path),
                fit: BoxFit.cover,
              ),
            )
                : currentUrl != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                currentUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
              ),
            )
                : _buildImagePlaceholder(),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.camera_alt),
            label: Text(
              newFile != null || currentUrl != null
                  ? 'تغيير الصورة'
                  : 'إضافة صورة',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'شعار المتجر (Logo)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: () => _pickImage(true),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: _newLogoFile != null
                    ? Image.file(
                  File(_newLogoFile!.path),
                  fit: BoxFit.cover,
                )
                    : _market!.logoURL != null
                    ? Image.network(
                  _market!.logoURL!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildLogoPlaceholder(),
                )
                    : _buildLogoPlaceholder(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: () => _pickImage(true),
            icon: const Icon(Icons.camera_alt),
            label: Text(
              _newLogoFile != null || _market!.logoURL != null
                  ? 'تغيير الشعار'
                  : 'إضافة شعار',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 48,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 8),
        Text(
          'اضغط لإضافة صورة',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildLogoPlaceholder() {
    return Center(
      child: Icon(
        Icons.store,
        size: 48,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
