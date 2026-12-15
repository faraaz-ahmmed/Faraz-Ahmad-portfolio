
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/firestore_service.dart';

class EducationManagementScreen extends StatelessWidget {
  const EducationManagementScreen({super.key});

  static const String _collection = 'education';

  static const List<String> _statuses = [
    'Currently Studying',
    'Completed',
  ];

  Future<void> _showEducationDialog(
    BuildContext context, {
    Map<String, dynamic>? education,
  }) async {
    final isEditing = education != null;
    final formKey = GlobalKey<FormState>();

    final degreeController = TextEditingController(
      text: education?['degree']?.toString() ?? '',
    );
    final fieldController = TextEditingController(
      text: education?['field']?.toString() ?? '',
    );
    final instituteController = TextEditingController(
      text: education?['institute']?.toString() ?? '',
    );
    final startDateController = TextEditingController(
      text: education?['startDate']?.toString() ?? '',
    );
    final endDateController = TextEditingController(
      text: education?['endDate']?.toString() ?? '',
    );

    String selectedStatus =
        _statuses.contains(education?['status'])
            ? education!['status'].toString()
            : _statuses.first;

    bool isActive = education?['isActive'] as bool? ?? true;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isCompleted = selectedStatus == 'Completed';

            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: Text(
                isEditing ? 'Edit Education' : 'Add Education',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Degree / Qualification'),
                        TextFormField(
                          controller: degreeController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            'e.g. Bachelor of Science',
                          ),
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Field of Study'),
                        TextFormField(
                          controller: fieldController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            'e.g. Computer Science',
                          ),
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Institute Name'),
                        TextFormField(
                          controller: instituteController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            'Enter institute name',
                          ),
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Start Year'),
                        TextFormField(
                          controller: startDateController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration('e.g. 2023'),
                          validator: _yearValidator,
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel(
                          isCompleted
                              ? 'End Year (Required)'
                              : 'End Year (Optional)',
                        ),
                        TextFormField(
                          controller: endDateController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration(
                            isCompleted
                                ? 'e.g. 2025'
                                : 'Leave empty if still studying',
                          ),
                          validator: (value) {
                            return _endYearValidator(
                              value,
                              selectedStatus,
                              startDateController.text,
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Education Status'),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          dropdownColor: AppColors.surface,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecoration('Select status'),
                          items: _statuses.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value == null) return;

                            setDialogState(() {
                              selectedStatus = value;

                              if (value == 'Currently Studying') {
                                endDateController.clear();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Active Education',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: const Text(
                            'Show this education on public portfolio',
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
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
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
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          final data = {
                            'degree': degreeController.text.trim(),
                            'field': fieldController.text.trim(),
                            'institute': instituteController.text.trim(),
                            'startDate': startDateController.text.trim(),
                            'endDate': endDateController.text.trim(),
                            'status': selectedStatus,
                            'isActive': isActive,
                          };

                          try {
                            if (isEditing) {
                              await FirestoreService.instance.updateData(
                                collection: _collection,
                                documentId: education['id'].toString(),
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
                                  ? 'Education updated successfully'
                                  : 'Education added successfully',
                            );
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });

                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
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

    degreeController.dispose();
    fieldController.dispose();
    instituteController.dispose();
    startDateController.dispose();
    endDateController.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _yearValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter start year';
    }

    final year = int.tryParse(value.trim());

    if (year == null || year < 1900 || year > 2100) {
      return 'Enter a valid year';
    }

    return null;
  }

  String? _endYearValidator(
    String? value,
    String status,
    String startYearValue,
  ) {
    final endValue = value?.trim() ?? '';

    if (status == 'Completed' && endValue.isEmpty) {
      return 'End year is required for completed education';
    }

    if (endValue.isEmpty) {
      return null;
    }

    final endYear = int.tryParse(endValue);

    if (endYear == null || endYear < 1900 || endYear > 2100) {
      return 'Enter a valid end year';
    }

    final startYear = int.tryParse(startYearValue.trim());

    if (startYear != null && endYear < startYear) {
      return 'End year cannot be before start year';
    }

    return null;
  }

  Future<void> _deleteEducation(
    BuildContext context,
    Map<String, dynamic> education,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Delete Education?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to delete "${education['degree']}"?',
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
        documentId: education['id'].toString(),
      );

      if (!context.mounted) return;
      _showMessage(context, 'Education deleted successfully');
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Delete failed: $e', isError: true);
    }
  }

  Future<void> _toggleEducation(
    BuildContext context,
    Map<String, dynamic> education,
  ) async {
    try {
      await FirestoreService.instance.updateData(
        collection: _collection,
        documentId: education['id'].toString(),
        data: {
          'isActive': !(education['isActive'] as bool? ?? true),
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
        backgroundColor:
            isError ? AppColors.danger : AppColors.cyan,
      ),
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
        style: const TextStyle(
          color: AppColors.textSecondary,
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
                    'Manage Your Education',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Add, update and organize your academic qualifications.',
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
              onPressed: () => _showEducationDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Education'),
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
                'Unable to load education: ${snapshot.error}',
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(
                    color: AppColors.cyan,
                  ),
                ),
              );
            }

            final educationList = snapshot.data ?? [];

            final activeCount = educationList
                .where(
                  (item) => item['isActive'] as bool? ?? true,
                )
                .length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _statCard('Total Education', educationList.length),
                    const SizedBox(width: 12),
                    _statCard('Active Education', activeCount),
                  ],
                ),
                const SizedBox(height: 20),
                if (educationList.isEmpty)
                  _messageCard(
                    'No education added yet. Click "Add Education" to get started.',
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
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: educationList.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 235,
                        ),
                        itemBuilder: (context, index) {
                          final item = educationList[index];
                          final isActive =
                              item['isActive'] as bool? ?? true;

                          final endYear =
                              item['endDate']?.toString().trim() ?? '';

                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.school_rounded,
                                      color: AppColors.cyan,
                                      size: 25,
                                    ),
                                    const Spacer(),
                                    PopupMenuButton<String>(
                                      color: AppColors.surface,
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _showEducationDialog(
                                            context,
                                            education: item,
                                          );
                                        } else if (value == 'delete') {
                                          _deleteEducation(
                                            context,
                                            item,
                                          );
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
                                  item['degree']?.toString() ??
                                      'Untitled',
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
                                  item['field']?.toString() ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.cyan,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item['institute']?.toString() ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${item['startDate'] ?? ''} - ${endYear.isEmpty ? 'Present' : endYear}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item['status']?.toString() ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.cyan,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      value: isActive,
                                      activeThumbColor: AppColors.cyan,
                                      onChanged: (_) {
                                        _toggleEducation(
                                          context,
                                          item,
                                        );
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
}
