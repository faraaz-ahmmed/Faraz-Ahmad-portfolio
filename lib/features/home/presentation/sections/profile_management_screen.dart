
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../home/presentation/widgets/cloudinary_image_picker.dart';

class ProfileManagementScreen extends StatefulWidget {
  const ProfileManagementScreen({super.key});

  @override
  State<ProfileManagementScreen> createState() =>
      _ProfileManagementScreenState();
}

class _ProfileManagementScreenState
    extends State<ProfileManagementScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _emailController = TextEditingController();
  final _aboutController = TextEditingController();

  static const String _collection = 'profile';
  static const String _documentId = 'main';

  String? _imageUrl;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _emailController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await FirestoreService.instance.getDocument(
        collection: _collection,
        documentId: _documentId,
      );

      if (!mounted) return;

      if (profile != null) {
        _nameController.text = profile['name']?.toString() ?? '';
        _titleController.text = profile['title']?.toString() ?? '';
        _emailController.text = profile['email']?.toString() ?? '';
        _aboutController.text = profile['about']?.toString() ?? '';
        _imageUrl = profile['imageUrl']?.toString();
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not load profile: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await FirestoreService.instance.setDocument(
        collection: _collection,
        documentId: _documentId,
        data: {
          'name': _nameController.text.trim(),
          'title': _titleController.text.trim(),
          'email': _emailController.text.trim(),
          'about': _aboutController.text.trim(),
          'imageUrl': _imageUrl ?? '',
        },
      );

      if (!mounted) return;

      _showMessage('Profile saved successfully!');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Failed to save profile: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
        ),
        prefixIcon: Icon(icon, color: AppColors.cyan),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.cyan,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.cyan,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile Management',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create or update your public portfolio profile.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Profile Image',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 14),

                  CloudinaryImagePicker(
                    initialImageUrl: _imageUrl,
                    onImageUploaded: (url) {
                      setState(() => _imageUrl = url);
                    },
                  ),

                  const SizedBox(height: 28),

                  _buildField(
                    label: 'Full Name',
                    controller: _nameController,
                    icon: Icons.person_outline,
                    hint: 'Enter your full name',
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    label: 'Professional Title',
                    controller: _titleController,
                    icon: Icons.work_outline,
                    hint: 'Flutter Developer',
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    label: 'Email Address',
                    controller: _emailController,
                    icon: Icons.email_outlined,
                    hint: 'your@email.com',
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    label: 'About Me',
                    controller: _aboutController,
                    icon: Icons.description_outlined,
                    maxLines: 6,
                    hint: 'Write something about yourself...',
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _isSaving ? 'Saving...' : 'Save Profile',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
