
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/cloudinary_service.dart';

class CloudinaryImagePicker extends StatefulWidget {
  final String? initialImageUrl;
  final ValueChanged<String> onImageUploaded;

  const CloudinaryImagePicker({
    super.key,
    this.initialImageUrl,
    required this.onImageUploaded,
  });

  @override
  State<CloudinaryImagePicker> createState() =>
      _CloudinaryImagePickerState();
}

class _CloudinaryImagePickerState
    extends State<CloudinaryImagePicker> {
  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _selectedImage;
  String? _selectedFileName;
  String? _errorMessage;

  bool _isUploading = false;

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = bytes;
        _selectedFileName = image.name;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to select image. Please try again.';
      });
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedImage == null || _selectedFileName == null) {
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final imageUrl = await CloudinaryService.uploadImage(
        fileBytes: _selectedImage!,
        fileName: _selectedFileName!,
      );

      if (!mounted) return;

      widget.onImageUploaded(imageUrl);

      setState(() {
        _selectedImage = null;
        _selectedFileName = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image uploaded successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSelectedImage = _selectedImage != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasSelectedImage
              ? Image.memory(
                  _selectedImage!,
                  fit: BoxFit.contain,
                )
              : widget.initialImageUrl != null
                  ? Image.network(
                      widget.initialImageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isUploading ? null : _pickImage,
                icon: const Icon(Icons.image_outlined),
                label: const Text('Select Image'),
              ),
            ),
            if (hasSelectedImage) ...[
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isUploading ? null : _uploadImage,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    _isUploading ? 'Uploading...' : 'Upload',
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            style: const TextStyle(
              color: AppColors.danger,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 48,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 8),
          Text(
            'No image selected',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
