
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/auth_service.dart';
import 'admin_login_screen.dart';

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

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  DashboardSection _selectedSection = DashboardSection.overview;

  bool _isCheckingAuth = true;

  final List<_DashboardMenuItem> _menuItems = [
    _DashboardMenuItem(
      title: 'Overview',
      icon: Icons.dashboard_outlined,
      section: DashboardSection.overview,
    ),
    _DashboardMenuItem(
      title: 'Profile',
      icon: Icons.person_outline,
      section: DashboardSection.profile,
    ),
    _DashboardMenuItem(
      title: 'Projects',
      icon: Icons.folder_open_outlined,
      section: DashboardSection.projects,
    ),
    _DashboardMenuItem(
      title: 'Skills',
      icon: Icons.code_rounded,
      section: DashboardSection.skills,
    ),
    _DashboardMenuItem(
      title: 'Education',
      icon: Icons.school_outlined,
      section: DashboardSection.education,
    ),
    _DashboardMenuItem(
      title: 'Experience',
      icon: Icons.work_outline,
      section: DashboardSection.experience,
    ),
    _DashboardMenuItem(
      title: 'Settings',
      icon: Icons.settings_outlined,
      section: DashboardSection.settings,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _verifyAdmin();
  }

  Future<void> _verifyAdmin() async {
    bool authorized = false;

    try {
      authorized = await AuthService.instance.verifyAdmin();
    } catch (_) {
      authorized = false;
    }

    if (!mounted) return;

    if (!authorized) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const AdminLoginScreen(),
        ),
        (route) => false,
      );
      return;
    }

    setState(() {
      _isCheckingAuth = false;
    });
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    await AuthService.instance.logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AdminLoginScreen(),
      ),
      (route) => false,
    );
  }

  void _selectSection(
    DashboardSection section, {
    bool closeDrawer = false,
  }) {
    setState(() {
      _selectedSection = section;
    });

    if (closeDrawer) {
      Navigator.of(context).pop();
    }
  }

  String get _selectedTitle {
    return _menuItems
        .firstWhere(
          (item) => item.section == _selectedSection,
        )
        .title;
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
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
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            title: Text(
              isDesktop ? 'Admin Dashboard' : _selectedTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: const IconThemeData(
              color: AppColors.textPrimary,
            ),
            actions: [
              IconButton(
                tooltip: 'Logout',
                onPressed: _logout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),

          drawer: isDesktop
              ? null
              : Drawer(
                  backgroundColor: AppColors.surface,
                  child: SafeArea(
                    child: _buildSidebar(
                      closeDrawer: true,
                    ),
                  ),
                ),

          body: Row(
            children: [
              if (isDesktop)
                SizedBox(
                  width: 250,
                  child: _buildSidebar(),
                ),

              Expanded(
                child: _buildMainContent(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebar({
    bool closeDrawer = false,
  }) {
    return Column(
      children: [
        const SizedBox(height: 24),

        // Sidebar Logo
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: const Text(
            'F',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Faraz Portfolio',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'ADMIN PANEL',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 28),

        const Divider(
          color: AppColors.border,
          indent: 20,
          endIndent: 20,
        ),

        const SizedBox(height: 12),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            itemCount: _menuItems.length,
            itemBuilder: (context, index) {
              final item = _menuItems[index];

              final isSelected =
                  _selectedSection == item.section;

              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  onTap: () {
                    _selectSection(
                      item.section,
                      closeDrawer: closeDrawer,
                    );
                  },
                  selected: isSelected,
                  selectedTileColor:
                      AppColors.primary.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  leading: Icon(
                    item.icon,
                    color: isSelected
                        ? AppColors.cyan
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.cyan
                          : AppColors.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const Divider(
          color: AppColors.border,
          indent: 20,
          endIndent: 20,
        ),

        Padding(
          padding: const EdgeInsets.all(12),
          child: ListTile(
            onTap: _logout,
            leading: const Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: AppColors.danger,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1100,
          ),
          child: _buildSelectedContent(),
        ),
      ),
    );
  }

  Widget _buildSelectedContent() {
    if (_selectedSection == DashboardSection.overview) {
      return _buildOverview();
    }

    final item = _menuItems.firstWhere(
      (element) => element.section == _selectedSection,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Manage your portfolio ${item.title.toLowerCase()} here.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 28),
        _buildPlaceholder(item),
      ],
    );
  }

  Widget _buildOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome to Dashboard',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Manage your personal portfolio from one place.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 30),

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 750
                ? 3
                : constraints.maxWidth >= 450
                    ? 2
                    : 1;

            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 16) /
                    columns;

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Portfolio Profile',
                  subtitle: 'Manage personal information',
                  icon: Icons.person_outline,
                ),
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Projects',
                  subtitle: 'Manage your projects',
                  icon: Icons.folder_open_outlined,
                ),
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Skills',
                  subtitle: 'Manage technical skills',
                  icon: Icons.code_rounded,
                ),
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Education',
                  subtitle: 'Manage education details',
                  icon: Icons.school_outlined,
                ),
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Experience',
                  subtitle: 'Manage your experience',
                  icon: Icons.work_outline,
                ),
                _buildSummaryCard(
                  width: cardWidth,
                  title: 'Settings',
                  subtitle: 'Manage website settings',
                  icon: Icons.settings_outlined,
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
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Getting Started',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Select a section from the sidebar to manage your portfolio content.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required double width,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: AppColors.cyan,
              size: 30,
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(_DashboardMenuItem item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
            item.icon,
            color: AppColors.cyan,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            '${item.title} Management',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'This section will be connected to Firebase Firestore in the next steps.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardMenuItem {
  final String title;
  final IconData icon;
  final DashboardSection section;

  const _DashboardMenuItem({
    required this.title,
    required this.icon,
    required this.section,
  });
}
