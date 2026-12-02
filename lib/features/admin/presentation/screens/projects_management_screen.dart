
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/services/firestore_service.dart';

class ProjectsManagementScreen extends StatefulWidget {
  const ProjectsManagementScreen({super.key});

  @override
  State<ProjectsManagementScreen> createState() =>
      _ProjectsManagementScreenState();
}

class _ProjectsManagementScreenState
    extends State<ProjectsManagementScreen> {
  final FirestoreService _firestore = FirestoreService.instance;

  static const String _collection = 'projects';

  Future<void> _showProjectDialog({
    Map<String, dynamic>? project,
  }) async {
    final titleController = TextEditingController(
      text: project?['title'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: project?['description'] ?? '',
    );

    final githubController = TextEditingController(
      text: project?['githubUrl'] ?? '',
    );

    final technologiesController = TextEditingController(
      text: (project?['technologies'] as List? ?? []).join(', '),
    );

    String? imageUrl = project?['imageUrl'];
    Uint8List? imageBytes;
    String? imageName;
    bool isSaving = false;
    bool isUploading = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickImage() async {
              try {
                final picker = ImagePicker();

                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 85,
                );

                if (image == null) return;

                final bytes = await image.readAsBytes();

                setDialogState(() {
                  imageBytes = bytes;
                  imageName = image.name;
                  isUploading = true;
                });

                final uploadedUrl =
                    await CloudinaryService.uploadImage(
                  fileBytes: bytes,
                  fileName: image.name,
                );

                setDialogState(() {
                  imageUrl = uploadedUrl;
                  isUploading = false;
                });
              } catch (e) {
                setDialogState(() {
                  isUploading = false;
                });

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Image upload failed: $e'),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            }

            Future<void> saveProject() async {
              if (titleController.text.trim().isEmpty ||
                  descriptionController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Title and description are required.'),
                  ),
                );
                return;
              }

              if (isUploading) return;

              setDialogState(() => isSaving = true);

              try {
                final data = <String, dynamic>{
                  'title': titleController.text.trim(),
                  'description': descriptionController.text.trim(),
                  'githubUrl': githubController.text.trim(),
                  'imageUrl': imageUrl ?? '',
                  'technologies': technologiesController.text
                      .split(',')
                      .map((item) => item.trim())
                      .where((item) => item.isNotEmpty)
                      .toList(),
                  'isActive': project?['isActive'] ?? true,
                };

                if (project == null) {
                  await _firestore.addData(
                    collection: _collection,
                    data: data,
                  );
                } else {
                  await _firestore.updateData(
                    collection: _collection,
                    documentId: project['id'] as String,
                    data: data,
                  );
                }

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      project == null
                          ? 'Project added successfully!'
                          : 'Project updated successfully!',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                setDialogState(() => isSaving = false);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: Text(
                project == null ? 'Add New Project' : 'Edit Project',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: isUploading ? null : pickImage,
                        child: Container(
                          width: 130,
                          height: 110,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: imageBytes != null
                                ? Image.memory(
                                    imageBytes!,
                                    fit: BoxFit.cover,
                                  )
                                : (imageUrl != null &&
                                        imageUrl!.isNotEmpty)
                                    ? Image.network(
                                        imageUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.broken_image,
                                          color: AppColors.cyan,
                                          size: 35,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.add_photo_alternate,
                                        color: AppColors.cyan,
                                        size: 35,
                                      ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: isUploading ? null : pickImage,
                        icon: const Icon(Icons.upload),
                        label: Text(
                          isUploading
                              ? 'Uploading Image...'
                              : 'Upload Project Image',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _field(
                        titleController,
                        'Project Title',
                      ),
                      const SizedBox(height: 12),
                      _field(
                        descriptionController,
                        'Project Description',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        githubController,
                        'GitHub URL',
                      ),
                      const SizedBox(height: 12),
                      _field(
                        technologiesController,
                        'Technologies (Flutter, Firebase, Dart)',
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving || isUploading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving || isUploading
                      ? null
                      : saveProject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: Text(
                    isSaving ? 'Saving...' : 'Save Project',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    githubController.dispose();
    technologiesController.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
    );
  }

  Future<void> _deleteProject(Map<String, dynamic> project) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete Project?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "${project['title']}"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await _firestore.deleteData(
        collection: _collection,
        documentId: project['id'] as String,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Widget _projectCard(Map<String, dynamic> project) {
    final imageUrl = project['imageUrl'] as String? ?? '';
    final title = project['title'] as String? ?? 'Untitled Project';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                imageUrl,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                  height: 140,
                  child: Icon(
                    Icons.broken_image,
                    color: AppColors.cyan,
                    size: 40,
                  ),
                ),
              ),
            )
          else
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.image_outlined,
                color: AppColors.cyan,
                size: 45,
              ),
            ),
          const SizedBox(height: 14),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            project['description'] as String? ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showProjectDialog(
                    project: project,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Delete Project',
                onPressed: () => _deleteProject(project),
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Manage Projects',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showProjectDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Project'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _firestore.watchCollection(
            collection: _collection,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                'Error loading projects: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.cyan,
                ),
              );
            }

            final projects = snapshot.data ?? [];

            if (projects.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(35),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.work_outline,
                      color: AppColors.cyan,
                      size: 45,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No Projects Found',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Click Add Project to create your first project.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900
                    ? 3
                    : constraints.maxWidth >= 550
                        ? 2
                        : 1;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: projects.length,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 340,
                  ),
                  itemBuilder: (context, index) {
                    return _projectCard(projects[index]);
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}
