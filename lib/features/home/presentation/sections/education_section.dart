
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  static const List<List<Color>> _cardColors = [
    [Color(0xFF123B70), Color(0xFF10264A)],
    [Color(0xFF174B55), Color(0xFF102F42)],
    [Color(0xFF44336D), Color(0xFF202044)],
  ];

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
            'Education',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isMobile ? 30 : 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'My academic journey and qualifications',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 30),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('education')
                .where('isActive', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _message(
                  'Unable to load education details.',
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: AppColors.cyan,
                    ),
                  ),
                );
              }

              final educationList = snapshot.data?.docs ?? [];

              if (educationList.isEmpty) {
                return _message(
                  'Education details will be available soon.',
                );
              }

              return Column(
                children: List.generate(
                  educationList.length,
                  (index) {
                    final data = educationList[index].data();

                    final startYear =
                        data['startDate']?.toString().trim() ?? '';

                    final endYear =
                        data['endDate']?.toString().trim() ?? '';

                    final duration =
                        '$startYear – ${endYear.isEmpty ? 'Present' : endYear}';

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == educationList.length - 1
                            ? 0
                            : 20,
                      ),
                      child: _EducationCard(
                        icon: _getEducationIcon(
                          data['degree']?.toString() ?? '',
                        ),
                        title:
                            data['degree']?.toString() ?? '',
                        subtitle:
                            data['field']?.toString() ?? '',
                        institute:
                            data['institute']?.toString() ?? '',
                        duration: duration,
                        status:
                            data['status']?.toString() ?? '',
                        colors: _cardColors[
                            index % _cardColors.length],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  static IconData _getEducationIcon(String degree) {
    final value = degree.toLowerCase();

    if (value.contains('diploma')) {
      return Icons.menu_book_rounded;
    }

    if (value.contains('matric')) {
      return Icons.cast_for_education_rounded;
    }

    return Icons.school_rounded;
  }

  Widget _message(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _EducationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String institute;
  final String duration;
  final String status;
  final List<Color> colors;

  const _EducationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.institute,
    required this.duration,
    required this.status,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cyan.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: AppColors.cyan,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.cyan,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  institute,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.cyan,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  duration,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.cyan.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
