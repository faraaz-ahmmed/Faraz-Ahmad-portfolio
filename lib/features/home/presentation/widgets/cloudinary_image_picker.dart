
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImageBytes;

  bool _isUploading = false;
  String? _errorMessage;

  Future<void> _pickAndUploadImage() async {
    try {
      setState(() {
        _errorMessage = null;
      });

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final Uint8List imageBytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImageBytes = imageBytes;
        _isUploading = true;
      });

      final String imageUrl = await CloudinaryService.uploadImage(
        fileBytes: imageBytes,
        fileName: image.name,
      );

      if (!mounted) return;

      widget.onImageUploaded(imageUrl);

      setState(() {
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Image uploaded successfully! Please save your profile.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isUploading = false;
        _errorMessage = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _buildProfileImage() {
    if (_selectedImageBytes != null) {
      return CircleAvatar(
        radius: 65,
        backgroundImage: MemoryImage(_selectedImageBytes!),
      );
    }

    final String? imageUrl = widget.initialImageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 65,
        backgroundColor: Colors.blueGrey.shade100,
        backgroundImage: NetworkImage(imageUrl),
      );
    }

    return const CircleAvatar(
      radius: 65,
      backgroundColor: Colors.blueGrey,
      child: Icon(
        Icons.person,
        size: 65,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Profile Image',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildProfileImage(),

              if (_isUploading)
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Center(
          child: ElevatedButton.icon(
            onPressed: _isUploading
                ? null
                : _pickAndUploadImage,
            icon: const Icon(Icons.upload),
            label: Text(
              _isUploading
                  ? 'Uploading...'
                  : 'Choose Profile Image',
            ),
          ),
        ),

        if (_errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            _errorMessage!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
