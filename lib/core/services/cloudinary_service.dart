
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService._();

  static const String _cloudName = 'g0dx8fry';

  // Cloudinary Unsigned Upload Preset
  static const String _uploadPreset = 'faraz_portfolio_images';

  static const int _maxFileSize = 5 * 1024 * 1024;

  static const List<String> _allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  static Future<String> uploadImage({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (fileBytes.isEmpty) {
      throw Exception('Please select a valid image.');
    }

    if (fileBytes.length > _maxFileSize) {
      throw Exception('Image size must be less than 5 MB.');
    }

    final extension = fileName
        .split('.')
        .last
        .toLowerCase();

    if (!_allowedExtensions.contains(extension)) {
      throw Exception(
        'Only JPG, JPEG, PNG and WEBP images are allowed.',
      );
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
      '$_cloudName/image/upload',
    );

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.fields['upload_preset'] = _uploadPreset;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
      ),
    );

    try {
      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final dynamic responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final dynamic imageUrl = responseData['secure_url'];

        if (imageUrl == null || imageUrl is! String) {
          throw Exception(
            'Cloudinary did not return an image URL.',
          );
        }

        return imageUrl;
      }

      final String errorMessage =
          responseData['error']?['message']?.toString() ??
              'Image upload failed.';

      throw Exception(errorMessage);
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception(
        'Unable to upload image. Please try again.',
      );
    }
  }
}
