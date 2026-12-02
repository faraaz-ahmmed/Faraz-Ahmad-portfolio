
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/firestore_service.dart';

class HeroSection extends StatefulWidget {
  final bool isMobile;
  final VoidCallback onViewProjects;
  final VoidCallback onContactMe;

  const HeroSection({
    super.key,
    required this.isMobile,
    required this.onViewProjects,
    required this.onContactMe,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  String _name = 'Faraz Ahmad';
  String _title = 'Flutter Developer';
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await FirestoreService.instance.getDocument(
        collection: 'profile',
        documentId: 'main',
      );

      if (!mounted || data == null) return;

      setState(() {
        _name = data['name']?.toString().trim().isNotEmpty == true
            ? data['name'].toString()
            : _name;

        _title = data['title']?.toString().trim().isNotEmpty == true
            ? data['title'].toString()
            : _title;

        _imageUrl = data['imageUrl']?.toString();
      });
    } catch (e) {
      debugPrint('Hero profile loading error: $e');
    }
  }

  Widget _buildProfileImage() {
    final imageUrl = _imageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) {
          return _buildFallbackImage();
        },
      );
    }

    return Image.asset(
      'assets/images/profile.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) {
        return _buildFallbackImage();
      },
    );
  }

  Widget _buildFallbackImage() {
    return const ColoredBox(
      color: AppColors.surface,
      child: Icon(
        Icons.person,
        size: 100,
        color: AppColors.cyan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = widget.isMobile;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 30,
      ),
      child: Flex(
        direction: isMobile ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            flex: isMobile ? 0 : 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "HELLO, I'M",
                  style: TextStyle(
                    color: AppColors.cyan,
                    letterSpacing: 3,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  _name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  _title,
                  style: const TextStyle(
                    color: AppColors.cyan,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'I build modern, responsive and '
                  'user-friendly mobile and web applications '
                  'using Flutter and Dart.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    height: 1.8,
                  ),
                ),

                const SizedBox(height: 30),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: widget.onViewProjects,
                      child: const Text('View Projects'),
                    ),
                    OutlinedButton(
                      onPressed: widget.onContactMe,
                      child: const Text('Contact Me'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (!isMobile) const SizedBox(width: 50),
          if (isMobile) const SizedBox(height: 35),

          SizedBox(
            width: isMobile ? 240 : 320,
            height: isMobile ? 280 : 360,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: _buildProfileImage(),
            ),
          ),
        ],
      ),
    );
  }
}
