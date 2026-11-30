
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';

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
  DashboardSection _selectedSection = DashboardSection.overview;

  bool _isVerifying = true;

  @override
  void initState() {
    super.initState();
    _verifyAdmin();
  }

  Future<void> _verifyAdmin() async {
    try {
      final isAdmin = await AuthService.instance.verifyAdmin();

      if (!mounted) return;

      if (!isAdmin) {
        context.go('/admin/login');
        return;
      }
    } catch (_) {
      if (!mounted) return;
      context.go('/admin/login');
      return;
    }

    if (mounted) {
      setState(() => _isVerifying = false);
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
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    await AuthService.instance.logout();

    if (!mounted) return;

    context.go('/admin/login');
  }

  String get _sectionTitle {
    switch (_selectedSection) {
      case DashboardSection.overview:
        return 'Overview';
      case DashboardSection.profile:
        return 'Manage Profile';
      case DashboardSection.projects:
        return 'Manage Projects';
      case DashboardSection.skills:
        return 'Manage Skills';
      case DashboardSection.education:
        return 'Manage Education';
      case DashboardSection.experience:
        return 'Manage Experience';
      case DashboardSection.settings:
        return 'Settings';
    }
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
                  child: _buildSidebar(),
                )
              : null,
          appBar: isMobile
              ? AppBar(
                  backgroundColor: AppColors.surface,
                  title: const Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  iconTheme: const IconThemeData(
                    color: AppColors.textPrimary,
                  ),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile)
                SizedBox(
                  width: 260,
                  child: _buildSidebar(),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!isMobile) _buildTopBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: _buildContent(),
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

  Widget _buildSidebar() {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'FA.',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Faraz Ahmad',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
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
          const Divider(color: AppColors.border),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Text(
              'MAIN MENU',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _navItem(
                  DashboardSection.overview,
                  Icons.dashboard_outlined,
                  'Overview',
                ),
                _navItem(
                  DashboardSection.profile,
                  Icons.person_outline,
                  'Profile',
                ),
                _navItem(
                  DashboardSection.projects,
                  Icons.work_outline,
                  'Projects',
                ),
                _navItem(
                  DashboardSection.skills,
                  Icons.code,
                  'Skills',
                ),
                _navItem(
                  DashboardSection.education,
                  Icons.school_outlined,
                  'Education',
                ),
                _navItem(
                  DashboardSection.experience,
                  Icons.business_center_outlined,
                  'Experience',
                ),
                _navItem(
                  DashboardSection.settings,
                  Icons.settings_outlined,
                  'Settings',
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border),
          ListTile(
            leading: const Icon(
              Icons.language,
              color: AppColors.cyan,
            ),
            title: const Text(
              'View Portfolio',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            onTap: () => context.go('/'),
          ),
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: AppColors.danger,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(color: AppColors.danger),
            ),
            onTap: _logout,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _navItem(
    DashboardSection section,
    IconData icon,
    String title,
  ) {
    final isSelected = _selectedSection == section;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        selected: isSelected,
        selectedTileColor: AppColors.primary.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        leading: Icon(
          icon,
          color: isSelected
              ? AppColors.cyan
              : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? AppColors.cyan
                : AppColors.textSecondary,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          setState(() => _selectedSection = section);
          Navigator.of(context).maybePop();
        },
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          Text(
            _sectionTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.account_circle_outlined,
            color: AppColors.cyan,
            size: 28,
          ),
          const SizedBox(width: 10),
          const Text(
            'Administrator',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(width: 18),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedSection) {
      case DashboardSection.overview:
        return _buildOverview();

      case DashboardSection.profile:
        return _placeholder(
          'Profile Management',
          'Manage your name, biography and profile image.',
          Icons.person_outline,
        );

      case DashboardSection.projects:
        return _placeholder(
          'Projects Management',
          'Add, edit, view and delete portfolio projects.',
          Icons.work_outline,
        );

      case DashboardSection.skills:
        return _placeholder(
          'Skills Management',
          'Manage your technical and professional skills.',
          Icons.code,
        );

      case DashboardSection.education:
        return _placeholder(
          'Education Management',
          'Manage your academic records.',
          Icons.school_outlined,
        );

      case DashboardSection.experience:
        return _placeholder(
          'Experience Management',
          'Manage your professional and project experience.',
          Icons.business_center_outlined,
        );

      case DashboardSection.settings:
        return _placeholder(
          'Dashboard Settings',
          'Manage your portfolio settings.',
          Icons.settings_outlined,
        );
    }
  }

  Widget _buildOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome Back, Faraz!',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Manage your portfolio content from one place.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount =
                constraints.maxWidth > 850 ? 3 : 2;

            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.8,
              children: [
                _statCard(
                  'Projects',
                  '4',
                  Icons.work_outline,
                ),
                _statCard(
                  'Skills',
                  'Manage',
                  Icons.code,
                ),
                _statCard(
                  'Profile',
                  'Active',
                  Icons.person_outline,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 30),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Information',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 18),
              _InfoRow(
                icon: Icons.verified_user_outlined,
                text: 'Admin authentication is enabled.',
              ),
              SizedBox(height: 14),
              _InfoRow(
                icon: Icons.cloud_done_outlined,
                text: 'Firebase backend is configured.',
              ),
              SizedBox(height: 14),
              _InfoRow(
                icon: Icons.image_outlined,
                text: 'Cloudinary image upload is configured.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Select a section from the sidebar to manage your portfolio.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.cyan, size: 27),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.cyan, size: 38),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Content management will be added in the next steps.',
            style: TextStyle(
              color: AppColors.cyan,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.cyan, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
