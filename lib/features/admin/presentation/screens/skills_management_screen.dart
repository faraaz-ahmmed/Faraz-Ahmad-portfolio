import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/firestore_service.dart';

class SkillsManagementScreen extends StatelessWidget {
  const SkillsManagementScreen({super.key});

  static const String _collection = 'skills';

  static const List<String> _categories = [
    'Mobile Development',
    'Programming Languages',
    'Backend',
    'UI/UX Design',
    'Tools & Technologies',
    'Other',
  ];

  static const List<String> _levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  Future<void> _showSkillDialog(
    BuildContext context, {
    Map<String, dynamic>? skill,
  }) async {
    final isEditing = skill != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(
      text: skill?['name']?.toString() ?? '',
    );

    String selectedCategory = _categories.contains(skill?['category'])
        ? skill!['category'].toString()
        : _categories.first;

    String selectedLevel = _levels.contains(skill?['level'])
        ? skill!['level'].toString()
        : 'Intermediate';

    bool isActive = skill?['isActive'] as bool? ?? true;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: Text(
                isEditing ? 'Edit Skill' : 'Add New Skill',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Skill Name'),
                        TextFormField(
                          controller: nameController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration('e.g. Flutter'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter skill name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        _fieldLabel('Category'),
                        DropdownButtonFormField<String>(
                          value: selectedCategory,
                          dropdownColor: AppColors.surface,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration('Select category'),
                          items: _categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedCategory = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        _fieldLabel('Skill Level'),
                        DropdownButtonFormField<String>(
                          value: selectedLevel,
                          dropdownColor: AppColors.surface,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration('Select level'),
                          items: _levels.map((level) {
                            return DropdownMenuItem(
                              value: level,
                              child: Text(level),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedLevel = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Active Skill',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: const Text(
                            'Show this skill on public portfolio',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          value: isActive,
                          activeThumbColor: AppColors.cyan,
                          onChanged: (value) {
                            setDialogState(() {
                              isActive = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cyan,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSaving = true;
                          });

                          final data = {
                            'name': nameController.text.trim(),
                            'category': selectedCategory,
                            'level': selectedLevel,
                            'isActive': isActive,
                          };

                          try {
                            if (isEditing) {
                              await FirestoreService.instance.updateData(
                                collection: _collection,
                                documentId: skill['id'].toString(),
                                data: data,
                              );
                            } else {
                              await FirestoreService.instance.addData(
                                collection: _collection,
                                data: data,
                              );
                            }

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            _showMessage(
                              context,
                              isEditing
                                  ? 'Skill updated successfully'
                                  : 'Skill added successfully',
                            );
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });

                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: AppColors.danger,
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : Text(isEditing ? 'Update' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  Future<void> _deleteSkill(
    BuildContext context,
    Map<String, dynamic> skill,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Delete Skill?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to delete "${skill['name']}"?',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await FirestoreService.instance.deleteData(
        collection: _collection,
        documentId: skill['id'].toString(),
      );

      if (!context.mounted) return;
      _showMessage(context, 'Skill deleted successfully');
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _toggleSkill(
    BuildContext context,
    Map<String, dynamic> skill,
  ) async {
    try {
      await FirestoreService.instance.updateData(
        collection: _collection,
        documentId: skill['id'].toString(),
        data: {
          'isActive': !(skill['isActive'] as bool? ?? true),
        },
      );
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Update failed: $e', isError: true);
    }
  }

  static InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.cyan),
      ),
    );
  }

  static Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.cyan,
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
                    'Manage Your Skills',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Add, update and organize your technical skills.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _showSkillDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Skill'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.instance.watchCollection(
            collection: _collection,
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _messageCard(
                'Unable to load skills: ${snapshot.error}',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(
                    color: AppColors.cyan,
                  ),
                ),
              );
            }

            final skills = snapshot.data ?? [];

            final activeCount = skills
                .where(
                  (skill) => skill['isActive'] as bool? ?? true,
                )
                .length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _statCard('Total Skills', skills.length),
                    const SizedBox(width: 12),
                    _statCard('Active Skills', activeCount),
                  ],
                ),
                const SizedBox(height: 20),
                if (skills.isEmpty)
                  _messageCard(
                    'No skills added yet. Click "Add Skill" to get started.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 900
                          ? 3
                          : constraints.maxWidth >= 550
                              ? 2
                              : 1;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: skills.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,

                          // Increased height to prevent bottom overflow.
                          mainAxisExtent: 180,
                        ),
                        itemBuilder: (context, index) {
                          final skill = skills[index];
                          final isActive = skill['isActive'] as bool? ?? true;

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
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.code_rounded,
                                      color: AppColors.cyan,
                                      size: 25,
                                    ),
                                    const Spacer(),
                                    PopupMenuButton<String>(
                                      color: AppColors.surface,
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _showSkillDialog(
                                            context,
                                            skill: skill,
                                          );
                                        } else if (value == 'delete') {
                                          _deleteSkill(context, skill);
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  skill['name']?.toString() ?? 'Unnamed',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  skill['category']?.toString() ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        skill['level']?.toString() ?? '',
                                        style: const TextStyle(
                                          color: AppColors.cyan,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      value: isActive,
                                      activeThumbColor: AppColors.cyan,
                                      onChanged: (_) {
                                        _toggleSkill(context, skill);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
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

  Widget _statCard(String title, int count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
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
            const SizedBox(height: 6),
            Text(
              count.toString(),
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageCard(String message) {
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
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
