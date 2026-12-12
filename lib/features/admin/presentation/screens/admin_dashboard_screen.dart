
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';

import 'profile_management_screen.dart';
import 'projects_management_screen.dart';
import 'skills_management_screen.dart';

enum DashboardSection {
  overview,
  profile,
  projects,
  skills,
  education,
  experience,
  settings,
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DashboardSection _selectedSection =
      DashboardSection.overview;

  bool _isVerifying = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _verifyAdmin();
  }

  Future<void> _verifyAdmin() async {
    try {
      final isAdmin =
          await AuthService.instance.verifyAdmin();

      if (!mounted) return;

      if (!isAdmin) {
        context.go('/admin/login');
        return;
      }

      setState(() {
        _isVerifying = false;
      });
    } catch (e) {
      if (!mounted) return;
      context.go('/admin/login');
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Logout',
            style: TextStyle(
              color: AppColors.textPrimary,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.instance.logout();

      if (!mounted) return;

      context.go('/admin/login');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  String get _sectionTitle {
    switch (_selectedSection) {
      case DashboardSection.overview:
        return 'Dashboard Overview';
      case DashboardSection.profile:
        return 'Profile Management';
      case DashboardSection.projects:
        return 'Projects Management';
      case DashboardSection.skills:
        return 'Skills Management';
      case DashboardSection.education:
        return 'Education Management';
      case DashboardSection.experience:
        return 'Experience Management';
      case DashboardSection.settings:
        return 'Settings';
    }
  }

  IconData _sectionIcon(DashboardSection section) {
    switch (section) {
      case DashboardSection.overview:
        return Icons.dashboard_outlined;
      case DashboardSection.profile:
        return Icons.person_outline;
      case DashboardSection.projects:
        return Icons.work_outline;
      case DashboardSection.skills:
        return Icons.code;
      case DashboardSection.education:
        return Icons.school_outlined;
      case DashboardSection.experience:
        return Icons.business_center_outlined;
      case DashboardSection.settings:
        return Icons.settings_outlined;
    }
  }

  String _sectionLabel(DashboardSection section) {
    switch (section) {
      case DashboardSection.overview:
        return 'Overview';
      case DashboardSection.profile:
        return 'Profile';
      case DashboardSection.projects:
        return 'Projects';
      case DashboardSection.skills:
        return 'Skills';
      case DashboardSection.education:
        return 'Education';
      case DashboardSection.experience:
        return 'Experience';
      case DashboardSection.settings:
        return 'Settings';
    }
  }

  void _selectSection(DashboardSection section) {
    setState(() {
      _selectedSection = section;
    });

    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: AppColors.surface,
      child: Column(
        children: [
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.cyan.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'FA.',
                    style: TextStyle(
                      color: AppColors.cyan,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Faraz Ahmad',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Admin Panel',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 35),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MAIN MENU',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              children: DashboardSection.values.map(
                (section) => _buildMenuItem(section),
              ).toList(),
            ),
          ),
          const Divider(
            color: AppColors.border,
            height: 1,
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: ListTile(
              onTap: _isLoggingOut ? null : _logout,
              leading: const Icon(
                Icons.logout,
                color: AppColors.danger,
              ),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(DashboardSection section) {
    final isSelected = _selectedSection == section;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        onTap: () => _selectSection(section),
        selected: isSelected,
        selectedTileColor:
            AppColors.cyan.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        leading: Icon(
          _sectionIcon(section),
          color: isSelected
              ? AppColors.cyan
              : AppColors.textSecondary,
          size: 21,
        ),
        title: Text(
          _sectionLabel(section),
          style: TextStyle(
            color: isSelected
                ? AppColors.cyan
                : AppColors.textSecondary,
            fontSize: 14,
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? const Icon(
                Icons.arrow_forward_ios,
                size: 13,
                color: AppColors.cyan,
              )
            : null,
      ),
    );
  }

  Widget _buildHeader({required bool isMobile}) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          if (isMobile) ...[
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(
                    Icons.menu,
                    color: AppColors.textPrimary,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              _sectionTitle,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.cyan.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.cyan,
                  size: 16,
                ),
                SizedBox(width: 7),
                Text(
                  'Admin',
                  style: TextStyle(
                    color: AppColors.cyan,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Logout',
            onPressed: _isLoggingOut ? null : _logout,
            icon: const Icon(
              Icons.logout,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome to your Admin Dashboard!',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Manage your portfolio content from one place.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 850
                ? 3
                : constraints.maxWidth >= 500
                    ? 2
                    : 1;

            final items = [
              _OverviewItem(
                title: 'Profile',
                subtitle: 'Update personal information',
                icon: Icons.person_outline,
                onTap: () => _selectSection(
                  DashboardSection.profile,
                ),
              ),
              _OverviewItem(
                title: 'Projects',
                subtitle: 'Manage portfolio projects',
                icon: Icons.work_outline,
                onTap: () => _selectSection(
                  DashboardSection.projects,
                ),
              ),
              _OverviewItem(
                title: 'Skills',
                subtitle: 'Manage technical skills',
                icon: Icons.code,
                onTap: () => _selectSection(
                  DashboardSection.skills,
                ),
              ),
              _OverviewItem(
                title: 'Education',
                subtitle: 'Manage education details',
                icon: Icons.school_outlined,
                onTap: () => _selectSection(
                  DashboardSection.education,
                ),
              ),
              _OverviewItem(
                title: 'Experience',
                subtitle: 'Manage experience details',
                icon: Icons.business_center_outlined,
                onTap: () => _selectSection(
                  DashboardSection.experience,
                ),
              ),
              _OverviewItem(
                title: 'Settings',
                subtitle: 'Portfolio settings',
                icon: Icons.settings_outlined,
                onTap: () => _selectSection(
                  DashboardSection.settings,
                ),
              ),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 145,
              ),
              itemBuilder: (context, index) => items[index],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionContent() {
    switch (_selectedSection) {
      case DashboardSection.overview:
        return _buildOverview();

      case DashboardSection.profile:
        return const ProfileManagementScreen();

      case DashboardSection.projects:
        return const ProjectsManagementScreen();

      case DashboardSection.skills:
        return const SkillsManagementScreen();

      case DashboardSection.education:
        return _buildPlaceholder(
          'Education Management',
          'Manage your education details.',
          Icons.school_outlined,
        );

      case DashboardSection.experience:
        return _buildPlaceholder(
          'Experience Management',
          'Manage your professional experience.',
          Icons.business_center_outlined,
        );

      case DashboardSection.settings:
        return _buildPlaceholder(
          'Settings',
          'Manage your portfolio settings.',
          Icons.settings_outlined,
        );
    }
  }

  Widget _buildPlaceholder(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: AppColors.cyan,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Coming Soon',
            style: TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isVerifying) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.cyan,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;

        return Scaffold(
          backgroundColor: AppColors.background,
          drawer: isMobile
              ? Drawer(
                  backgroundColor: AppColors.surface,
                  child: SafeArea(
                    child: _buildSidebar(),
                  ),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildHeader(isMobile: isMobile),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(
                          isMobile ? 16 : 28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 1200,
                            ),
                            child: _buildSectionContent(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OverviewItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _OverviewItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.cyan,
                size: 23,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.cyan,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
