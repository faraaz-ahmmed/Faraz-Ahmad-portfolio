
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
  final TextEditingController _searchController = TextEditingController();

  static const String _collection = 'projects';
  static const int _maxScreenshots = 6;

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? AppColors.danger : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  List<String> _getScreenshots(dynamic value) {
    if (value is! List) return [];

    return value
        .map((item) {
          if (item is String) return item;

          if (item is Map) {
            return (item['url'] ??
                    item['imageUrl'] ??
                    item['downloadUrl'] ??
                    '')
                .toString();
          }

          return '';
        })
        .where((url) => url.trim().isNotEmpty)
        .cast<String>()
        .toList();
  }

  bool _isActive(Map<String, dynamic> project) {
    return project['isActive'] != false;
  }

  Future<void> _toggleProjectStatus(
    Map<String, dynamic> project,
  ) async {
    final id = project['id']?.toString();

    if (id == null || id.isEmpty) {
      _showMessage('Project ID not found.', isError: true);
      return;
    }

    final newStatus = !_isActive(project);

    try {
      await _firestore.updateData(
        collection: _collection,
        documentId: id,
        data: {'isActive': newStatus},
      );

      _showMessage(
        newStatus
            ? 'Project activated successfully.'
            : 'Project hidden from public portfolio.',
      );
    } catch (e) {
      _showMessage(
        'Unable to update project status: $e',
        isError: true,
      );
    }
  }

  Future<void> _showProjectDialog({
    Map<String, dynamic>? project,
  }) async {
    final titleController = TextEditingController(
      text: project?['title']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: project?['description']?.toString() ?? '',
    );

    final githubController = TextEditingController(
      text: project?['githubUrl']?.toString() ?? '',
    );

    final technologiesController = TextEditingController(
      text: (project?['technologies'] as List? ?? []).join(', '),
    );

    String? imageUrl = project?['imageUrl']?.toString();
    Uint8List? imageBytes;

    final List<String> screenshotUrls =
        _getScreenshots(project?['screenshots']);

    bool isSaving = false;
    bool isUploading = false;
    bool isActive = _isActive(project ?? {});

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickImage() async {
              if (isUploading || isSaving) return;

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

                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Project image uploaded.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                setDialogState(() {
                  isUploading = false;
                });

                if (mounted) {
                  _showMessage(
                    'Image upload failed: $e',
                    isError: true,
                  );
                }
              }
            }

            Future<void> pickScreenshots() async {
              if (isUploading || isSaving) return;

              final remaining =
                  _maxScreenshots - screenshotUrls.length;

              if (remaining <= 0) {
                _showMessage(
                  'Maximum 6 screenshots allowed.',
                );
                return;
              }

              try {
                final picker = ImagePicker();

                final images = await picker.pickMultiImage(
                  imageQuality: 85,
                );

                if (images.isEmpty) return;

                final selectedImages =
                    images.take(remaining).toList();

                setDialogState(() {
                  isUploading = true;
                });

                int uploadedCount = 0;

                for (final image in selectedImages) {
                  final bytes = await image.readAsBytes();

                  final uploadedUrl =
                      await CloudinaryService.uploadImage(
                    fileBytes: bytes,
                    fileName: image.name,
                  );

                  screenshotUrls.add(uploadedUrl);
                  uploadedCount++;

                  setDialogState(() {});
                }

                setDialogState(() {
                  isUploading = false;
                });

                if (mounted) {
                  _showMessage(
                    '$uploadedCount screenshot(s) uploaded.',
                  );
                }
              } catch (e) {
                setDialogState(() {
                  isUploading = false;
                });

                if (mounted) {
                  _showMessage(
                    'Screenshot upload failed. Successfully uploaded images have been kept. $e',
                    isError: true,
                  );
                }
              }
            }

            Future<void> saveProject() async {
              final title = titleController.text.trim();
              final description =
                  descriptionController.text.trim();

              if (title.isEmpty || description.isEmpty) {
                _showMessage(
                  'Title and description are required.',
                  isError: true,
                );
                return;
              }

              if (isUploading || isSaving) return;

              setDialogState(() {
                isSaving = true;
              });

              try {
                final data = <String, dynamic>{
                  'title': title,
                  'description': description,
                  'githubUrl': githubController.text.trim(),
                  'imageUrl': imageUrl ?? '',
                  'screenshots': screenshotUrls,
                  'technologies': technologiesController.text
                      .split(',')
                      .map((item) => item.trim())
                      .where((item) => item.isNotEmpty)
                      .toSet()
                      .toList(),
                  'isActive': isActive,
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

                _showMessage(
                  project == null
                      ? 'Project added successfully!'
                      : 'Project updated successfully!',
                );
              } catch (e) {
                setDialogState(() {
                  isSaving = false;
                });

                _showMessage(
                  'Unable to save project: $e',
                  isError: true,
                );
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                project == null ? 'Add New Project' : 'Edit Project',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap:
                                  isUploading ? null : pickImage,
                              child: Container(
                                width: 150,
                                height: 115,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(14),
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
                                              errorBuilder:
                                                  (_, __, ___) =>
                                                      const Icon(
                                                Icons.broken_image,
                                                color: AppColors.cyan,
                                                size: 38,
                                              ),
                                            )
                                          : const Icon(
                                              Icons
                                                  .add_photo_alternate_outlined,
                                              color: AppColors.cyan,
                                              size: 38,
                                            ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed:
                                  isUploading ? null : pickImage,
                              icon: const Icon(Icons.upload),
                              label: const Text(
                                'Upload Main Image',
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      _buildSectionLabel(
                        'PROJECT SCREENSHOTS',
                        Icons.photo_library_outlined,
                      ),
                      const SizedBox(height: 10),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                ...List.generate(
                                  screenshotUrls.length,
                                  (index) {
                                    final url =
                                        screenshotUrls[index];

                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(9),
                                          child: Image.network(
                                            url,
                                            width: 82,
                                            height: 105,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (_, __, ___) =>
                                                    Container(
                                              width: 82,
                                              height: 105,
                                              color:
                                                  AppColors.surface,
                                              child: const Icon(
                                                Icons.broken_image,
                                                color: AppColors.cyan,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: InkWell(
                                            onTap: isUploading
                                                ? null
                                                : () {
                                                    setDialogState(() {
                                                      screenshotUrls
                                                          .removeAt(index);
                                                    });
                                                  },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(4),
                                              decoration:
                                                  const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close,
                                                size: 13,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                if (screenshotUrls.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text(
                                      'No screenshots added yet.',
                                      style: TextStyle(
                                        color:
                                            AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed:
                                    isUploading || isSaving
                                        ? null
                                        : pickScreenshots,
                                icon: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                ),
                                label: Text(
                                  'Add Screenshots (${screenshotUrls.length}/6)',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.cyan,
                                  side: const BorderSide(
                                    color: AppColors.cyan,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (isUploading) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(
                          color: AppColors.cyan,
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Uploading images...',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      _buildSectionLabel(
                        'PROJECT INFORMATION',
                        Icons.info_outline,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        titleController,
                        'Project Title',
                        hint: 'Enter project name',
                        icon: Icons.title,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        descriptionController,
                        'Project Description',
                        hint: 'Describe your project',
                        maxLines: 4,
                        icon: Icons.description_outlined,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        technologiesController,
                        'Technologies',
                        hint: 'Flutter, Dart, Firebase',
                        icon: Icons.code,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        githubController,
                        'GitHub URL (Optional)',
                        hint: 'https://github.com/username/project',
                        icon: Icons.link,
                      ),

                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: isActive,
                          activeThumbColor: AppColors.cyan,
                          title: const Text(
                            'Active Project',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            isActive
                                ? 'Visible on public portfolio'
                                : 'Hidden from public portfolio',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: isSaving || isUploading
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    isActive = value;
                                  });
                                },
                        ),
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
                ElevatedButton.icon(
                  onPressed: isSaving || isUploading
                      ? null
                      : saveProject,
                  icon: Icon(
                    isSaving ? Icons.hourglass_top : Icons.save,
                    size: 18,
                  ),
                  label: Text(
                    isSaving ? 'Saving...' : 'Save Project',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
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

  Widget _buildSectionLabel(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.cyan, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.cyan,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 1,
    IconData? icon,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
        prefixIcon: maxLines == 1 && icon != null
            ? Icon(icon, color: AppColors.cyan, size: 19)
            : null,
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.cyan,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Future<void> _deleteProject(
    Map<String, dynamic> project,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete Project?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${project['title']}"? This action cannot be undone.',
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline, size: 17),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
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

      _showMessage('Project deleted successfully!');
    } catch (e) {
      _showMessage(
        'Delete failed: $e',
        isError: true,
      );
    }
  }

  void _showProjectPreview(Map<String, dynamic> project) {
    final screenshots =
        _getScreenshots(project['screenshots']);

    final technologies =
        (project['technologies'] as List? ?? [])
            .map((item) => item.toString())
            .toList();

    final imageUrl = project['imageUrl']?.toString() ?? '';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          project['title']?.toString() ?? 'Project Details',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _imagePlaceholder(height: 190),
                    ),
                  )
                else
                  _imagePlaceholder(height: 150),

                const SizedBox(height: 16),

                _buildSectionLabel(
                  'DESCRIPTION',
                  Icons.description_outlined,
                ),
                const SizedBox(height: 8),
                Text(
                  project['description']?.toString() ?? '',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 18),

                _buildSectionLabel(
                  'PROJECT STATUS',
                  Icons.circle,
                ),
                const SizedBox(height: 8),
                _statusChip(_isActive(project)),

                if (technologies.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _buildSectionLabel(
                    'TECHNOLOGIES',
                    Icons.code,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: technologies
                        .map(
                          (technology) => Chip(
                            label: Text(technology),
                            backgroundColor:
                                AppColors.background,
                            side: const BorderSide(
                              color: AppColors.border,
                            ),
                            labelStyle: const TextStyle(
                              color: AppColors.cyan,
                              fontSize: 12,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],

                if (screenshots.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _buildSectionLabel(
                    'SCREENSHOTS (${screenshots.length})',
                    Icons.photo_library_outlined,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: screenshots
                        .map(
                          (url) => ClipRRect(
                            borderRadius:
                                BorderRadius.circular(9),
                            child: Image.network(
                              url,
                              width: 95,
                              height: 115,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _imagePlaceholder(
                                width: 95,
                                height: 115,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],

                if ((project['githubUrl']?.toString() ?? '')
                    .trim()
                    .isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _buildSectionLabel(
                    'GITHUB',
                    Icons.link,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    project['githubUrl'].toString(),
                    style: const TextStyle(
                      color: AppColors.cyan,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showProjectDialog(project: project);
            },
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit Project'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder({
    double width = double.infinity,
    double height = 140,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.cyan,
        size: 42,
      ),
    );
  }

  Widget _statusChip(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: active
            ? Colors.green.withOpacity(0.12)
            : Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active ? Colors.green : Colors.orange,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_circle : Icons.visibility_off,
            size: 14,
            color: active ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 5),
          Text(
            active ? 'Active' : 'Inactive',
            style: TextStyle(
              color: active ? Colors.green : Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  count.toString(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectCard(Map<String, dynamic> project) {
    final imageUrl = project['imageUrl']?.toString() ?? '';
    final title =
        project['title']?.toString() ?? 'Untitled Project';
    final description =
        project['description']?.toString() ?? '';
    final screenshots =
        _getScreenshots(project['screenshots']);
    final active = _isActive(project);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        height: 145,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _imagePlaceholder(height: 145),
                      )
                    : _imagePlaceholder(height: 145),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: _statusChip(active),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              const Icon(
                Icons.photo_library_outlined,
                color: AppColors.cyan,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                '${screenshots.length} screenshots',
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showProjectPreview(project),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                ),
                child: const Text('Preview'),
              ),
            ],
          ),

          const Spacer(),

          const Divider(color: AppColors.border, height: 1),

          const SizedBox(height: 7),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showProjectDialog(project: project),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 16,
                  ),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.cyan,
                    side: const BorderSide(
                      color: AppColors.border,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              IconButton(
                tooltip: active ? 'Hide Project' : 'Activate Project',
                onPressed: () => _toggleProjectStatus(project),
                icon: Icon(
                  active
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: active ? Colors.orange : Colors.green,
                ),
              ),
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

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.work_outline,
            color: AppColors.cyan,
            size: 48,
          ),
          SizedBox(height: 14),
          Text(
            'No Projects Found',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Add your first project to display it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim().toLowerCase();
        });
      },
      style: const TextStyle(
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search projects...',
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.cyan,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Projects',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Create, update and manage your portfolio projects.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => _showProjectDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Project'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _firestore.watchCollection(
            collection: _collection,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger,
                  ),
                ),
                child: Text(
                  'Error loading projects: ${snapshot.error}',
                  style: const TextStyle(
                    color: AppColors.danger,
                  ),
                ),
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.cyan,
                  ),
                ),
              );
            }

            final allProjects = snapshot.data ?? [];

            final activeCount = allProjects
                .where((project) => _isActive(project))
                .length;

            final inactiveCount =
                allProjects.length - activeCount;

            final filteredProjects = allProjects.where((project) {
              if (_searchQuery.isEmpty) return true;

              final title =
                  project['title']?.toString().toLowerCase() ?? '';

              final description =
                  project['description']?.toString().toLowerCase() ??
                      '';

              final technologies =
                  (project['technologies'] as List? ?? [])
                      .join(' ')
                      .toLowerCase();

              return title.contains(_searchQuery) ||
                  description.contains(_searchQuery) ||
                  technologies.contains(_searchQuery);
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 650;

                    final cards = [
                      _statCard(
                        title: 'Total Projects',
                        count: allProjects.length,
                        icon: Icons.work_outline,
                        color: AppColors.cyan,
                      ),
                      _statCard(
                        title: 'Active Projects',
                        count: activeCount,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                      _statCard(
                        title: 'Inactive Projects',
                        count: inactiveCount,
                        icon: Icons.visibility_off_outlined,
                        color: Colors.orange,
                      ),
                    ];

                    if (!isWide) {
                      return Column(
                        children: [
                          for (final card in cards) ...[
                            card,
                            const SizedBox(height: 10),
                          ],
                        ],
                      );
                    }

                    return Row(
                      children: [
                        for (int i = 0; i < cards.length; i++) ...[
                          Expanded(child: cards[i]),
                          if (i != cards.length - 1)
                            const SizedBox(width: 12),
                        ],
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                _searchField(),

                const SizedBox(height: 18),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your Projects',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${filteredProjects.length} found',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (allProjects.isEmpty)
                  _emptyState()
                else if (filteredProjects.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          color: AppColors.textSecondary,
                          size: 38,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No matching projects',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Try searching with another keyword.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.maxWidth >= 1000
                              ? 3
                              : constraints.maxWidth >= 620
                                  ? 2
                                  : 1;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: filteredProjects.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          mainAxisExtent: 385,
                        ),
                        itemBuilder: (context, index) {
                          return _projectCard(
                            filteredProjects[index],
                          );
                        },
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
