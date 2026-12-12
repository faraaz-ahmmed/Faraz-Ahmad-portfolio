
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  IconData _getSkillIcon(String name, String category) {
    final value = name.toLowerCase();

    if (value.contains('flutter')) return Icons.phone_android_rounded;
    if (value.contains('dart')) return Icons.code_rounded;
    if (value.contains('firebase')) {
      return Icons.local_fire_department_rounded;
    }
    if (value.contains('api')) return Icons.api_rounded;
    if (value.contains('design') || value.contains('ui/ux')) {
      return Icons.palette_rounded;
    }
    if (value.contains('git') || value.contains('github')) {
      return Icons.code_rounded;
    }
    if (value.contains('responsive') || value.contains('web')) {
      return Icons.devices_rounded;
    }
    if (value.contains('database')) return Icons.storage_rounded;

    switch (category.toLowerCase()) {
      case 'mobile development':
        return Icons.phone_android_rounded;
      case 'programming languages':
        return Icons.code_rounded;
      case 'backend':
        return Icons.storage_rounded;
      case 'ui/ux design':
        return Icons.palette_rounded;
      case 'tools & technologies':
        return Icons.build_rounded;
      default:
        return Icons.layers_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 60,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Skills',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isMobile ? 30 : 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Technologies and tools I work with',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 30),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('skills')
                .where('isActive', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _buildMessage(
                  icon: Icons.error_outline_rounded,
                  message: 'Unable to load skills. Please try again later.',
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: AppColors.cyan,
                    ),
                  ),
                );
              }

              final skills = snapshot.data?.docs ?? [];

              if (skills.isEmpty) {
                return _buildMessage(
                  icon: Icons.code_rounded,
                  message: 'Skills will be added soon.',
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: skills.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 2 : 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 115,
                ),
                itemBuilder: (context, index) {
                  final skill = skills[index].data();

                  final name = (skill['name'] ?? '').toString();
                  final category = (skill['category'] ?? '').toString();

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getSkillIcon(name, category),
                          color: AppColors.cyan,
                          size: 30,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.cyan,
            size: 38,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
