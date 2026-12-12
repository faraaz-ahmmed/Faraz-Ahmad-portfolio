
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/firestore_service.dart';
import '../widgets/project_card.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  List<String> _extractScreenshots(
    Map<String, dynamic> project,
  ) {
    final rawScreenshots = project['screenshots'] ??
        project['screenShots'] ??
        project['projectScreenshots'];

    if (rawScreenshots is! List) {
      return [];
    }

    return rawScreenshots
        .map((item) {
          if (item is String) {
            return item.trim();
          }

          if (item is Map) {
            return (item['imageUrl'] ??
                    item['url'] ??
                    item['secure_url'] ??
                    '')
                .toString()
                .trim();
          }

          return '';
        })
        .where((url) => url.isNotEmpty)
        .toSet()
        .toList();
  }

  Widget _buildProjectsGrid(
    List<Map<String, dynamic>> projects,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1000
            ? 3
            : width >= 650
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: projects.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 25,
            mainAxisSpacing: 25,
            mainAxisExtent: 430,
          ),
          itemBuilder: (context, index) {
            final project = projects[index];

            final technologies =
                project['technologies'] is List
                    ? List<String>.from(
                        (project['technologies'] as List).map(
                          (item) => item.toString(),
                        ),
                      )
                    : <String>[];

            return ProjectCard(
              title: (project['title'] ?? '').toString(),
              description:
                  (project['description'] ?? '').toString(),
              image: (
                project['imageUrl'] ??
                project['image'] ??
                ''
              ).toString(),
              githubUrl:
                  (project['githubUrl'] ?? '').toString(),
              technologies: technologies,
              screenshots: _extractScreenshots(project),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'My Projects',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Some of my recent Flutter development work.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 45),

          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService.instance.watchCollection(
              collection: 'projects',
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint(
                  'PUBLIC PROJECTS ERROR: ${snapshot.error}',
                );

                return const Text(
                  'Unable to load projects. Please try again later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                );
              }

              if (snapshot.connectionState ==
                      ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(
                    color: AppColors.cyan,
                  ),
                );
              }

              final projects = (snapshot.data ?? [])
                  .where(
                    (project) =>
                        project['isActive'] != false &&
                        (project['title'] ?? '')
                            .toString()
                            .trim()
                            .isNotEmpty,
                  )
                  .toList();

              if (projects.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(25),
                  child: Text(
                    'No projects available yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }

              return _buildProjectsGrid(projects);
            },
          ),
        ],
      ),
    );
  }
}
