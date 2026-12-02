
import 'package:flutter/material.dart';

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

  String? _imageUrl;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _profileExists = false;
  bool _loadFailed = false;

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
      final data = await FirestoreService.instance.getDocument(
        collection: 'profile',
        documentId: 'main',
      );

      if (!mounted) return;

      if (data != null) {
        _profileExists = true;

        _nameController.text = data['name']?.toString() ?? '';
        _titleController.text = data['title']?.toString() ?? '';
        _emailController.text = data['email']?.toString() ?? '';
        _aboutController.text = data['about']?.toString() ?? '';
        _imageUrl = data['imageUrl']?.toString();
      }
    } catch (e) {
      _loadFailed = true;

      if (mounted) {
        _showMessage(
          'Unable to load profile: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_loadFailed || _isLoading || _isSaving) return;

    setState(() => _isSaving = true);

    final profileData = {
      'name': _nameController.text.trim(),
      'title': _titleController.text.trim(),
      'email': _emailController.text.trim(),
      'about': _aboutController.text.trim(),
      'imageUrl': _imageUrl ?? '',
    };

    try {
      if (_profileExists) {
        await FirestoreService.instance.updateData(
          collection: 'profile',
          documentId: 'main',
          data: profileData,
        );
      } else {
        await FirestoreService.instance.setDocument(
          collection: 'profile',
          documentId: 'main',
          data: profileData,
        );

        _profileExists = true;
      }

      if (!mounted) return;

      _showMessage('Profile updated successfully!');
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Failed to save profile: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 9),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint ?? 'Enter $label',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF17243A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.white12,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF00D9FF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF101C30),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: _isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(
                  color: Color(0xFF00D9FF),
                ),
              ),
            )
          : _loadFailed
              ? Center(
                  child: Column(
                    children: [
                      const Text(
                        'Profile could not be loaded.',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _loadFailed = false;
                          });
                          _loadProfile();
                        },
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profile Management',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Edit only the information you want to change.',
                        style: TextStyle(color: Colors.white60),
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'Profile Image',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),

                      CloudinaryImagePicker(
                        initialImageUrl: _imageUrl,
                        onImageUploaded: (url) {
                          setState(() {
                            _imageUrl = url;
                          });
                        },
                      ),

                      const SizedBox(height: 28),

                      _buildField(
                        label: 'Full Name',
                        controller: _nameController,
                        hint: 'Faraz Ahmad',
                      ),

                      _buildField(
                        label: 'Professional Title',
                        controller: _titleController,
                        hint: 'Flutter Developer',
                      ),

                      _buildField(
                        label: 'Email Address',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        hint: 'your@email.com',
                      ),

                      _buildField(
                        label: 'About Me',
                        controller: _aboutController,
                        maxLines: 5,
                        hint: 'Write something about yourself...',
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _saveProfile,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving
                                ? 'Saving...'
                                : 'Save Changes',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF00BFEA),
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
    );
  }
}
